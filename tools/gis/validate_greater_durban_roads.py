#!/usr/bin/env python3
"""Validate extracted Greater Durban GeoJSON and create a lightweight SVG preview.

Uses only Python's standard library. It never changes the source GeoJSON.
"""
from __future__ import annotations

import argparse
import json
import math
from collections import Counter
from pathlib import Path

EARTH_RADIUS_M = 6371008.8


def haversine(a: list[float], b: list[float]) -> float:
    lon1, lat1, lon2, lat2 = map(math.radians, (a[0], a[1], b[0], b[1]))
    dlat, dlon = lat2 - lat1, lon2 - lon1
    h = math.sin(dlat / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon / 2) ** 2
    return 2 * EARTH_RADIUS_M * math.asin(min(1.0, math.sqrt(h)))


def parts_for(geometry: dict) -> list[list[list[float]]]:
    kind, coords = geometry.get("type"), geometry.get("coordinates", [])
    if kind == "LineString":
        return [coords]
    if kind == "MultiLineString":
        return coords
    return []


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="Merged Sprint 22 GeoJSON file")
    parser.add_argument("--output-dir", type=Path, default=Path("data/geography/qa"))
    parser.add_argument("--expected-count", type=int, default=3424,
                        help="Initial Sprint 22 unique feature count; use 0 to disable")
    args = parser.parse_args()
    if not args.input.is_file():
        parser.error(f"Input file not found: {args.input}")

    data = json.loads(args.input.read_text(encoding="utf-8"))
    features = data.get("features", [])
    issues = []
    object_ids = Counter()
    geometry_types = Counter()
    area_counts = Counter()
    district_counts = Counter()
    road_name_counts = Counter()
    all_points: list[tuple[float, float]] = []
    valid_features = 0
    invalid_coordinates = 0
    empty_geometries = 0
    zero_length_parts = 0
    length_comparisons = []
    svg_segments: list[tuple[list[tuple[float, float]], str]] = []

    for index, feature in enumerate(features):
        props = feature.get("properties") or {}
        geom = feature.get("geometry") or {}
        oid = props.get("OBJECTID", feature.get("id"))
        if oid is not None:
            object_ids[str(oid)] += 1
        area = str(props.get("SUBURB") or props.get("DISTRICT") or "UNLABELLED")
        area_counts[area] += 1
        district_counts[str(props.get("DISTRICT") or "UNLABELLED")] += 1
        road_name = str(props.get("ROAD_NAME") or props.get("ROAD_LABEL") or "").strip()
        if road_name:
            road_name_counts[road_name] += 1

        geometry_types[str(geom.get("type") or "MISSING")] += 1
        parts = parts_for(geom)
        if not parts:
            empty_geometries += 1
            issues.append(f"Feature {oid or index}: missing/unsupported line geometry")
            continue

        feature_ok = False
        feature_length = 0.0
        for part in parts:
            clean = []
            for coordinate in part:
                if len(coordinate) < 2:
                    invalid_coordinates += 1
                    continue
                lon, lat = float(coordinate[0]), float(coordinate[1])
                if not (-180 <= lon <= 180 and -90 <= lat <= 90):
                    invalid_coordinates += 1
                    continue
                clean.append((lon, lat))
                all_points.append((lon, lat))
            if len(clean) < 2:
                zero_length_parts += 1
                continue
            feature_ok = True
            for a, b in zip(clean, clean[1:]):
                feature_length += haversine([a[0], a[1]], [b[0], b[1]])
            svg_segments.append((clean, area))
        if feature_ok:
            valid_features += 1
            source_length = props.get("LENGTH_M")
            try:
                source_length = float(source_length)
                if source_length > 0 and feature_length > 0:
                    length_comparisons.append(feature_length / source_length)
            except (TypeError, ValueError):
                pass

    duplicate_ids = {key: count for key, count in object_ids.items() if count > 1}
    if duplicate_ids:
        issues.append(f"{len(duplicate_ids)} duplicated OBJECTID values")
    if invalid_coordinates:
        issues.append(f"{invalid_coordinates} invalid coordinate pairs")
    if empty_geometries:
        issues.append(f"{empty_geometries} features have missing/unsupported geometry")
    if args.expected_count and len(features) != args.expected_count:
        issues.append(f"Feature count {len(features)} differs from initial expected count {args.expected_count}; check live source changes and overlap between area filters")

    bbox = None
    if all_points:
        lons, lats = zip(*all_points)
        bbox = {"min_lon": min(lons), "min_lat": min(lats),
                "max_lon": max(lons), "max_lat": max(lats)}

    ratios = sorted(length_comparisons)
    median_ratio = ratios[len(ratios) // 2] if ratios else None
    report = {
        "input": str(args.input),
        "feature_count": len(features),
        "valid_line_features": valid_features,
        "geometry_types": dict(geometry_types),
        "unique_objectids": len(object_ids),
        "duplicate_objectids": duplicate_ids,
        "invalid_coordinate_pairs": invalid_coordinates,
        "empty_or_unsupported_geometries": empty_geometries,
        "single_or_zero_vertex_parts": zero_length_parts,
        "suburb_feature_counts": dict(sorted(area_counts.items())),
        "district_feature_counts": dict(sorted(district_counts.items())),
        "unique_named_roads": len(road_name_counts),
        "bounding_box_wgs84": bbox,
        "median_geometry_to_source_length_ratio": median_ratio,
        "issues": issues,
        "review_note": "Automated checks do not prove road connectivity, correct junctions, bridge separation or complete regional coverage. Review the SVG against authoritative map references."
    }

    args.output_dir.mkdir(parents=True, exist_ok=True)
    (args.output_dir / "greater_durban_roads_qa.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")

    if all_points:
        width, height, pad = 1400, 1000, 35
        min_lon, min_lat, max_lon, max_lat = bbox["min_lon"], bbox["min_lat"], bbox["max_lon"], bbox["max_lat"]
        lon_span, lat_span = max(max_lon - min_lon, 1e-9), max(max_lat - min_lat, 1e-9)
        scale = min((width - 2 * pad) / lon_span, (height - 2 * pad) / lat_span)
        draw_w, draw_h = lon_span * scale, lat_span * scale
        xoff, yoff = (width - draw_w) / 2, (height - draw_h) / 2
        palette = ["#2457a6", "#b45b18", "#25845c", "#8546a8", "#777777"]
        area_keys = sorted({area for _, area in svg_segments})
        color_for = {area: palette[i % len(palette)] for i, area in enumerate(area_keys)}
        lines = []
        for points, area in svg_segments:
            coords = []
            for lon, lat in points:
                x = xoff + (lon - min_lon) * scale
                y = height - (yoff + (lat - min_lat) * scale)
                coords.append(f"{x:.1f},{y:.1f}")
            lines.append(f'<polyline points="{" ".join(coords)}" fill="none" stroke="{color_for[area]}" stroke-width="1.15" stroke-linecap="round" stroke-linejoin="round"/>')
        legend = []
        for i, area in enumerate(area_keys):
            y = 24 + i * 20
            legend.append(f'<rect x="20" y="{y-10}" width="12" height="12" fill="{color_for[area]}"/><text x="38" y="{y}" font-size="13">{area}</text>')
        svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">
<rect width="100%" height="100%" fill="#fbfbfb"/>
<g>{''.join(lines)}</g><g font-family="Arial,sans-serif" fill="#222">{''.join(legend)}</g>
<text x="20" y="{height-16}" font-family="Arial,sans-serif" font-size="12" fill="#444">Greater Durban municipal road centreline preview • WGS84 • visual QA only</text>
</svg>'''
        (args.output_dir / "greater_durban_roads_preview.svg").write_text(svg, encoding="utf-8")

    print(json.dumps({
        "feature_count": len(features),
        "valid_line_features": valid_features,
        "geometry_types": dict(geometry_types),
        "unique_named_roads": len(road_name_counts),
        "duplicate_objectid_count": len(duplicate_ids),
        "invalid_coordinate_pairs": invalid_coordinates,
        "issues": issues,
        "outputs": [str(args.output_dir / "greater_durban_roads_qa.json"),
                    str(args.output_dir / "greater_durban_roads_preview.svg") if all_points else None]
    }, indent=2))


if __name__ == "__main__":
    main()
