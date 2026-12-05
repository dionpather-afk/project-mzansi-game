#!/usr/bin/env python3
"""Validate explicitly approved road-to-bridge connection registry records.

Read-only: this tool never creates road edges, moves geometry or modifies the game world.
"""
from __future__ import annotations

import argparse
import json
import math
from datetime import date
from pathlib import Path

REGISTRY_FORMAT = "project-mzansi-road-bridge-connection-registry-v1"
ROAD_FORMAT = "project-mzansi-road-graph-v1"
PLACEMENT_FORMAT = "project-mzansi-crossing-placement-v1"
COORDINATE_METHOD = "local_equirectangular_spherical_radius_6371008_8m_x_east_z_south"


def read_object(path: Path) -> dict:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise SystemExit(f"Cannot read {path}: {exc}")
    if not isinstance(value, dict):
        raise SystemExit(f"{path} must contain a JSON object.")
    return value


def number(value, label: str, minimum: float | None = None) -> float:
    try:
        result = float(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{label} must be numeric") from exc
    if not math.isfinite(result) or (minimum is not None and result < minimum):
        raise ValueError(f"{label} must be finite and >= {minimum}")
    return result


def iso_date(value: str, label: str) -> None:
    try:
        date.fromisoformat(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{label} must use YYYY-MM-DD") from exc


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--registry", type=Path, default=Path("data/geography/bridges/greater_durban_road_bridge_connections.json"))
    parser.add_argument("--road-graph", type=Path, default=Path("data/geography/game/greater_durban_road_graph.json"))
    parser.add_argument("--placements", type=Path, default=Path("data/geography/game/greater_durban_crossing_placements.json"))
    parser.add_argument("--output", type=Path, default=Path("data/geography/qa/greater_durban_connection_registry_qa.json"))
    args = parser.parse_args()

    registry = read_object(args.registry)
    graph = read_object(args.road_graph)
    placements = read_object(args.placements)
    if registry.get("format") != REGISTRY_FORMAT:
        raise SystemExit(f"Unsupported registry format; expected {REGISTRY_FORMAT}.")
    if graph.get("format") != ROAD_FORMAT or placements.get("format") != PLACEMENT_FORMAT:
        raise SystemExit("Road graph or crossing placement file has an unsupported format.")

    reference = registry.get("coordinate_reference") or {}
    graph_origin = graph.get("origin_wgs84") or {}
    placement_origin = placements.get("origin_wgs84") or {}
    try:
        scale = number(reference.get("game_units_per_metre"), "registry game_units_per_metre", 0.0000001)
        graph_scale = number(graph.get("game_units_per_metre"), "road graph game_units_per_metre", 0.0000001)
        placement_scale = number(placements.get("game_units_per_metre"), "placement game_units_per_metre", 0.0000001)
        origin_lon = number(reference.get("origin_wgs84", {}).get("longitude"), "registry origin longitude")
        origin_lat = number(reference.get("origin_wgs84", {}).get("latitude"), "registry origin latitude")
        calibration_ok = (
            math.isclose(scale, graph_scale, rel_tol=0.0, abs_tol=1e-12)
            and math.isclose(scale, placement_scale, rel_tol=0.0, abs_tol=1e-12)
            and math.isclose(origin_lon, number(graph_origin.get("longitude"), "graph origin longitude"), rel_tol=0.0, abs_tol=1e-9)
            and math.isclose(origin_lon, number(placement_origin.get("longitude"), "placement origin longitude"), rel_tol=0.0, abs_tol=1e-9)
            and math.isclose(origin_lat, number(graph_origin.get("latitude"), "graph origin latitude"), rel_tol=0.0, abs_tol=1e-9)
            and math.isclose(origin_lat, number(placement_origin.get("latitude"), "placement origin latitude"), rel_tol=0.0, abs_tol=1e-9)
            and reference.get("coordinate_method") == COORDINATE_METHOD
            and placements.get("coordinate_method") == COORDINATE_METHOD
        )
    except ValueError as exc:
        raise SystemExit(f"Registry calibration is incomplete or invalid: {exc}")
    if not calibration_ok:
        raise SystemExit("Registry, road graph and crossing placements must use the same reviewed origin, scale and coordinate method.")

    nodes = graph.get("nodes")
    if not isinstance(nodes, list):
        raise SystemExit("Road graph nodes must be an array.")
    node_ids = {str(item.get("id")) for item in nodes if isinstance(item, dict) and "id" in item}
    crossing_items = placements.get("placements")
    if not isinstance(crossing_items, list):
        raise SystemExit("Crossing placements must contain a placements array.")
    crossing_ids = {
        str(item.get("crossing_id")) for item in crossing_items
        if isinstance(item, dict) and (item.get("verification") or {}).get("status") == "verified"
    }

    connections = registry.get("connections")
    if not isinstance(connections, list):
        raise SystemExit("Registry connections must be an array.")
    seen: set[str] = set()
    errors: list[str] = []
    validated: list[dict] = []
    for index, item in enumerate(connections, start=1):
        prefix = f"connection[{index}]"
        if not isinstance(item, dict):
            errors.append(f"{prefix}: record must be an object")
            continue
        cid = str(item.get("connection_id", "")).strip()
        if not cid:
            errors.append(f"{prefix}: connection_id is required")
        elif cid in seen:
            errors.append(f"{cid}: duplicate connection_id")
        seen.add(cid)
        crossing_id = str(item.get("crossing_id", "")).strip()
        if crossing_id not in crossing_ids:
            errors.append(f"{cid or prefix}: crossing_id is not present in the verified placement manifest")
        start_id = str(item.get("start_road_node_id", "")).strip()
        end_id = str(item.get("end_road_node_id", "")).strip()
        if start_id not in node_ids:
            errors.append(f"{cid or prefix}: start_road_node_id does not exist in road graph")
        if end_id not in node_ids:
            errors.append(f"{cid or prefix}: end_road_node_id does not exist in road graph")
        if start_id and start_id == end_id:
            errors.append(f"{cid or prefix}: start and end road node IDs must differ")

        if item.get("approval_status") != "approved":
            errors.append(f"{cid or prefix}: approval_status must be approved")
        for field in ("approved_by", "evidence_source_url", "approval_date"):
            if not str(item.get(field, "")).strip():
                errors.append(f"{cid or prefix}: {field} is required")
        if str(item.get("evidence_source_url", "")).strip() and not str(item["evidence_source_url"]).startswith(("https://", "http://")):
            errors.append(f"{cid or prefix}: evidence_source_url must be http(s)")
        try:
            iso_date(item.get("approval_date", ""), f"{cid} approval_date")
        except ValueError as exc:
            errors.append(str(exc))

        if str(item.get("bridge_component_path", "")).strip() != "res://scripts/world/durban/procedural_bridge_blockout.gd":
            errors.append(f"{cid or prefix}: bridge_component_path must reference the approved bridge blockout component")
        if str(item.get("approach_component_path", "")).strip() != "res://scripts/world/durban/bridge_road_approaches.gd":
            errors.append(f"{cid or prefix}: approach_component_path must reference the approved bridge approach component")
        try:
            bearing = number(item.get("bearing_degrees"), f"{cid} bearing_degrees")
            if not 0.0 <= bearing < 360.0:
                errors.append(f"{cid or prefix}: bearing_degrees must be in [0, 360)")
            dimensions = item.get("dimensions_metres") or {}
            for field in ("bridge_span", "deck_width", "deck_thickness", "support_depth", "approach_length_start", "approach_length_end", "road_width"):
                number(dimensions.get(field), f"{cid} dimensions_metres.{field}", 0.01)
            for field in ("deck_elevation", "start_road_surface_elevation", "end_road_surface_elevation"):
                number(dimensions.get(field), f"{cid} dimensions_metres.{field}")
            max_grade = number(dimensions.get("maximum_grade_ratio"), f"{cid} maximum_grade_ratio", 0.001)
            if max_grade > 1.0:
                errors.append(f"{cid or prefix}: maximum_grade_ratio must not exceed 1.0")
        except ValueError as exc:
            errors.append(str(exc))

        terrain = item.get("terrain_alignment_review") or {}
        if terrain.get("status") != "pass":
            errors.append(f"{cid or prefix}: terrain_alignment_review.status must be pass")
        for field in ("report_reference", "reviewed_by", "review_date"):
            if not str(terrain.get(field, "")).strip():
                errors.append(f"{cid or prefix}: terrain_alignment_review.{field} is required")
        try:
            iso_date(terrain.get("review_date", ""), f"{cid} terrain review_date")
        except ValueError as exc:
            errors.append(str(exc))
        validated.append({
            "connection_id": cid,
            "crossing_id": crossing_id,
            "start_road_node_id": start_id,
            "end_road_node_id": end_id,
            "approval_status": item.get("approval_status"),
            "terrain_alignment_status": terrain.get("status"),
        })

    report = {
        "format": "project-mzansi-road-bridge-connection-registry-qa-v1",
        "registry_source": str(args.registry),
        "road_graph_source": str(args.road_graph),
        "crossing_placements_source": str(args.placements),
        "calibration_match": calibration_ok,
        "road_graph_node_count": len(node_ids),
        "verified_crossing_count": len(crossing_ids),
        "registry_connection_count": len(connections),
        "valid_connection_count": len(connections) if not errors else 0,
        "status": "pass" if not errors and connections else "empty_registry" if not errors else "review_required",
        "errors": errors,
        "connections": validated,
        "safety": "Read-only validation. No road edges, bridge geometry, terrain or live-world content is modified.",
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({"status": report["status"], "connection_count": len(connections), "error_count": len(errors), "output": str(args.output)}, indent=2))
    return 0 if not errors else 2


if __name__ == "__main__":
    raise SystemExit(main())
