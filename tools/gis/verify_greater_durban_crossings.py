#!/usr/bin/env python3
"""Prepare and validate a human-reviewed Greater Durban road/water crossing register.

Python standard library only. Candidate intersections are never treated as verified
structures automatically. Only explicitly reviewed records are exported to GeoJSON.
"""
from __future__ import annotations

import argparse
import csv
import json
import math
from datetime import date, datetime, timezone
from pathlib import Path

CANDIDATE_FIELDS = [
    "candidate_id", "road_objectid", "road_id", "road_name", "road_type",
    "suburb", "district", "river_objectid", "river_name", "river_id",
    "river_type", "longitude", "latitude", "screening_method",
    "candidate_status", "bridge_type", "verification_source", "verification_notes",
]
REVIEW_FIELDS = CANDIDATE_FIELDS + [
    "review_status", "crossing_type", "structure_name", "evidence_method",
    "evidence_source_url", "evidence_accessed_date", "reviewed_by",
    "review_notes", "span_m", "deck_elevation_m", "water_clearance_m",
    "deck_width_m", "road_connection_start_id", "road_connection_end_id",
]
VALID_REVIEW_STATUSES = {"verified", "rejected", "needs_review"}
VALID_CROSSING_TYPES = {
    "bridge", "culvert", "ford", "tunnel", "causeway", "other_crossing",
    "not_a_crossing",
}
VALID_EVIDENCE_METHODS = {
    "official_gis", "official_document", "survey_data",
    "street_level_imagery", "aerial_imagery", "field_observation", "other",
}
NUMERIC_FIELDS = ("span_m", "deck_elevation_m", "water_clearance_m", "deck_width_m")
IDENTITY_FIELDS = (
    "road_objectid", "road_id", "road_name", "river_objectid",
    "river_name", "longitude", "latitude",
)


def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open("r", newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle)
        if not reader.fieldnames:
            raise ValueError(f"{path} has no CSV header")
        missing = [field for field in CANDIDATE_FIELDS if field not in reader.fieldnames]
        if missing:
            raise ValueError(f"{path} is missing required columns: {', '.join(missing)}")
        return [{key: (value or "").strip() for key, value in row.items() if key}
                for row in reader]


def write_template(candidates: list[dict[str, str]], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.DictWriter(handle, fieldnames=REVIEW_FIELDS, extrasaction="ignore")
        writer.writeheader()
        for candidate in candidates:
            writer.writerow({**{field: candidate.get(field, "") for field in CANDIDATE_FIELDS},
                             **{field: "" for field in REVIEW_FIELDS if field not in CANDIDATE_FIELDS}})


def valid_coordinate(value: str, low: float, high: float) -> bool:
    try:
        number = float(value)
        return math.isfinite(number) and low <= number <= high
    except (TypeError, ValueError):
        return False


def validate_review(candidate: dict[str, str], review: dict[str, str]) -> list[str]:
    errors: list[str] = []
    cid = candidate.get("candidate_id", "<missing-id>")
    for field in IDENTITY_FIELDS:
        if (review.get(field) or "").strip() != (candidate.get(field) or "").strip():
            errors.append(f"{cid}: source identity/coordinate field '{field}' was changed; restore it from the candidate file")
    status = (review.get("review_status") or "").strip().lower()
    crossing = (review.get("crossing_type") or "").strip().lower()
    if status not in VALID_REVIEW_STATUSES:
        errors.append(f"{cid}: review_status must be one of {sorted(VALID_REVIEW_STATUSES)}")
        return errors
    if status == "verified":
        if crossing not in VALID_CROSSING_TYPES - {"not_a_crossing"}:
            errors.append(f"{cid}: verified records need a valid crossing_type (not_a_crossing is not allowed)")
        for field in ("evidence_method", "evidence_source_url", "evidence_accessed_date", "reviewed_by"):
            if not (review.get(field) or "").strip():
                errors.append(f"{cid}: verified records require {field}")
        if review.get("evidence_method", "").strip() not in VALID_EVIDENCE_METHODS:
            errors.append(f"{cid}: evidence_method must be one of {sorted(VALID_EVIDENCE_METHODS)}")
        try:
            date.fromisoformat(review.get("evidence_accessed_date", ""))
        except ValueError:
            errors.append(f"{cid}: evidence_accessed_date must use YYYY-MM-DD")
        url = review.get("evidence_source_url", "").strip().lower()
        if url and not url.startswith(("https://", "http://")):
            errors.append(f"{cid}: evidence_source_url must be an http(s) URL")
    elif status == "rejected":
        if crossing != "not_a_crossing":
            errors.append(f"{cid}: rejected records must use crossing_type=not_a_crossing")
        if not (review.get("review_notes") or "").strip():
            errors.append(f"{cid}: rejected records require review_notes explaining why")
        if not (review.get("reviewed_by") or "").strip():
            errors.append(f"{cid}: rejected records require reviewed_by")
    elif status == "needs_review":
        if crossing and crossing not in VALID_CROSSING_TYPES:
            errors.append(f"{cid}: crossing_type is not recognised")
    for field in NUMERIC_FIELDS:
        raw = (review.get(field) or "").strip()
        if raw:
            try:
                value = float(raw)
                if not math.isfinite(value) or value < 0:
                    raise ValueError
            except ValueError:
                errors.append(f"{cid}: {field} must be a non-negative number or blank")
    if crossing != "bridge":
        for field in ("span_m", "deck_elevation_m", "water_clearance_m", "deck_width_m"):
            if (review.get(field) or "").strip():
                errors.append(f"{cid}: {field} is bridge-specific; leave it blank unless crossing_type=bridge")
    if status == "verified":
        if not valid_coordinate(candidate.get("longitude", ""), -180, 180):
            errors.append(f"{cid}: candidate longitude is not valid WGS84")
        if not valid_coordinate(candidate.get("latitude", ""), -90, 90):
            errors.append(f"{cid}: candidate latitude is not valid WGS84")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--candidates", type=Path, default=Path("data/geography/bridges/greater_durban_bridge_candidates.csv"))
    parser.add_argument("--reviewed", type=Path, default=Path("data/geography/bridges/greater_durban_crossing_review.csv"))
    parser.add_argument("--output-dir", type=Path, default=Path("data/geography/bridges"))
    args = parser.parse_args()

    if not args.candidates.exists():
        raise SystemExit(f"Candidate file not found: {args.candidates}. Run Sprint 31 screening first.")
    candidates = read_csv(args.candidates)
    ids = [row.get("candidate_id", "") for row in candidates]
    duplicate_ids = sorted({cid for cid in ids if cid and ids.count(cid) > 1})
    missing_ids = [str(index + 2) for index, cid in enumerate(ids) if not cid]
    if duplicate_ids or missing_ids:
        raise SystemExit(f"Candidate IDs must be present and unique. Duplicates={duplicate_ids}; missing CSV rows={missing_ids}")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    if not args.reviewed.exists():
        write_template(candidates, args.reviewed)
        print(json.dumps({
            "status": "review_template_created",
            "candidate_count": len(candidates),
            "review_template": str(args.reviewed),
            "next_step": "Complete the review columns. Do not alter source identity or coordinate columns. Run this tool again.",
            "verified_crossings_exported": 0,
        }, indent=2))
        return 0

    reviews = read_csv(args.reviewed)
    candidate_by_id = {row["candidate_id"]: row for row in candidates}
    review_by_id: dict[str, dict[str, str]] = {}
    errors: list[str] = []
    for review in reviews:
        cid = review.get("candidate_id", "")
        if cid not in candidate_by_id:
            errors.append(f"{cid or '<blank>'}: review row does not match a candidate_id in the candidate file")
            continue
        if cid in review_by_id:
            errors.append(f"{cid}: duplicate review row")
            continue
        review_by_id[cid] = review
        errors.extend(validate_review(candidate_by_id[cid], review))

    verified = []
    rejected = 0
    needs_review = 0
    for cid, candidate in candidate_by_id.items():
        review = review_by_id.get(cid)
        if not review:
            needs_review += 1
            continue
        status = review.get("review_status", "").strip().lower()
        if status == "verified" and not any(error.startswith(cid + ":") for error in errors):
            properties = {
                "crossing_id": cid,
                "crossing_type": review.get("crossing_type", "").strip().lower(),
                "structure_name": review.get("structure_name", ""),
                "road_objectid": candidate.get("road_objectid", ""),
                "road_id": candidate.get("road_id", ""),
                "road_name": candidate.get("road_name", ""),
                "road_type": candidate.get("road_type", ""),
                "suburb": candidate.get("suburb", ""),
                "district": candidate.get("district", ""),
                "river_objectid": candidate.get("river_objectid", ""),
                "river_name": candidate.get("river_name", ""),
                "river_id": candidate.get("river_id", ""),
                "verification_status": "verified",
                "evidence_method": review.get("evidence_method", ""),
                "evidence_source_url": review.get("evidence_source_url", ""),
                "evidence_accessed_date": review.get("evidence_accessed_date", ""),
                "reviewed_by": review.get("reviewed_by", ""),
                "review_notes": review.get("review_notes", ""),
            }
            for field in NUMERIC_FIELDS:
                raw = review.get(field, "").strip()
                properties[field] = float(raw) if raw else None
            for field in ("road_connection_start_id", "road_connection_end_id"):
                properties[field] = review.get(field, "")
            verified.append({
                "type": "Feature",
                "geometry": {"type": "Point", "coordinates": [
                    float(candidate["longitude"]), float(candidate["latitude"])
                ]},
                "properties": properties,
            })
        elif status == "rejected":
            rejected += 1
        else:
            needs_review += 1

    geojson = {
        "type": "FeatureCollection",
        "name": "project_mzansi_verified_greater_durban_crossings",
        "crs": {"type": "name", "properties": {"name": "urn:ogc:def:crs:OGC:1.3:CRS84"}},
        "features": verified,
    }
    geojson_path = args.output_dir / "greater_durban_verified_crossings.geojson"
    geojson_path.write_text(json.dumps(geojson, ensure_ascii=False, indent=2), encoding="utf-8")

    report = {
        "format": "project-mzansi-crossing-verification-qa-v1",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "candidate_count": len(candidates),
        "review_rows": len(reviews),
        "verified_crossings_exported": len(verified),
        "rejected_candidates": rejected,
        "pending_or_needs_review": needs_review,
        "validation_error_count": len(errors),
        "validation_errors": errors,
        "verified_output": str(geojson_path),
        "rule": "Only valid records explicitly marked verified are exported. Rejected, pending and invalid records are excluded.",
    }
    report_path = args.output_dir / "greater_durban_crossing_verification_qa.json"
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
