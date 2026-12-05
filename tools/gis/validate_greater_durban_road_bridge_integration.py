#!/usr/bin/env python3
"""Review road-graph proximity for verified crossing placement anchors.

This tool never creates graph edges or snaps road geometry. It only reports nearby
candidate road nodes and checks shared coordinate calibration metadata.
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

ROAD_FORMAT = "project-mzansi-road-graph-v1"
PLACEMENT_FORMAT = "project-mzansi-crossing-placement-v1"


def load_json(path: Path) -> dict:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"Could not read valid JSON from {path}: {exc}") from exc
    if not isinstance(value, dict):
        raise ValueError(f"{path} must contain a JSON object")
    return value


def finite(value, label: str) -> float:
    try:
        number = float(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{label} must be numeric") from exc
    if not math.isfinite(number):
        raise ValueError(f"{label} must be finite")
    return number


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--road-graph", type=Path, default=Path("data/geography/game/greater_durban_road_graph.json"))
    parser.add_argument("--placements", type=Path, default=Path("data/geography/game/greater_durban_crossing_placements.json"))
    parser.add_argument("--output", type=Path, default=Path("data/geography/qa/greater_durban_road_bridge_integration_qa.json"))
    parser.add_argument("--candidate-radius-metres", type=float, default=30.0)
    args = parser.parse_args()

    if not math.isfinite(args.candidate_radius_metres) or args.candidate_radius_metres <= 0:
        parser.error("--candidate-radius-metres must be a finite positive number")

    graph = load_json(args.road_graph)
    placements = load_json(args.placements)
    if graph.get("format") != ROAD_FORMAT:
        raise SystemExit(f"Unsupported road graph format; expected {ROAD_FORMAT}.")
    if placements.get("format") != PLACEMENT_FORMAT:
        raise SystemExit(f"Unsupported crossing placement format; expected {PLACEMENT_FORMAT}.")

    graph_origin = graph.get("origin_wgs84") or {}
    placement_origin = placements.get("origin_wgs84") or {}
    graph_scale = finite(graph.get("game_units_per_metre"), "road graph game_units_per_metre")
    placement_scale = finite(placements.get("game_units_per_metre"), "placement game_units_per_metre")
    calibration_checks = {
        "origin_longitude_match": math.isclose(
            finite(graph_origin.get("longitude"), "road graph origin longitude"),
            finite(placement_origin.get("longitude"), "placement origin longitude"),
            rel_tol=0.0, abs_tol=1e-9),
        "origin_latitude_match": math.isclose(
            finite(graph_origin.get("latitude"), "road graph origin latitude"),
            finite(placement_origin.get("latitude"), "placement origin latitude"),
            rel_tol=0.0, abs_tol=1e-9),
        "game_scale_match": math.isclose(graph_scale, placement_scale, rel_tol=0.0, abs_tol=1e-12),
        "coordinate_method_match": placements.get("coordinate_method")
            == "local_equirectangular_spherical_radius_6371008_8m_x_east_z_south",
    }
    if not all(calibration_checks.values()):
        raise SystemExit("Road graph and crossing placements do not share the same reviewed origin, scale and coordinate method. Regenerate placements after calibration.")

    raw_nodes = graph.get("nodes")
    if not isinstance(raw_nodes, list) or not raw_nodes:
        raise SystemExit("Road graph has no usable nodes.")
    nodes: list[dict] = []
    node_ids: set[str] = set()
    for row in raw_nodes:
        if not isinstance(row, dict) or "id" not in row:
            raise SystemExit("Road graph contains a malformed node.")
        node_id = str(row["id"])
        if node_id in node_ids:
            raise SystemExit(f"Duplicate road graph node ID: {node_id}")
        node_ids.add(node_id)
        nodes.append({
            "id": row["id"],
            "x": finite(row.get("x"), f"node {node_id} x"),
            "z": finite(row.get("z"), f"node {node_id} z"),
        })

    raw_placements = placements.get("placements")
    if not isinstance(raw_placements, list):
        raise SystemExit("Crossing placement manifest has no placements array.")

    reviewed: list[dict] = []
    seen_crossings: set[str] = set()
    for item in raw_placements:
        if not isinstance(item, dict):
            continue
        crossing_id = str(item.get("crossing_id", "")).strip()
        if not crossing_id or crossing_id in seen_crossings:
            raise SystemExit("Crossing placements contain a missing or duplicate crossing_id.")
        seen_crossings.add(crossing_id)
        if (item.get("verification") or {}).get("status") != "verified":
            raise SystemExit(f"{crossing_id}: placement is not explicitly verified.")
        anchor = item.get("game_anchor") or {}
        x = finite(anchor.get("x"), f"{crossing_id} anchor x")
        z = finite(anchor.get("z"), f"{crossing_id} anchor z")
        distances = []
        for node in nodes:
            distance_units = math.hypot(node["x"] - x, node["z"] - z)
            distances.append((distance_units / graph_scale, node["id"]))
        distances.sort(key=lambda entry: entry[0])
        nearest = [
            {"node_id": node_id, "distance_metres": round(distance, 3)}
            for distance, node_id in distances[:5]
        ]
        radius_candidates = [entry for entry in nearest if entry["distance_metres"] <= args.candidate_radius_metres]
        connection_ids = item.get("road_connection_ids") or {}
        declared = {
            "start": str(connection_ids.get("start") or "").strip(),
            "end": str(connection_ids.get("end") or "").strip(),
        }
        declared_status = {
            key: ("not_supplied" if not value else "node_found" if value in node_ids else "node_not_found")
            for key, value in declared.items()
        }
        crossing_type = str(item.get("crossing_type", "")).lower()
        dimensions = item.get("measured_dimensions_m") or {}
        missing_bridge_dimensions = []
        if crossing_type == "bridge":
            for key in ("span", "deck_width", "deck_elevation"):
                if dimensions.get(key) is None:
                    missing_bridge_dimensions.append(key)
        reviewed.append({
            "crossing_id": crossing_id,
            "crossing_type": crossing_type,
            "game_anchor": {"x": x, "z": z},
            "nearest_road_graph_nodes": nearest,
            "candidate_nodes_within_radius": radius_candidates,
            "declared_road_connection_ids": declared,
            "declared_connection_status": declared_status,
            "missing_bridge_measurements": missing_bridge_dimensions,
            "integration_readiness": (
                "candidate_nodes_found_review_required" if radius_candidates
                else "no_road_node_within_candidate_radius"
            ),
            "automatic_connection_created": False,
        })

    unresolved = sum(1 for row in reviewed if not row["candidate_nodes_within_radius"])
    missing_measurements = sum(1 for row in reviewed if row["missing_bridge_measurements"])
    report = {
        "format": "project-mzansi-road-bridge-integration-qa-v1",
        "road_graph_source": str(args.road_graph),
        "crossing_placement_source": str(args.placements),
        "calibration_checks": calibration_checks,
        "candidate_radius_metres": args.candidate_radius_metres,
        "road_graph_node_count": len(nodes),
        "crossing_count": len(reviewed),
        "crossings_without_nearby_road_node": unresolved,
        "bridges_with_missing_core_measurements": missing_measurements,
        "status": "review_required" if unresolved or missing_measurements or reviewed else "no_crossings_to_review",
        "crossings": reviewed,
        "safety": "Read-only proximity review. No graph edges, road snaps, bridge meshes or live-world changes are created.",
        "warnings": [
            "A nearby graph node is only a candidate, not proof of a valid road-to-bridge connection.",
            "Point-to-node distance does not validate road bearing, elevation, grade separation or topology.",
            "Review candidate nodes on a map and against source evidence before creating explicit connections."
        ]
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "status": report["status"],
        "crossing_count": len(reviewed),
        "crossings_without_nearby_road_node": unresolved,
        "bridges_with_missing_core_measurements": missing_measurements,
        "output": str(args.output),
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
