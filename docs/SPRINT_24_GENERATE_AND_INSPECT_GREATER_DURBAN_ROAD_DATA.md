# Project Mzansi – Sprint 24: Generate and Inspect Greater Durban Road Data

**Status:** Automated GeoJSON validation and SVG map-preview tools committed. Full dataset extraction, execution, map inspection and game integration remain pending.

## Objective

Execute and inspect the Sprint 22/23 GIS pipeline safely, without changing the source dataset or replacing the provisional in-game road graph prematurely.

## Live source check

A fresh query to the official eThekwini Roads layer returned HTTP 200 and a GeoJSON FeatureCollection. The sample included both LineString and MultiLineString geometries, WGS84 longitude/latitude coordinates and the expected road attributes. This confirms the service still returns the geometry formats the pipeline must handle; it does not mean the complete 3,424-feature dataset has been downloaded.

## What was added

- `tools/gis/validate_greater_durban_roads.py`
  - Checks feature totals, geometry types, duplicate OBJECTIDs, coordinate ranges and empty/unsupported geometry.
  - Counts features by suburb and district.
  - Compares measured geometry length with the source LENGTH_M field as a diagnostic.
  - Writes a machine-readable QA report.
  - Produces a lightweight SVG overview map for visual inspection.
  - Uses Python standard library only and never edits the source GeoJSON.

## Execution sequence

From the repository root, in an internet-connected Python environment:

1. Download the selected road geometry:

   ```bash
   python tools/gis/download_greater_durban_roads.py
   ```

2. Run automated validation:

   ```bash
   python tools/gis/validate_greater_durban_roads.py data/geography/source/greater_durban_roads.geojson
   ```

3. Inspect:
   - `data/geography/qa/greater_durban_roads_qa.json`
   - `data/geography/qa/greater_durban_roads_preview.svg`

4. If the extraction count differs from 3,424, investigate current source changes and overlapping area filters rather than forcing the expected count.

5. After map review, choose a verified WGS84 origin and run the Sprint 23 converter. Do not guess the origin or scale.

## Review checks

- CBD/Point, Cato Manor, KwaMashu/Bridge City and Umlazi all appear in the preview.
- Connecting arterial corridors are present and not clipped at suburb boundaries.
- No unexpected duplicate OBJECTIDs or invalid coordinates.
- MultiLineString parts are retained.
- Geometry-to-LENGTH_M differences are understood; source length may not match a simple 2D sum exactly.
- Disconnected sections and suspicious crossings are checked on a map, especially bridges, flyovers and rail/road crossings.
- Compare visible alignment with known roads and landmarks before calibrating game-space positions.

## Limits

- The SVG is a diagnostic overview, not a navigable map or a substitute for GIS software.
- Automated validation cannot determine whether two crossing lines are at the same elevation or should connect.
- The Sprint 23 graph converter's vertex snapping does not yet detect all geometric intersections.
- No full extraction or graph conversion is claimed in this sprint until the scripts are actually run on the complete dataset.
- The Sprint 21 provisional graph remains the runtime fallback.
- Godot integration and target-Dell testing are still pending.

## Acceptance

Sprint 24's tools are committed. Geographic acceptance requires the complete dataset, generated QA report, visual map review, explicit origin/scale calibration, and later successful Godot loading. Do not mark the road network geographically verified before those checks pass.
