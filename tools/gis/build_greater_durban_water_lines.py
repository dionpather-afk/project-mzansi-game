#!/usr/bin/env python3
"""Convert eThekwini hydrology GeoJSON lines to a local Project Mzansi water-line format.

Input coordinates must be WGS84 longitude/latitude. The origin is mandatory and
must match the reviewed road/terrain game-world origin. Width is a visual
prototype parameter, not a measured river width.
"""
from __future__ import annotations
import argparse, json, math
from pathlib import Path

EARTH_RADIUS_M = 6371008.8


def project(lon, lat, origin_lon, origin_lat, scale):
    lat0 = math.radians(origin_lat)
    x = EARTH_RADIUS_M * math.radians(lon - origin_lon) * math.cos(lat0) * scale
    z = -EARTH_RADIUS_M * math.radians(lat - origin_lat) * scale
    return [round(x, 3), round(z, 3)]


def line_parts(geometry):
    kind = geometry.get("type")
    coords = geometry.get("coordinates", [])
    if kind == "LineString":
        return [coords]
    if kind == "MultiLineString":
        return coords
    return []


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path)
    parser.add_argument("--output", type=Path, default=Path("data/geography/game/greater_durban_water_lines.json"))
    parser.add_argument("--origin-lon", type=float, required=True)
    parser.add_argument("--origin-lat", type=float, required=True)
    parser.add_argument("--scale", type=float, default=0.1, help="Game units per metre; must match roads/terrain.")
    parser.add_argument("--visual-width", type=float, default=1.2, help="Prototype river ribbon width in game units; not a real measured width.")
    args = parser.parse_args()
    if not args.input.is_file():
        parser.error(f"Input file not found: {args.input}")
    if not (-180 <= args.origin_lon <= 180 and -90 <= args.origin_lat <= 90):
        parser.error("Origin is outside valid WGS84 ranges.")
    if not math.isfinite(args.scale) or args.scale <= 0 or not math.isfinite(args.visual_width) or args.visual_width <= 0:
        parser.error("Scale and visual width must be positive finite numbers.")

    source = json.loads(args.input.read_text(encoding="utf-8"))
    output_lines, skipped = [], 0
    for feature in source.get("features", []):
        geometry = feature.get("geometry") or {}
        props = feature.get("properties") or {}
        parts = line_parts(geometry)
        if not parts:
            skipped += 1
            continue
        for part_index, part in enumerate(parts):
            points = []
            for coordinate in part:
                if len(coordinate) < 2:
                    continue
                lon, lat = float(coordinate[0]), float(coordinate[1])
                if not (-180 <= lon <= 180 and -90 <= lat <= 90):
                    continue
                point = project(lon, lat, args.origin_lon, args.origin_lat, args.scale)
                if not points or point != points[-1]:
                    points.append(point)
            if len(points) < 2:
                skipped += 1
                continue
            output_lines.append({
                "source_id": str(props.get("OBJECTID", feature.get("id", ""))),
                "name": str(props.get("RIVER_NAME") or "").strip(),
                "category": str(props.get("TYPE_") or props.get("MAJ_CAT") or "river"),
                "points_xz": points,
                "visual_width_game_units": args.visual_width,
                "width_is_measured": False,
            })
    result = {
        "format": "project-mzansi-water-lines-v1",
        "source": "eThekwini Municipality Environmental Services GIS Rivers layer 7",
        "source_file": str(args.input),
        "input_crs": "EPSG:4326",
        "game_origin_wgs84": {"longitude": args.origin_lon, "latitude": args.origin_lat},
        "game_units_per_metre": args.scale,
        "visual_width_note": "Uniform placeholder ribbon width only; not measured river width or navigable water width.",
        "line_count": len(output_lines),
        "skipped_parts_or_features": skipped,
        "lines": output_lines,
        "warning": "Review alignment against the road graph and terrain before loading. Source linework is not a surveyed bank or water polygon."
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(json.dumps({k: result[k] for k in ("line_count", "skipped_parts_or_features", "source_file", "warning")}, indent=2))


if __name__ == "__main__":
    main()
