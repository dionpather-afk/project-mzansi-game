#!/usr/bin/env python3
"""Audit the four-area Greater Durban GeoJSON extraction before graph conversion.

Uses only Python's standard library. Reads source files without changing them.
Checks per-area coverage, OBJECTID overlap, merged-file completeness, geometry
validity, coordinate bounds and road-name coverage.
"""
from __future__ import annotations

import argparse
import json
import math
from collections import Counter
from pathlib import Path

AREA_FILES = {
    "durban_cbd_point": "durban_cbd_point.geojson",
    "cato_manor": "cato_manor.geojson",
    "kwamashu_bridge_city": "kwamashu_bridge_city.geojson",
    "umlazi": "umlazi.geojson",
}


def read_collection(path: Path) -> list[dict]:
    if not path.is_file():
        raise FileNotFoundError(f"Required extraction file missing: {path}")
    payload = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict) or payload.get("type") != "FeatureCollection":
        raise ValueError(f"{path} is not a GeoJSON FeatureCollection")
    features = payload.get("features")
    if not isinstance(features, list):
        raise ValueError(f"{path} has no valid features array")
    return features


def line_parts(geometry: dict) -> list[list[list[float]]]:
    kind = geometry.get("type")
    coordinates = geometry.get("coordinates", [])
    if kind == "LineString":
        return [coordinates]
    if kind == "MultiLineString":
        return coordinates
    return []


def feature_summary(features: list[dict]) -> dict:
    ids = Counter()
    names = Counter()
    suburbs = Counter()
    districts = Counter()
    geometry_types = Counter()
    invalid_geometry = []
    all_lon: list[float] = []
    all_lat: list[float] = []
    missing_ids = 0
    missing_names = 0

    for index, feature in enumerate(features):
        properties = feature.get("properties") or {}
        oid = properties.get("OBJECTID", feature.get("id"))
        if oid is None:
            missing_ids += 1
        else:
            ids[str(oid)] += 1
        name = str(properties.get("ROAD_NAME") or properties.get("ROAD_LABEL") or "").strip()
        if name:
            names[name] += 1
        else:
            missing_names += 1
        suburbs[str(properties.get("SUBURB") or "UNLABELLED")] += 1
        districts[str(properties.get("DISTRICT") or "UNLABELLED")] += 1

        geometry = feature.get("geometry") or {}
        geometry_types[str(geometry.get("type") or "MISSING")] += 1
        parts = line_parts(geometry)
        valid_points = 0
        for part in parts:
            for point in part:
                try:
                    lon, lat = float(point[0]), float(point[1])
                    if not math.isfinite(lon) or not math.isfinite(lat):
                        continue
                    if not (-180 <= lon <= 180 and -90 <= lat <= 90):
                        continue
                    all_lon.append(lon)
                    all_lat.append(lat)
                    valid_points += 1
                except (TypeError, ValueError, IndexError, OverflowError):
                    continue
        if not parts or valid_points < 2:
            invalid_geometry.append({"index": index, "objectid": oid, "type": geometry.get("type")})

    bbox = None
    if all_lon:
        bbox = {
            "min_longitude": min(all_lon), "min_latitude": min(all_lat),
            "max_longitude": max(all_lon), "max_latitude": max(all_lat),
        }
    return {
        "feature_count": len(features),
        "unique_objectid_count": len(ids),
        "duplicate_objectids": {key: count for key, count in ids.items() if count > 1},
        "missing_objectid_count": missing_ids,
        "unique_named_road_count": len(names),
        "missing_road_name_count": missing_names,
        "top_road_names": [{"name": name, "feature_count": count} for name, count in names.most_common(30)],
        "suburb_feature_counts": dict(sorted(suburbs.items())),
        "district_feature_counts": dict(sorted(districts.items())),
        "geometry_type_counts": dict(geometry_types),
        "invalid_line_geometry_count": len(invalid_geometry),
        "invalid_line_geometry_sample": invalid_geometry[:50],
        "bounding_box_wgs84": bbox,
        "_ids": set(ids),
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", type=Path, default=Path("data/geography/source"))
    parser.add_argument("--output", type=Path, default=Path("data/geography/qa/greater_durban_extraction_audit.json"))
    args = parser.parse_args()

    per_area: dict[str, dict] = {}
    all_area_ids: dict[str, set[str]] = {}
    all_area_features = 0
    missing_id_by_area = {}
    for area, filename in AREA_FILES.items():
        features = read_collection(args.source_dir / filename)
        summary = feature_summary(features)
        all_area_features += len(features)
        all_area_ids[area] = summary.pop("_ids")
        missing_id_by_area[area] = summary["missing_objectid_count"]
        per_area[area] = summary

    merged_features = read_collection(args.source_dir / "greater_durban_roads.geojson")
    merged = feature_summary(merged_features)
    merged_ids = merged.pop("_ids")

    id_areas: dict[str, list[str]] = {}
    for area, ids in all_area_ids.items():
        for object_id in ids:
            id_areas.setdefault(object_id, []).append(area)
    overlap_ids = {key: areas for key, areas in id_areas.items() if len(areas) > 1}
    union_ids = set(id_areas)
    missing_from_merged = sorted(union_ids - merged_ids)
    unexpected_in_merged = sorted(merged_ids - union_ids)

    warnings = []
    if any(missing_id_by_area.values()):
        warnings.append("Some source features have no OBJECTID; the downloader's merge-by-OBJECTID may omit them.")
    if overlap_ids:
        warnings.append("Area filters overlap; compare the merged unique count with the per-area raw totals.")
    if missing_from_merged:
        warnings.append("Merged file is missing OBJECTIDs found in one or more area files.")
    if unexpected_in_merged:
        warnings.append("Merged file contains OBJECTIDs not present in the four individual area files.")
    if merged["invalid_line_geometry_count"]:
        warnings.append("Merged file contains empty, unsupported or invalid line geometry.")
    if merged["bounding_box_wgs84"] is None:
        warnings.append("Merged file has no valid line coordinates.")

    report = {
        "audit": "Project Mzansi Greater Durban extraction audit",
        "source_directory": str(args.source_dir),
        "per_area": per_area,
        "per_area_raw_feature_total": all_area_features,
        "union_unique_objectid_count": len(union_ids),
        "overlap_objectid_count": len(overlap_ids),
        "overlap_objectid_sample": dict(list(sorted(overlap_ids.items()))[:100]),
        "missing_objectid_count_by_area": missing_id_by_area,
        "merged_file": merged,
        "merged_unique_objectid_count": len(merged_ids),
        "missing_from_merged_count": len(missing_from_merged),
        "missing_from_merged_sample": missing_from_merged[:100],
        "unexpected_in_merged_count": len(unexpected_in_merged),
        "unexpected_in_merged_sample": unexpected_in_merged[:100],
        "warnings": warnings,
        "review_note": "This audit checks extraction integrity and area-filter overlap. It does not prove complete geographic coverage, road connectivity, correct junctions or commercial-use permission."
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "per_area_raw_feature_total": all_area_features,
        "union_unique_objectid_count": len(union_ids),
        "overlap_objectid_count": len(overlap_ids),
        "merged_unique_objectid_count": len(merged_ids),
        "missing_from_merged_count": len(missing_from_merged),
        "unexpected_in_merged_count": len(unexpected_in_merged),
        "warnings": warnings,
        "output": str(args.output)
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
