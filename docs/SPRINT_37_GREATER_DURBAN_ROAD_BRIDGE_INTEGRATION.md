# Sprint 37 – Greater Durban Road and Bridge Integration Framework

**Status:** Coordinate convention unified and read-only road/bridge integration QA tool committed. No real datasets have been processed and no live-world geometry has been changed.

## Objective

Prepare a controlled hand-off between the generated road graph and the verified crossing placement manifest. The goal is to identify possible road-node connections without silently joining roads to bridges or inventing geometry.

## Delivered

- Updated `tools/gis/prepare_greater_durban_crossing_placements.py`
  - Uses the same spherical-radius local equirectangular projection as the Sprint 23 road graph converter.
  - Records the exact coordinate convention in the placement manifest.
  - This removes a small but avoidable coordinate drift between the two independent projection formulas.
- Added `tools/gis/validate_greater_durban_road_bridge_integration.py`
  - Reads the Sprint 23 road graph and Sprint 33 verified crossing placement manifest.
  - Requires matching WGS84 origin, game-units-per-metre scale and coordinate method.
  - Validates graph node identifiers and coordinates and crossing IDs/anchors.
  - Finds the five nearest road graph nodes for each verified crossing.
  - Marks nodes inside a configurable candidate radius (default 30 metres) for human review.
  - Checks whether explicitly declared start/end connection IDs exist as road graph node IDs.
  - Flags bridge placements missing span, deck width or deck elevation.
  - Writes `data/geography/qa/greater_durban_road_bridge_integration_qa.json`.
  - Never creates road graph edges, moves nodes, snaps roads, generates meshes or modifies the live world.

## How this is intended to be used

1. Complete and QA the full road extraction and graph conversion.
2. Complete crossing candidate review and export verified crossing points.
3. Regenerate crossing placements using the exact same reviewed origin and scale as the road graph.
4. Run the integration QA tool.
5. Review every nearby node against the map and source evidence.
6. Only after review should a later sprint define explicit connection records and generate integrated geometry.

## Important limits

- No full road graph or verified crossing manifest currently exists in the repository; the tool has not been run on real data.
- A nearby graph node is not proof of a real road connection. The road graph may have disconnected components, missed junctions, grade-separated crossings or geometry errors.
- The default 30-metre radius is a candidate-search setting, not a road-snapping tolerance or engineering specification.
- Explicit connection IDs are expected to reference graph node IDs when supplied; blank or unmatched IDs are reported and are not guessed.
- Point proximity does not establish bridge bearing, approach elevations, deck dimensions, terrain fit, water clearance or structural form.
- No bridge, road, terrain or water meshes are generated.

## Validation still outstanding

- Run Python tools against the actual downloaded road and verified crossing data.
- Inspect the QA output and map each candidate before approving connections.
- Calibrate the common origin and scale against reviewed landmarks and terrain.
- Test the resulting generated data in Godot only after source-data review.
- Keep the live world unchanged until Product Owner approval.
