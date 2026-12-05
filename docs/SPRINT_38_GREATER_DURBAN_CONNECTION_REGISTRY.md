# Sprint 38 – Greater Durban Explicit Road and Bridge Connection Registry

**Status:** Registry schema, empty starter manifest and read-only validator committed. No real crossings have been registered or connected.

## Objective

Create one controlled record for each road-to-bridge-to-road connection that has been independently checked and approved. This is the authoritative hand-off record for later scene integration; proximity alone never creates a connection.

## Delivered

- `data/geography/bridges/greater_durban_road_bridge_connections.json`
  - Empty starter registry with no invented Durban records or coordinates.
  - Requires the same reviewed origin, scale and coordinate method as the road graph and crossing placement manifest.
- `tools/gis/validate_greater_durban_road_bridge_connection_registry.py`
  - Checks registry format and common calibration.
  - Confirms each crossing is in the verified crossing placement manifest.
  - Confirms start/end road node IDs exist in the generated graph and are different.
  - Requires explicit approval, reviewer, evidence URL and approval date.
  - Requires the bridge and approach component paths.
  - Requires explicit bridge, approach and road dimensions, elevations, bearing and a grade limit.
  - Requires a passing terrain-alignment review with report reference, reviewer and date.
  - Writes a QA report; it does not create or modify connections in the road graph.
- Updated README, roadmap, known issues and Greater Durban geographical master plan.

## Required record fields

Each future connection must include a unique connection ID, verified crossing ID, start and end road graph node IDs, bridge/approach component paths, bearing, measured dimensions/elevations, terrain QA evidence and explicit approval evidence.

## Validation and safety

- No connection records are pre-populated. The template is intentionally empty.
- The validator can only pass a non-empty registry when every record meets the requirements.
- The registry does not itself prove structural engineering safety, road ownership, legal approval or real-world survey accuracy.
- It does not auto-connect graph nodes, create road edges, move geometry, generate meshes or alter the live world.
- Full GIS extraction, reviewed control points, verified crossing evidence and terrain QA are prerequisites.

## Next step

After the real Greater Durban datasets have been generated and reviewed, populate one connection record at a time from verified source evidence. Run the validator and inspect the report before any scene integration is attempted.
