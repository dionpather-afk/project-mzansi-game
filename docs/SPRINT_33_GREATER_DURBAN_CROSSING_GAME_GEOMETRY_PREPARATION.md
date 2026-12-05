# Sprint 33 – Greater Durban Crossing Game-Geometry Preparation

**Status:** Data-preparation tool and schema committed. No verified crossing dataset has been processed; no bridge geometry has been generated or attached to the playable world.

## Objective

Prepare verified real-world crossing records for later conversion into game-space anchors. This is the bridge between the Sprint 32 evidence register and a future, separately reviewed Godot implementation.

## Delivered

- `tools/gis/prepare_greater_durban_crossing_placements.py`
  - Python standard library only.
  - Reads the Sprint 32 verified-crossings GeoJSON.
  - Requires an explicitly reviewed WGS84 origin and an explicit game-units-per-metre scale.
  - Converts verified point locations into local game X/Z anchor coordinates using the same local equirectangular convention used by Sprint 31 screening.
  - Carries through road/river identity, evidence metadata, crossing classification and road connection IDs.
  - Carries measured bridge span, deck width, deck elevation and water clearance only when present in the reviewed record. Missing values remain null.
  - Rejects missing/duplicate IDs, invalid coordinates, unsupported types and records not explicitly marked verified.
  - Writes `data/geography/game/greater_durban_crossing_placements.json`.
- The manifest distinguishes a verified location from a geometry-ready bridge. A bridge may have a confirmed location but still lack dimensions, elevation or road-connection data.

## Run instructions

First complete the Sprint 22 road extraction, Sprint 30 river extraction, Sprint 31 candidate screening and Sprint 32 human review. Then use the same reviewed origin and scale selected for the final roads and terrain:

```bash
python tools/gis/prepare_greater_durban_crossing_placements.py --origin-lon <reviewed-longitude> --origin-lat <reviewed-latitude> --game-units-per-metre <reviewed-scale>
```

Defaults:
- Input: `data/geography/bridges/greater_durban_verified_crossings.geojson`
- Output: `data/geography/game/greater_durban_crossing_placements.json`

Paths can be overridden with `--verified` and `--output`.

## Accuracy and safety rules

- A verified point is not a surveyed bridge footprint or centreline.
- The local equirectangular conversion is a preparation convention, not survey-grade projection. Final placement must be calibrated against the authoritative road and terrain coordinate pipeline.
- Do not create bridge decks, banks, collision, water clearance or road snapping from missing measurements.
- Culverts, fords, tunnels, causeways and other crossings are kept classified; they are not converted into bridge meshes.
- This sprint creates a data manifest only. It does not edit the live world, Godot scenes, road graph or water renderer.
- No real-world crossings are claimed as verified until Sprint 32 has been run with actual evidence.

## Validation still outstanding

- Download and audit full road and river source datasets.
- Generate and review candidate intersections.
- Complete human evidence review.
- Select and approve the shared geographic origin and game scale.
- Compare placement anchors with calibrated roads and terrain.
- Build and test actual crossing structures in Godot on the target Dell during the later integration phase.

