#!/usr/bin/env python3
"""Screen road/river line intersections and create an unverified bridge-candidate register.

Standard-library only. Input GeoJSON must be WGS84 (EPSG:4326).
This is a screening tool: a geometric crossing is NOT proof of a bridge.
"""
from __future__ import annotations
import argparse
import csv
import json
import math
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path

EARTH_M_PER_DEG_LAT = 110540.0
EARTH_M_PER_DEG_LON = 111320.0
GRID_M = 250.0
DEDUP_M = 15.0


def read_features(path: Path) -> list[dict]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if payload.get("type") != "FeatureCollection" or not isinstance(payload.get("features"), list):
        raise ValueError(f"{path} is not a GeoJSON FeatureCollection")
    return payload["features"]


def iter_lines(geometry: dict):
    if not geometry:
        return
    kind, coords = geometry.get("type"), geometry.get("coordinates", [])
    if kind == "LineString":
        if len(coords) >= 2:
            yield coords
    elif kind == "MultiLineString":
        for line in coords:
            if len(line) >= 2:
                yield line
    else:
        raise ValueError(f"Unsupported line geometry type: {kind}")


def project(lon: float, lat: float, lon0: float, lat0: float) -> tuple[float, float]:
    # Local equirectangular projection is suitable for screening a city-sized area.
    return ((lon - lon0) * EARTH_M_PER_DEG_LON * math.cos(math.radians(lat0)),
            (lat - lat0) * EARTH_M_PER_DEG_LAT)


def unproject(x: float, y: float, lon0: float, lat0: float) -> tuple[float, float]:
    return (lon0 + x / (EARTH_M_PER_DEG_LON * math.cos(math.radians(lat0))),
            lat0 + y / EARTH_M_PER_DEG_LAT)


def cross(ax, ay, bx, by):
    return ax * by - ay * bx


def segment_intersection(a, b, c, d):
    """Return one point for a proper/touching intersection; ignore collinear overlap."""
    rx, ry = b[0] - a[0], b[1] - a[1]
    sx, sy = d[0] - c[0], d[1] - c[1]
    denom = cross(rx, ry, sx, sy)
    if abs(denom) < 1e-9:
        return None
    qx, qy = c[0] - a[0], c[1] - a[1]
    t = cross(qx, qy, sx, sy) / denom
    u = cross(qx, qy, rx, ry) / denom
    eps = 1e-9
    if -eps <= t <= 1 + eps and -eps <= u <= 1 + eps:
        return (a[0] + t * rx, a[1] + t * ry)
    return None


def segments(features, lon0, lat0, id_field, name_field, extra_fields=()):
    output = []
    for feature in features:
        props = feature.get("properties") or {}
        source_id = props.get(id_field, feature.get("id", ""))
        name = props.get(name_field, "")
        for line_index, line in enumerate(iter_lines(feature.get("geometry"))):
            points = []
            for pair in line:
                if not isinstance(pair, (list, tuple)) or len(pair) < 2:
                    continue
                lon, lat = float(pair[0]), float(pair[1])
                if not (-180 <= lon <= 180 and -90 <= lat <= 90):
                    raise ValueError("Coordinates are outside WGS84 longitude/latitude ranges")
                points.append(project(lon, lat, lon0, lat0))
            for segment_index, (a, b) in enumerate(zip(points, points[1:])):
                if math.dist(a, b) > 0:
                    output.append({
                        "a": a, "b": b, "source_id": source_id, "name": name,
                        "line_index": line_index, "segment_index": segment_index,
                        "extra": {field: props.get(field, "") for field in extra_fields},
                    })
    return output


def cells_for(segment, cell_size):
    a, b = segment["a"], segment["b"]
    min_x, max_x = sorted((a[0], b[0]))
    min_y, max_y = sorted((a[1], b[1]))
    for gx in range(math.floor(min_x / cell_size), math.floor(max_x / cell_size) + 1):
        for gy in range(math.floor(min_y / cell_size), math.floor(max_y / cell_size) + 1):
            yield gx, gy


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--roads", type=Path, default=Path("data/geography/source/greater_durban_roads.geojson"))
    parser.add_argument("--rivers", type=Path, default=Path("data/geography/hydrology/source/greater_durban_rivers.geojson"))
    parser.add_argument("--output-dir", type=Path, default=Path("data/geography/bridges"))
    parser.add_argument("--origin-lon", type=float, required=True, help="Reviewed WGS84 longitude near study-area centre")
    parser.add_argument("--origin-lat", type=float, required=True, help="Reviewed WGS84 latitude near study-area centre")
    args = parser.parse_args()

    if not args.roads.exists() or not args.rivers.exists():
        raise SystemExit("Road or river input is missing. Run Sprint 22 and Sprint 30 downloads first.")
    roads_raw, rivers_raw = read_features(args.roads), read_features(args.rivers)
    road_segments = segments(roads_raw, args.origin_lon, args.origin_lat,
                             "OBJECTID", "ROAD_NAME", ("ROAD_ID", "SUBURB", "DISTRICT", "ROAD_TYPE"))
    river_segments = segments(rivers_raw, args.origin_lon, args.origin_lat,
                              "OBJECTID", "RIVER_NAME", ("RIVERS_ID", "MAJ_CAT", "TYPE_", "STATUS"))

    grid = defaultdict(list)
    for index, river in enumerate(river_segments):
        for cell in cells_for(river, GRID_M):
            grid[cell].append(index)

    candidates = []
    seen = defaultdict(list)
    tested = 0
    for road in road_segments:
        possible = set()
        for cell in cells_for(road, GRID_M):
            possible.update(grid.get(cell, ()))
        for river_index in possible:
            river = river_segments[river_index]
            point = segment_intersection(road["a"], road["b"], river["a"], river["b"])
            if point is None:
                continue
            key = (str(road["source_id"]), str(river["source_id"]))
            if any(math.dist(point, old) <= DEDUP_M for old in seen[key]):
                continue
            seen[key].append(point)
            lon, lat = unproject(point[0], point[1], args.origin_lon, args.origin_lat)
            candidates.append({
                "candidate_id": f"X{len(candidates)+1:05d}",
                "road_objectid": road["source_id"], "road_id": road["extra"]["ROAD_ID"],
                "road_name": road["name"], "road_type": road["extra"]["ROAD_TYPE"],
                "suburb": road["extra"]["SUBURB"], "district": road["extra"]["DISTRICT"],
                "river_objectid": river["source_id"], "river_name": river["name"],
                "river_id": river["extra"]["RIVERS_ID"], "river_type": river["extra"]["TYPE_"],
                "longitude": f"{lon:.8f}", "latitude": f"{lat:.8f}",
                "screening_method": "2D_line_segment_intersection_local_equirectangular",
                "candidate_status": "unverified_geometry_candidate",
                "bridge_type": "", "verification_source": "",
                "verification_notes": "A 2D line crossing is not proof of a bridge; inspect imagery, elevation, structures and source accuracy.",
            })
            tested += 1

    args.output_dir.mkdir(parents=True, exist_ok=True)
    csv_path = args.output_dir / "greater_durban_bridge_candidates.csv"
    fields = list(candidates[0].keys()) if candidates else [
        "candidate_id","road_objectid","road_id","road_name","road_type","suburb","district",
        "river_objectid","river_name","river_id","river_type","longitude","latitude",
        "screening_method","candidate_status","bridge_type","verification_source","verification_notes"
    ]
    with csv_path.open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields)
        writer.writeheader()
        writer.writerows(candidates)

    registry_fields = [
        "bridge_id","candidate_id","bridge_name","bridge_type","road_objectid","road_name",
        "river_objectid","river_name","longitude","latitude","span_m","deck_elevation_m",
        "water_clearance_m","deck_width_m","road_connection_start_id","road_connection_end_id",
        "verification_status","verification_source","source_accessed_utc","notes"
    ]
    registry_path = args.output_dir / "greater_durban_bridge_registry_template.csv"
    with registry_path.open("w", newline="", encoding="utf-8-sig") as handle:
        csv.DictWriter(handle, fieldnames=registry_fields).writeheader()

    summary = {
        "format": "project-mzansi-bridge-screening-v1",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "inputs": {"roads": str(args.roads), "rivers": str(args.rivers)},
        "input_feature_counts": {"roads": len(roads_raw), "rivers": len(rivers_raw)},
        "screened_segment_counts": {"roads": len(road_segments), "rivers": len(river_segments)},
        "candidate_count": len(candidates),
        "projection": {
            "method": "local equirectangular screening projection",
            "origin_longitude": args.origin_lon, "origin_latitude": args.origin_lat,
            "grid_cell_metres": GRID_M, "deduplication_distance_metres": DEDUP_M,
        },
        "outputs": [str(csv_path), str(registry_path)],
        "limitations": [
            "Candidates are 2D geometry intersections only; they are not confirmed bridges.",
            "No elevation, bridge deck, culvert, ford, tunnel, railway crossing or grade-separation test is performed.",
            "Line accuracy, completeness, source CRS and geometry alignment must be reviewed.",
            "Collinear overlaps are ignored; near misses and crossings between vertices are handled only by segment intersection.",
            "The local projection is a city-scale screening approximation, not a survey or final game-coordinate transform.",
            "No game assets are generated or changed by this tool.",
        ],
    }
    report_path = args.output_dir / "greater_durban_bridge_screening_qa.json"
    report_path.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
