# Project Mzansi – Sprint 27: Greater Durban Extraction Audit and Road-Data Readiness

**Status:** Extraction-integrity audit tool and operating procedure committed. The full municipal download has not yet been run, so no real coverage or connectivity result is claimed.

## Objective

Before converting roads into a game navigation graph, verify that the four downloaded area files and the merged dataset agree. This catches missing records, duplicate coverage between filters and merge problems early.

## Added

`tools/gis/audit_greater_durban_extraction.py`

The audit reads the four individual files produced by Sprint 22 and the merged file:

- `durban_cbd_point.geojson`
- `cato_manor.geojson`
- `kwamashu_bridge_city.geojson`
- `umlazi.geojson`
- `greater_durban_roads.geojson`

It reports:

- Raw feature totals for each selected area and combined total.
- Unique OBJECTID counts and duplicate IDs within each file.
- OBJECTIDs appearing in more than one area filter.
- Features without OBJECTIDs (important because the current merge is keyed by OBJECTID).
- Whether the merged file contains every identified source OBJECTID.
- Road-name coverage and most frequently represented names.
- Suburb and district counts.
- Geometry type counts, invalid/empty line geometry and WGS84 bounds.
- A JSON report at `data/geography/qa/greater_durban_extraction_audit.json`.

The tool uses Python's standard library, reads source files only and never edits or repairs the downloaded data.

## Run sequence

Run from the repository root after the Sprint 22 download finishes:

```bash
python tools/gis/download_greater_durban_roads.py
python tools/gis/audit_greater_durban_extraction.py
python tools/gis/validate_greater_durban_roads.py data/geography/source/greater_durban_roads.geojson
```

Review both JSON reports before graph conversion. Resolve missing OBJECTIDs, merged-file discrepancies, unexpected overlap and invalid geometries first.

Then, only after map review and calibration:

```bash
python tools/gis/build_greater_durban_road_graph.py data/geography/source/greater_durban_roads.geojson --origin-lon VERIFIED_LONGITUDE --origin-lat VERIFIED_LATITUDE --scale VERIFIED_SCALE
python tools/gis/validate_greater_durban_road_graph.py data/geography/game/greater_durban_road_graph.json
```

Do not substitute guessed coordinates or scale values for the verified control point.

## Four-region readiness checklist

- CBD and beachfront / Point have visible road coverage.
- Cato Manor / Umkhumbane has its local streets and western connections.
- KwaMashu / Bridge City has local roads and northern connections.
- Umlazi has local roads and southern connections.
- Inter-region arterial links are present in the extracted geometry.
- No region is represented only by an isolated disconnected fragment unless that is expected and explained.
- The merged file preserves the union of all valid source OBJECTIDs.
- The road preview is compared with known map references and landmarks.

## Known limitations

- The four area filters are selections, not a guarantee of complete Greater Durban coverage.
- A record appearing in two filters is not necessarily a data error; it may lie on a shared boundary.
- OBJECTID is used as the merge key. The audit highlights missing IDs because the existing downloader cannot reliably deduplicate records without them.
- Road names and suburb labels may be blank or inconsistent in the source.
- The audit does not infer missing roads from a basemap, detect grade separation, create intersections or certify legal reuse.
- Municipal source geometry and the current game blockout still need geographic calibration.

## Acceptance

Sprint 27 provides a repeatable integrity gate between extraction and graph conversion. It does not mark the Greater Durban network complete. Actual acceptance requires running the tools on the full download, reviewing the maps and reports, then validating the generated graph in Godot.
