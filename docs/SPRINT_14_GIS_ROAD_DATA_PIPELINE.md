# Sprint 14 – Durban GIS Road Data Pipeline

**Status:** Source discovery and ingestion requirements documented; geometry extraction and coordinate validation still outstanding.

## Objective

Replace the provisional road corridors and district street layouts with a road network informed by official eThekwini municipal GIS data. The pipeline must preserve road names and source attributes, maintain traceable provenance, and avoid silently guessing coordinate systems or map scale.

## Primary source discovered

**eThekwini Municipality – Roads feature layer**

- Service: `MapServices/Roads/MapServer`
- Layer: `0` (Roads)
- REST layer URL: `https://gis.durban.gov.za/server/rest/services/MapServices/Roads/MapServer/0`
- Query endpoint: `https://gis.durban.gov.za/server/rest/services/MapServices/Roads/MapServer/0/query`
- Geometry: polyline.
- Supported query formats: JSON, GeoJSON and PBF.
- Maximum records per response: 1,000; pagination is supported.
- Useful attributes include `ROAD_ID`, `ROAD_NAME`, `ROAD_TYPE`, `ROAD_LABEL`, `ALT_NAME`, `SUBURB`, `DISTRICT`, `PLAN_UNIT`, `PU_CLUSTER`, `ROAD_STAT` and `LENGTH_M`.
- The service reports metre units, but its spatial reference is reported as WKID 0 / unknown.

A second published roads layer is available at:

`https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3`

The primary layer is preferred for the first extraction because it exposes the road attributes needed for the game.

## Critical coordinate warning

The service extent and units are visible, but the layer reports an unknown spatial reference (WKID 0). Therefore:

- Do not assume an EPSG code.
- Do not assume the source coordinates can be placed directly into Godot.
- Do not choose a world origin or rotation by guesswork.
- Do not call a road layout geographically accurate until the CRS, axis order, datum and scale have been verified against known control points.

The current Sprint 13 corridors and district blocks remain provisional placeholders.

## Data extraction workflow

1. Query the road layer for attribute-only records and record the returned count.
2. Query geometry in paginated batches, respecting the 1,000-record limit.
3. Preserve original source attributes and object identifiers.
4. Store the original response separately from any transformed game-ready data.
5. Identify the actual coordinate reference system from authoritative metadata or municipal GIS confirmation.
6. Check several known Durban control locations and road intersections.
7. Reproject to a documented local coordinate system only after CRS identification.
8. Choose a local game origin near the CBD and convert metres to game units using a documented scale.
9. Simplify long polylines carefully for performance while preserving intersections and road connectivity.
10. Import and render a small CBD test area before processing the wider region.

## Game-ready road data contract

The eventual game-ready dataset should retain, at minimum:

- Stable source road ID.
- Official road name and alternate name.
- Road type and display label.
- Suburb / district / planning unit where provided.
- Road status where provided.
- Source length.
- Source dataset and extraction date.
- Coordinate reference system and transformation details.
- Converted game-space polyline points.
- Road width/classification used by the game, clearly marked as a game design value if not supplied by the source.

## Attribution and use review

The municipal road metadata credits eThekwini Municipality and warns that accuracy is not guaranteed. The project must retain source attribution and the accuracy disclaimer. The separate municipal data-distribution agreement and any applicable current terms must be reviewed before distributing a commercial game build. Do not assume that public visibility alone grants unrestricted reuse of every GIS layer.

## Sprint exit criteria

- [x] Identify an official municipal road feature layer.
- [x] Record its geometry type, fields, query formats and record limit.
- [x] Record the unknown spatial-reference warning.
- [ ] Retrieve the complete road geometry for the initial Greater Durban area.
- [ ] Verify CRS, datum and axis order.
- [ ] Validate the geometry against known Durban control points.
- [ ] Produce a documented local game-coordinate dataset.
- [ ] Replace provisional corridor geometry in the game.

## Current result

This sprint has established the authoritative source and safe ingestion requirements. **No road geometry has yet been exported or imported into the game.** The next action is to resolve the source coordinate system before any geographic placement is attempted.
