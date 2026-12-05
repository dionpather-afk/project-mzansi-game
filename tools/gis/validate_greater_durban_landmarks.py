#!/usr/bin/env python3
"""Validate manually reviewed Greater Durban landmark control points.

Reads the CSV register and writes a GeoJSON of verified points only. It never
geocodes addresses or invents coordinates. Uses Python's standard library.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
from collections import Counter
from pathlib import Path

REQUIRED = {
    "durban_city_hall": "CBD",
    "moses_mabhida_stadium": "CBD_Beachfront",
    "ushaka_marine_world": "Point",
    "cato_manor_heritage_centre": "Cato_Manor",
    "bridge_city_shopping_centre": "KwaMashu",
    "umlazi_mega_city": "Umlazi",
    "kwamnyandu_shopping_centre": "Umlazi",
}
FIELDS = {
    "landmark_id", "region", "name", "category", "priority", "address",
    "latitude", "longitude", "source_url", "verification_status", "notes",
}


def haversine_m(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    radius = 6371008.8
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp = math.radians(lat2 - lat1)
    dl = math.radians(lon2 - lon1)
    value = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * radius * math.asin(min(1.0, math.sqrt(value)))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=Path("data/geography/landmarks/greater_durban_landmark_control_points.csv"))
    parser.add_argument("--report", type=Path, default=Path("data/geography/qa/greater_durban_landmark_qa.json"))
    parser.add_argument("--geojson", type=Path, default=Path("data/geography/game/greater_durban_landmarks.geojson"))
    args = parser.parse_args()
    if not args.input.is_file():
        parser.error(f"Landmark CSV not found: {args.input}")

    with args.input.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        headers = set(reader.fieldnames or [])
        missing_fields = sorted(FIELDS - headers)
        if missing_fields:
            parser.error("CSV is missing required columns: " + ", ".join(missing_fields))
        rows = list(reader)

    seen_ids = Counter()
    verified = []
    pending = []
    errors = []
    region_counts = Counter()
    coordinate_keys = {}
    for index, row in enumerate(rows, start=2):
        landmark_id = (row.get("landmark_id") or "").strip()
        region = (row.get("region") or "").strip()
        name = (row.get("name") or "").strip()
        address = (row.get("address") or "").strip()
        seen_ids[landmark_id] += 1
        if not landmark_id or not name or not address:
            errors.append({"row": index, "landmark_id": landmark_id, "issue": "missing landmark ID, name or address"})
            continue
        if landmark_id in REQUIRED and region != REQUIRED[landmark_id]:
            errors.append({"row": index, "landmark_id": landmark_id, "issue": f"expected region {REQUIRED[landmark_id]}, found {region}"})
        lat_raw, lon_raw = (row.get("latitude") or "").strip(), (row.get("longitude") or "").strip()
        if not lat_raw or not lon_raw:
            pending.append({"landmark_id": landmark_id, "name": name, "region": region, "status": "coordinates_pending"})
            continue
        try:
            lat, lon = float(lat_raw), float(lon_raw)
            if not math.isfinite(lat) or not math.isfinite(lon) or not (-90 <= lat <= 90) or not (-180 <= lon <= 180):
                raise ValueError("coordinates outside valid WGS84 ranges")
        except (ValueError, TypeError, OverflowError) as exc:
            errors.append({"row": index, "landmark_id": landmark_id, "issue": str(exc)})
            continue
        key = (round(lat, 7), round(lon, 7))
        if key in coordinate_keys:
            errors.append({"row": index, "landmark_id": landmark_id, "issue": f"duplicate coordinate with {coordinate_keys[key]}"})
        else:
            coordinate_keys[key] = landmark_id
        if not (30.7 <= lon <= 31.3 and -30.0 <= lat <= -29.5):
            errors.append({"row": index, "landmark_id": landmark_id, "issue": "coordinate is outside the broad Durban-area sanity envelope; review source"})
            continue
        if not (row.get("source_url") or "").strip():
            errors.append({"row": index, "landmark_id": landmark_id, "issue": "verified coordinate has no source URL"})
            continue
        if (row.get("verification_status") or "").strip().lower() not in {"verified", "gis_verified", "field_verified"}:
            pending.append({"landmark_id": landmark_id, "name": name, "region": region, "status": "coordinates_entered_but_not_verified"})
            continue
        region_counts[region] += 1
        verified.append({
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": [lon, lat]},
            "properties": {
                "landmark_id": landmark_id,
                "name": name,
                "region": region,
                "category": row.get("category", ""),
                "priority": row.get("priority", ""),
                "address": address,
                "source_url": row.get("source_url", ""),
                "verification_status": row.get("verification_status", ""),
                "notes": row.get("notes", ""),
            },
        })

    duplicate_ids = sorted(key for key, count in seen_ids.items() if key and count > 1)
    missing_ids = sorted(set(REQUIRED) - set(seen_ids))
    unexpected_ids = sorted(set(seen_ids) - set(REQUIRED))
    if duplicate_ids:
        errors.append({"issue": "duplicate landmark IDs", "landmark_ids": duplicate_ids})
    if missing_ids:
        errors.append({"issue": "required P1 anchors missing", "landmark_ids": missing_ids})
    if unexpected_ids:
        errors.append({"issue": "unrecognised landmark IDs; review before accepting", "landmark_ids": unexpected_ids})

    distances = {}
    city_hall = next((item for item in verified if item["properties"]["landmark_id"] == "durban_city_hall"), None)
    if city_hall:
        city_lon, city_lat = city_hall["geometry"]["coordinates"]
        for item in verified:
            props = item["properties"]
            lon, lat = item["geometry"]["coordinates"]
            distances[props["landmark_id"]] = round(haversine_m(city_lat, city_lon, lat, lon), 1)

    report = {
        "input": str(args.input),
        "required_p1_anchor_count": len(REQUIRED),
        "csv_row_count": len(rows),
        "verified_landmark_count": len(verified),
        "pending_landmark_count": len(pending),
        "pending_landmarks": pending,
        "verified_counts_by_region": dict(sorted(region_counts.items())),
        "missing_required_landmark_ids": missing_ids,
        "unexpected_landmark_ids": unexpected_ids,
        "duplicate_landmark_ids": duplicate_ids,
        "errors": errors,
        "distance_from_durban_city_hall_metres": distances,
        "acceptance": "PASS" if len(verified) == len(REQUIRED) and not errors and not pending else "PENDING",
        "notes": [
            "Coordinates are never inferred from street addresses.",
            "Only rows explicitly marked verified, gis_verified or field_verified with a source URL are exported to GeoJSON.",
            "The broad Durban-area envelope is a sanity check, not a boundary definition.",
            "Distances are straight-line checks, not road travel distances.",
        ],
    }
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    args.geojson.parent.mkdir(parents=True, exist_ok=True)
    args.geojson.write_text(json.dumps({"type": "FeatureCollection", "features": verified}, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "acceptance": report["acceptance"],
        "verified_landmark_count": len(verified),
        "pending_landmark_count": len(pending),
        "errors": errors,
        "report": str(args.report),
        "geojson": str(args.geojson),
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
