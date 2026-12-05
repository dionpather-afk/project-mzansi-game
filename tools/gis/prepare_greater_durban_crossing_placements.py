#!/usr/bin/env python3
"""Prepare game-space placement records from explicitly verified crossing points.

This creates a data manifest only. It does not create meshes or modify the live world.
Coordinates use the same local equirectangular screening convention as Sprint 31;
they are not survey-grade and must be calibrated against the final road/terrain origin.
"""
from __future__ import annotations

import argparse
import json
import math
from datetime import datetime, timezone
from pathlib import Path

EARTH_RADIUS_M = 6371008.8
ALLOWED_TYPES = {"bridge", "culvert", "ford", "tunnel", "causeway", "other_crossing"}


def project(lon: float, lat: float, lon0: float, lat0: float) -> tuple[float, float]:
    lat0_rad = math.radians(lat0)
    east_m = EARTH_RADIUS_M * math.radians(lon - lon0) * math.cos(lat0_rad)
    north_m = EARTH_RADIUS_M * math.radians(lat - lat0)
    return east_m, north_m


def finite_number(value, label: str, minimum: float = 0.0):
    if value is None or value == "":
        return None
    number = float(value)
    if not math.isfinite(number) or number < minimum:
        raise ValueError(f"{label} must be a finite number >= {minimum}")
    return number


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verified", type=Path, default=Path("data/geography/bridges/greater_durban_verified_crossings.geojson"))
    parser.add_argument("--output", type=Path, default=Path("data/geography/game/greater_durban_crossing_placements.json"))
    parser.add_argument("--origin-lon", type=float, required=True, help="Reviewed WGS84 longitude used by the shared world calibration")
    parser.add_argument("--origin-lat", type=float, required=True, help="Reviewed WGS84 latitude used by the shared world calibration")
    parser.add_argument("--game-units-per-metre", type=float, required=True, help="Must match the final road and terrain calibration")
    args = parser.parse_args()

    if not args.verified.exists():
        raise SystemExit(f"Verified crossing file not found: {args.verified}. Complete Sprint 31/32 first.")
    if not (-180 <= args.origin_lon <= 180 and -90 <= args.origin_lat <= 90):
        raise SystemExit("Origin must be valid WGS84 longitude/latitude.")
    if not math.isfinite(args.game_units_per_metre) or args.game_units_per_metre <= 0:
        raise SystemExit("--game-units-per-metre must be a finite positive number.")

    payload = json.loads(args.verified.read_text(encoding="utf-8"))
    if payload.get("type") != "FeatureCollection" or not isinstance(payload.get("features"), list):
        raise SystemExit("Verified input must be a GeoJSON FeatureCollection.")

    placements = []
    seen = set()
    skipped = []
    for index, feature in enumerate(payload["features"], start=1):
        props = feature.get("properties") or {}
        crossing_id = str(props.get("crossing_id", "")).strip()
        geometry = feature.get("geometry") or {}
        coords = geometry.get("coordinates") if geometry.get("type") == "Point" else None
        if not crossing_id or crossing_id in seen:
            skipped.append({"row": index, "reason": "missing_or_duplicate_crossing_id"})
            continue
        seen.add(crossing_id)
        if props.get("verification_status") != "verified":
            skipped.append({"crossing_id": crossing_id, "reason": "not_explicitly_verified"})
            continue
        crossing_type = str(props.get("crossing_type", "")).strip().lower()
        if crossing_type not in ALLOWED_TYPES:
            skipped.append({"crossing_id": crossing_id, "reason": "unsupported_or_missing_crossing_type"})
            continue
        if not isinstance(coords, list) or len(coords) < 2:
            skipped.append({"crossing_id": crossing_id, "reason": "missing_point_geometry"})
            continue
        lon, lat = float(coords[0]), float(coords[1])
        if not (-180 <= lon <= 180 and -90 <= lat <= 90):
            skipped.append({"crossing_id": crossing_id, "reason": "invalid_wgs84_coordinate"})
            continue
        east_m, north_m = project(lon, lat, args.origin_lon, args.origin_lat)
        scale = args.game_units_per_metre
        span = finite_number(props.get("span_m"), "span_m")
        width = finite_number(props.get("deck_width_m"), "deck_width_m")
        deck = finite_number(props.get("deck_elevation_m"), "deck_elevation_m", -1000000.0)
        clearance = finite_number(props.get("water_clearance_m"), "water_clearance_m")
        placements.append({
            "crossing_id": crossing_id,
            "crossing_type": crossing_type,
            "structure_name": props.get("structure_name", ""),
            "road": {"objectid": props.get("road_objectid"), "id": props.get("road_id"), "name": props.get("road_name", "")},
            "waterway": {"objectid": props.get("river_objectid"), "id": props.get("river_id"), "name": props.get("river_name", "")},
            "source_wgs84": {"longitude": lon, "latitude": lat},
            "game_anchor": {"x": round(east_m * scale, 4), "z": round(-north_m * scale, 4)},
            "measured_dimensions_m": {"span": span, "deck_width": width, "deck_elevation": deck, "water_clearance": clearance},
            "geometry_readiness": "verified_location_only" if crossing_type != "bridge" else "verified_bridge_location_dimensions_may_be_incomplete",
            "verification": {"status": "verified", "method": props.get("evidence_method", ""), "source_url": props.get("evidence_source_url", ""), "accessed_date": props.get("evidence_accessed_date", ""), "reviewed_by": props.get("reviewed_by", "")},
            "road_connection_ids": {"start": props.get("road_connection_start_id", ""), "end": props.get("road_connection_end_id", "")},
            "placement_rule": "Anchor only; do not generate a bridge deck, banks, collision or road snap until dimensions, elevations and connected road geometry are independently validated."
        })

    result = {
        "format": "project-mzansi-crossing-placement-v1",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "source": str(args.verified),
        "coordinate_method": "local_equirectangular_spherical_radius_6371008_8m_x_east_z_south",
        "origin_wgs84": {"longitude": args.origin_lon, "latitude": args.origin_lat},
        "game_units_per_metre": args.game_units_per_metre,
        "placement_count": len(placements),
        "skipped_count": len(skipped),
        "placements": placements,
        "skipped": skipped,
        "safety": "Data preparation only. No structures are generated or attached to the playable world. Missing measurements remain null; no dimensions or elevations are inferred."
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"status": "placement_manifest_created", "placement_count": len(placements), "skipped_count": len(skipped), "output": str(args.output)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
