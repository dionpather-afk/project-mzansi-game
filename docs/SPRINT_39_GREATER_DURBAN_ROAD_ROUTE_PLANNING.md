# Sprint 39 – Greater Durban Road Network Route Planning

**Status:** Runtime route-planning improvements committed. The code has not been run in Godot and no calibrated Greater Durban GIS graph is available yet.

## Objective

Allow game systems to request a route through the road graph, receive a useful success/failure result, and avoid expensive full-network scans for every route request.

## Delivered

Updated `scripts/world/durban/durban_road_network.gd`:

- Replaced the previous repeated full-node scan with Dijkstra shortest-path search using a binary min-heap. This reduces route-search work to approximately **O((V + E) log V)** for the explored graph.
- Added `get_route_between_node_ids(start_id, destination_id)` for exact graph-node routing.
- Added `get_route_details(start_position, destination_position, maximum_snap_distance)` for position-based routing with a configurable maximum distance from the road network.
- Added route result details: success flag, reason when unavailable, ordered node IDs, world-space path, total graph cost and endpoint snap distances.
- Kept the existing `get_route(start_position, destination_position)` interface for current callers.
- Added clear failures for unknown nodes, positions too far from the network, disconnected destinations and route reconstruction errors.
- Retained the provisional fallback graph and generated-GIS-graph loading approach.

## Important limitations

- The current fallback graph is illustrative and does not represent verified Durban roads.
- The generated municipal road graph has not yet been built from the full GIS extraction, calibrated or map-reviewed.
- A shortest path through the graph is only as accurate as the source graph and its topology.
- The current graph treats edges as bidirectional and uses stored edge cost. One-way streets, turn restrictions, road classes, traffic, closures, speed limits and vehicle restrictions are not yet modelled.
- Position snapping finds the nearest graph node, not the nearest point along a road segment. The new bounded route API lets callers reject distant snaps.
- Route cost is the graph's stored cost units; it is not a travel-time estimate.
- Godot parser/runtime, vehicle following and performance have not been tested.

## Validation still required

1. Open the project in Godot and check for script/parser errors.
2. Exercise routes between the provisional CBD, Cato Manor, KwaMashu and Umlazi nodes.
3. Test disconnected-node and excessive-snap-distance failures.
4. Generate and validate the actual GIS road graph before treating routes as geographically meaningful.
5. Add one-way restrictions, turn rules and traffic costs in later navigation work.
