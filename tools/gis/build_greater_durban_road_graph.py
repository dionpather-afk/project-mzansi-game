#!/usr/bin/env python3
"""Convert extracted Greater Durban GeoJSON road lines into a snapped game-space graph.

No third-party packages are required. The origin must be chosen from a reviewed map
control point; this tool deliberately refuses to guess it.
"""
from __future__ import annotations

import argparse
import json
import math
from collections import Counter
from pathlib import Path

EARTH_RADIUS_M = 6371008.8


def project_lon_lat(lon: float, lat: float, origin_lon: float, origin_lat: float, scale: float) -> tuple[float, float]:
    """Local equirectangular projection; x=east, z=south, units scaled from metres."""
    lat0 = math.radians(origin_lat)
    x_m = EARTH_RADIUS_M * math.radians(lon - origin_lon) * math.cos(lat0)
    north_m = EARTH_RADIUS_M * math.radians(lat - origin_lat)
    return x_m * scale, -north_m * scale


class GraphBuilder:
    def __init__(self, snap_m: float, scale: float):
        self.snap_units = snap_m * scale
        self.scale = scale
        self.nodes: list[dict] = []
        self.cells: dict[tuple[int, int], list[int]] = {}
        self.edges: dict[tuple[int, int], dict] = {}
        self.node_cell = max(self.snap_units, 0.001)

    def node_for(self, x: float, z: float) -> int:
        cx, cz = round(x / self.node_cell), round(z / self.node_cell)
        best_id, best_dist = -1, self.snap_units
        for gx in range(cx - 1, cx + 2):
            for gz in range(cz - 1, cz + 2):
                for node_id in self.cells.get((gx, gz), []):
                    p = self.nodes[node_id]
                    d = math.hypot(x - p["x"], z - p["z"])
                    if d <= best_dist:
                        best_id, best_dist = node_id, d
        if best_id >= 0:
            return best_id
        node_id = len(self.nodes)
        self.nodes.append({"id": node_id, "x": x, "z": z})
        self.cells.setdefault((cx, cz), []).append(node_id)
        return node_id

    def add_segment(self, a: int, b: int, road: str, road_id: str) -> None:
        if a == b:
            return
        pa, pb = self.nodes[a], self.nodes[b]
        cost = math.hypot(pb["x"] - pa["x"], pb["z"] - pa["z"])
        if cost < 0.01:
            return
        key = (min(a, b), max(a, b))
        existing = self.edges.get(key)
        if existing:
            existing["source_count"] += 1
            if road and road not in existing["road_names"]:
                existing["road_names"].append(road)
            return
        self.edges[key] = {
            "from": a, "to": b, "cost": round(cost, 3),
            "road_names": [road] if road else [],
            "source_road_ids": [road_id] if road_id else [],
            "source_count": 1,
        }


def line_parts(geometry: dict) -> list[list[list[float]]]:
    kind = geometry.get("type")
    coords = geometry.get("coordinates", [])
    if kind == "LineString":
        return [coords]
    if kind == "MultiLineString":
        return coords
    return []


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="data/geography/source/greater_durban_roads.geojson")
    parser.add_argument("--output", type=Path, default=Path("data/geography/game/greater_durban_road_graph.json"))
    parser.add_argument("--origin-lon", type=float, required=True, help="Reviewed origin longitude (WGS84)")
    parser.add_argument("--origin-lat", type=float, required=True, help="Reviewed origin latitude (WGS84)")
    parser.add_argument("--scale", type=float, default=0.1, help="Game units per metre; default 0.1")
    parser.add_argument("--snap-metres", type=float, default=8.0, help="Endpoint/vertex snap tolerance in metres")
    args = parser.parse_args()

    if not (-180 <= args.origin_lon <= 180 and -90 <= args.origin_lat <= 90):
        parser.error("origin coordinates are outside valid WGS84 ranges")
    if args.scale <= 0 or args.snap_metres <= 0:
        parser.error("--scale and --snap-metres must be positive")
    if not args.input.is_file():
        parser.error(f"input file not found: {args.input}")

    source = json.loads(args.input.read_text(encoding="utf-8"))
    features = source.get("features", [])
    builder = GraphBuilder(args.snap_metres, args.scale)
    accepted = 0
    skipped = Counter()
    road_names = set()

    for feature in features:
        props = feature.get("properties") or {}
        geometry = feature.get("geometry") or {}
        parts = line_parts(geometry)
        if not parts:
            skipped["unsupported_or_empty_geometry"] += 1
            continue
        road_name = str(props.get("ROAD_NAME") or props.get("ROAD_LABEL") or "").strip()
        road_id = str(props.get("ROAD_ID") or props.get("OBJECTID") or "")
        if road_name:
            road_names.add(road_name)
        feature_had_segment = False
        for part in parts:
            previous = None
            for coordinate in part:
                if len(coordinate) < 2:
                    continue
                x, z = project_lon_lat(float(coordinate[0]), float(coordinate[1]),
                                       args.origin_lon, args.origin_lat, args.scale)
                current = builder.node_for(x, z)
                if previous is not None:
                    before = len(builder.edges)
                    builder.add_segment(previous, current, road_name, road_id)
                    feature_had_segment = feature_had_segment or len(builder.edges) > before
                previous = current
        if feature_had_segment:
            accepted += 1
        else:
            skipped["no_usable_segments"] += 1

    adjacency = [[] for _ in builder.nodes]
    parent = list(range(len(builder.nodes)))

    def find(a: int) -> int:
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for edge in builder.edges.values():
        a, b = edge["from"], edge["to"]
        adjacency[a].append(b)
        adjacency[b].append(a)
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[rb] = ra

    degree_counts = Counter(len(neighbours) for neighbours in adjacency)
    components = len({find(i) for i in range(len(parent))}) if parent else 0
    isolated = sum(1 for neighbours in adjacency if not neighbours)
    output = {
        "format": "project-mzansi-road-graph-v1",
        "source": "eThekwini Municipality GIS Roads layer 3",
        "source_file": str(args.input),
        "coordinate_system": "WGS84 input projected to local equirectangular game plane",
        "origin_wgs84": {"longitude": args.origin_lon, "latitude": args.origin_lat},
        "game_units_per_metre": args.scale,
        "snap_tolerance_metres": args.snap_metres,
        "nodes": builder.nodes,
        "edges": list(builder.edges.values()),
        "qa": {
            "source_features": len(features),
            "features_with_usable_segments": accepted,
            "skipped": dict(skipped),
            "node_count": len(builder.nodes),
            "edge_count": len(builder.edges),
            "connected_components": components,
            "isolated_nodes": isolated,
            "degree_histogram": {str(k): v for k, v in sorted(degree_counts.items())},
            "unique_road_names": len(road_names),
            "warnings": [
                "This is a centreline graph, not a finished road mesh or lane model.",
                "Vertex snapping does not automatically create junctions where two lines cross without shared vertices.",
                "Review disconnected components, false joins, bridges, grade separation and regional coverage on a map.",
                "Game origin and scale must be checked against in-game landmarks before replacing the provisional graph."
            ]
        }
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(output, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(json.dumps(output["qa"], indent=2))


if __name__ == "__main__":
    main()
