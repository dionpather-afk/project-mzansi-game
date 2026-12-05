#!/usr/bin/env python3
"""Topology and connectivity QA for a generated Project Mzansi road graph.

Uses only the Python standard library. Reads but never modifies the graph.
Reports disconnected components, isolated/dangling nodes, invalid references,
duplicate edges and suspiciously long segments. It does not auto-connect roads.
"""
from __future__ import annotations

import argparse
import json
import math
from collections import Counter, defaultdict, deque
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="Sprint 23 greater_durban_road_graph.json")
    parser.add_argument("--output", type=Path, default=Path("data/geography/qa/greater_durban_graph_qa.json"))
    parser.add_argument("--long-edge-units", type=float, default=100.0,
                        help="Flag edges longer than this game-unit distance; diagnostic only")
    args = parser.parse_args()
    if not args.input.is_file():
        parser.error(f"Graph file not found: {args.input}")
    if args.long_edge_units <= 0:
        parser.error("--long-edge-units must be positive")

    payload = json.loads(args.input.read_text(encoding="utf-8"))
    if not isinstance(payload, dict) or payload.get("format") != "project-mzansi-road-graph-v1":
        parser.error("Unsupported graph format; expected project-mzansi-road-graph-v1")
    raw_nodes = payload.get("nodes", [])
    raw_edges = payload.get("edges", [])
    if not isinstance(raw_nodes, list) or not isinstance(raw_edges, list):
        parser.error("Graph nodes and edges must both be arrays")

    nodes: dict[int, tuple[float, float]] = {}
    duplicate_node_ids: list[int] = []
    malformed_nodes: list[int] = []
    for index, node in enumerate(raw_nodes):
        try:
            node_id = int(node["id"])
            x, z = float(node["x"]), float(node["z"])
            if not math.isfinite(x) or not math.isfinite(z):
                raise ValueError("non-finite coordinate")
            if node_id in nodes:
                duplicate_node_ids.append(node_id)
            else:
                nodes[node_id] = (x, z)
        except (KeyError, TypeError, ValueError, OverflowError):
            malformed_nodes.append(index)

    adjacency: dict[int, set[int]] = {node_id: set() for node_id in nodes}
    duplicate_edges: list[list[int]] = []
    invalid_edges: list[dict] = []
    long_edges: list[dict] = []
    seen_edges: set[tuple[int, int]] = set()
    edge_lengths: list[float] = []

    for index, edge in enumerate(raw_edges):
        try:
            a, b = int(edge["from"]), int(edge["to"])
            cost = float(edge["cost"])
            if a not in nodes or b not in nodes or a == b or not math.isfinite(cost) or cost <= 0:
                raise ValueError("invalid endpoint or cost")
        except (KeyError, TypeError, ValueError, OverflowError):
            invalid_edges.append({"index": index, "edge": edge})
            continue
        key = (min(a, b), max(a, b))
        if key in seen_edges:
            duplicate_edges.append([a, b])
            continue
        seen_edges.add(key)
        adjacency[a].add(b)
        adjacency[b].add(a)
        edge_lengths.append(cost)
        if cost > args.long_edge_units:
            long_edges.append({"from": a, "to": b, "cost": round(cost, 3)})

    degree = {node_id: len(neighbours) for node_id, neighbours in adjacency.items()}
    isolated = sorted(node_id for node_id, value in degree.items() if value == 0)
    dangling = sorted(node_id for node_id, value in degree.items() if value == 1)
    visited: set[int] = set()
    components: list[dict] = []
    for root in adjacency:
        if root in visited:
            continue
        queue = deque([root])
        visited.add(root)
        members = []
        while queue:
            current = queue.popleft()
            members.append(current)
            for neighbour in adjacency[current]:
                if neighbour not in visited:
                    visited.add(neighbour)
                    queue.append(neighbour)
        xs = [nodes[item][0] for item in members]
        zs = [nodes[item][1] for item in members]
        components.append({
            "node_count": len(members),
            "edge_count": sum(degree[item] for item in members) // 2,
            "bounds_game_units": {
                "min_x": round(min(xs), 3), "max_x": round(max(xs), 3),
                "min_z": round(min(zs), 3), "max_z": round(max(zs), 3),
            },
            "sample_node_ids": sorted(members)[:12],
        })
    components.sort(key=lambda item: item["node_count"], reverse=True)

    sorted_lengths = sorted(edge_lengths)
    def percentile(values: list[float], fraction: float) -> float | None:
        if not values:
            return None
        return round(values[min(len(values) - 1, int((len(values) - 1) * fraction))], 3)

    qa = {
        "input": str(args.input),
        "format": payload.get("format"),
        "node_count": len(nodes),
        "edge_count": len(seen_edges),
        "malformed_nodes": malformed_nodes,
        "duplicate_node_ids": duplicate_node_ids,
        "invalid_edges": invalid_edges,
        "duplicate_edges": duplicate_edges,
        "connected_component_count": len(components),
        "components_largest_first": components,
        "isolated_node_count": len(isolated),
        "isolated_node_ids_sample": isolated[:100],
        "degree_one_dangling_node_count": len(dangling),
        "degree_one_node_ids_sample": dangling[:100],
        "degree_histogram": {str(k): v for k, v in sorted(Counter(degree.values()).items())},
        "edge_length_game_units": {
            "min": round(min(sorted_lengths), 3) if sorted_lengths else None,
            "median": percentile(sorted_lengths, 0.5),
            "p95": percentile(sorted_lengths, 0.95),
            "max": round(max(sorted_lengths), 3) if sorted_lengths else None,
        },
        "long_edge_threshold_game_units": args.long_edge_units,
        "long_edge_count": len(long_edges),
        "long_edges_sample": long_edges[:100],
        "warnings": [
            "Disconnected components may be legitimate separate road sections or extraction gaps; inspect their map locations.",
            "Degree-one nodes can be valid dead ends and are not automatically errors.",
            "Long edges may be valid arterials or may indicate missing intermediate geometry; inspect before changing.",
            "This checker does not infer geometric crossings, bridge elevation, one-way rules or turn restrictions.",
            "No nodes or edges are automatically joined, deleted or rewritten."
        ]
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "node_count": qa["node_count"],
        "edge_count": qa["edge_count"],
        "connected_component_count": qa["connected_component_count"],
        "isolated_node_count": qa["isolated_node_count"],
        "degree_one_dangling_node_count": qa["degree_one_dangling_node_count"],
        "invalid_edge_count": len(invalid_edges),
        "duplicate_edge_count": len(duplicate_edges),
        "long_edge_count": len(long_edges),
        "output": str(args.output)
    }, indent=2))


if __name__ == "__main__":
    main()
