# Sprint 31 – Greater Durban River Crossings and Bridge Foundation

**Status:** GIS-first screening workflow and empty verification registry committed. Actual road/river inputs have not yet been downloaded together; no bridge locations are approved.

## Objective

Create a safe, repeatable way to identify where the municipal road and river line datasets geometrically cross, then turn those locations into a review queue. This prepares the four-region Greater Durban world for real bridges and crossings without inventing structures.

## Delivered

- `tools/gis/detect_greater_durban_bridge_candidates.py`
  - Python standard library only.
  - Reads the Sprint 22 merged road GeoJSON and Sprint 30 river GeoJSON.
  - Accepts WGS84 longitude/latitude inputs and a reviewed local origin.
  - Uses a city-scale local equirectangular projection, a spatial grid to narrow comparisons, and segment-to-segment intersection checks.
  - Handles LineString and MultiLineString features.
  - Deduplicates repeated intersections for the same road/river pair within 15 metres.
  - Writes candidate CSV and a JSON screening QA report.
  - Creates a separate blank bridge registry template for verified structures.
- Candidate records retain road and river source IDs/names, road type, suburb/district, WGS84 candidate coordinate, screening method and an explicit unverified status.
- Registry schema reserves fields for bridge type/name, span, deck elevation, water clearance, width, road connection IDs, verification source and notes.
- No Godot bridge meshes, collisions, roads or water systems are changed.

## Run instructions

After the Sprint 22 road download and Sprint 30 hydrology download have been run:

```bash
python tools/gis/detect_greater_durban_bridge_candidates.py --origin-lon <reviewed-longitude> --origin-lat <reviewed-latitude>
```

The defaults read:
- `data/geography/source/greater_durban_roads.geojson`
- `data/geography/hydrology/source/greater_durban_rivers.geojson`

Outputs are written under `data/geography/bridges/`.

The origin is required and must be selected from reviewed control points; do not guess it. The default paths can be overridden with `--roads`, `--rivers` and `--output-dir`.

## Important limitations

- A 2D road/river line intersection is only a candidate. It may be a bridge, culvert, ford, tunnel, a false crossing caused by inaccurate lines, or a grade-separated crossing.
- The screening tool does not inspect elevation, bridge decks, water depth, clearance, structure condition, or traffic restrictions.
- It does not classify or approve a bridge automatically.
- The local projection is suitable for city-scale candidate screening only. It is not the final shared terrain/road/game coordinate transform.
- No candidate has been generated from the actual full datasets yet because the source downloads and reviewed origin remain pending.
- The blank registry is not evidence that a bridge has been verified.
- All code remains untested in Godot; this sprint does not add a runtime bridge renderer.

## Acceptance criteria

- [x] Add reproducible road/river line intersection screening.
- [x] Preserve municipal source IDs and names in every candidate.
- [x] Separate unverified candidates from the verified bridge registry.
- [x] Record the limitations and prohibit automatic bridge classification.
- [ ] Download and audit the full road and river datasets.
- [ ] Run the screening with a reviewed origin.
- [ ] Manually verify candidate crossings against reliable imagery, elevation and other authoritative references.
- [ ] Approve only verified structures for later game-world construction.

## Next

Sprint 32 should establish a verified crossing review workflow and bridge/crossing classification, using the candidate output only after the source datasets have been extracted and checked.
