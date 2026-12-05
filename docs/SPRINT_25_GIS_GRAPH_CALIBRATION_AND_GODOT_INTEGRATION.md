# Project Mzansi – Sprint 25: GIS Graph Calibration and Godot Integration

**Status:** Runtime loader and fallback protection committed. The real GIS graph has not yet been generated or calibrated, so the loader currently uses the provisional graph unless a reviewed JSON file is supplied.

## Objective

Prepare Godot to load the Sprint 23 generated road graph without removing the existing Sprint 21 provisional network. This is a safe integration seam, not a claim that the Greater Durban road network is already geographically accurate.

## Implemented

- Updated `scripts/world/durban/durban_road_network.gd`.
- The autoload now starts with the known provisional fallback graph.
- If `res://data/geography/game/greater_durban_road_graph.json` exists, it checks the graph format and basic node/edge structure before switching to it.
- Malformed, empty, unsupported or unreadable generated graphs leave the fallback active.
- Generated graph node IDs are retained as integer keys; edge costs are read from the converter output.
- Added a graph status message reporting whether the fallback or generated graph is active.
- The existing `get_route(start_position, destination_position)` API remains unchanged for the police vehicle.

## Calibration requirements before generating the runtime file

1. Run the Sprint 22 downloader and Sprint 24 validator against the full live source.
2. Inspect the SVG preview and confirm all four regions and their connecting corridors.
3. Choose a WGS84 origin at a known, unambiguous control point in the CBD. Record the exact point and source used.
4. Compare several known landmarks/road junctions across CBD, Cato Manor, KwaMashu and Umlazi against the municipal geometry.
5. Decide the game-units-per-metre scale based on the existing world blockout and intended travel distances.
6. Do not use the sample origin or scale as truth. The converter requires explicit origin values precisely to prevent accidental guessing.

## Runtime file generation

After the dataset is extracted and visually reviewed, run the Sprint 23 converter with the verified origin:

```bash
python tools/gis/build_greater_durban_road_graph.py data/geography/source/greater_durban_roads.geojson --origin-lon VERIFIED_LONGITUDE --origin-lat VERIFIED_LATITUDE --scale VERIFIED_SCALE
```

Keep the generated file at:

```
data/geography/game/greater_durban_road_graph.json
```

Godot will detect it on startup. If it is absent or invalid, the provisional graph remains active.

## Not yet done

- Full municipal extraction and visual review.
- Verified origin/scale and comparison against landmarks.
- Generated graph file creation.
- Junction-intersection construction and grade-separation review.
- Runtime graph loading in the actual Godot engine.
- Police vehicle route testing on the generated graph.
- Dell performance and gameplay validation.

## Acceptance

Sprint 25 establishes a safe runtime integration path and preserves fallback behaviour. It does **not** geographically certify the network. The generated graph must not be treated as production-ready until the source dataset, calibration, connectivity and in-engine routes are checked.
