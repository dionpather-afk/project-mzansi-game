# Project Mzansi – Sprint 22: Greater Durban GIS Road Import and Validation

**Status:** Official eThekwini road layer inspected; four extraction areas counted; repeatable GeoJSON download tool committed. Full geometry download, map QA and game-space conversion remain pending.

## Objective

Replace the hand-authored provisional road graph with source road geometry for the four core Greater Durban regions: Durban CBD/Point, Cato Manor, KwaMashu/Bridge City and Umlazi.

## Verified source

- Publisher: eThekwini Municipality GIS
- Service: `WebViewers/EXT_Cadastral_Services_Publisher/MapServer`
- Layer: `3 – Roads`
- Layer URL: https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3
- Geometry type: polyline
- Service-wide feature count: 31,273
- Maximum records per query page: 1,000
- Query formats include JSON and GeoJSON.
- Available attributes include OBJECTID, ROAD_ID, ROAD_NAME, ROAD_TYPE, ROAD_LABEL, ALT_NAME, SUBURB, DISTRICT, PLAN_UNIT, PU_CLUSTER, ROAD_STAT and LENGTH_M.
- The service metadata identifies a local projected coordinate reference system labelled WG31. The extraction tool explicitly requests output spatial reference 4326 (WGS 84 longitude/latitude) so downstream tooling has a clear geographic coordinate format.

## Selected Greater Durban extraction filters

The four filters currently return the following source feature counts:

| Area | Filter basis | Road features |
|---|---|---:|
| Durban CBD / Point | CBD, North Beach, South Beach, Point, Durban Beach Front, Warwick | 227 |
| Cato Manor | Cato Manor, Bonela, Wiggins, Chesterville, Mayville | 279 |
| KwaMashu / Bridge City | District = KWAMASHU | 782 |
| Umlazi | District = UMLAZI | 2,136 |
| **Total** | Four selected filters | **3,424** |

Counts are from the live layer at research time. They are not a claim that every street in the Greater Durban game boundary has been included. Adjacent suburbs and connecting arterial corridors must be checked during map QA.

## Sample geometry inspected

A GeoJSON query returned actual road polylines with longitude/latitude coordinates and road attributes. The sample included:
- JONSSON LANE, CBD, road status MAINTAINED, reported length 303 m.
- CROSS STR, CBD, reported length 616 m.

The source geometry is therefore available through the service query endpoint; the complete selected-area dataset has not yet been downloaded into this repository.

## Extraction tool added

`tools/gis/download_greater_durban_roads.py`

The script:
- Uses Python standard library only.
- Queries the four explicit area filters.
- Downloads geometry in pages of up to 1,000 records.
- Requests WGS 84 / EPSG:4326 output coordinates.
- Preserves useful road attributes.
- Writes separate GeoJSON files per area.
- Merges unique features into `greater_durban_roads.geojson`.
- Writes a metadata JSON file with extraction time, filters and feature counts.

Expected output folder: `data/geography/source/`

## Next validation steps

1. Run the extraction script in an internet-connected Python environment.
2. Confirm the actual returned feature counts match the current service counts.
3. Inspect the GeoJSON on a map and compare key road alignments with official map references.
4. Check duplicate segments, disconnected segments, multipart geometry and road-name variants.
5. Check missing links between the four core regions and add adjacent arterial corridors where justified.
6. Convert geographic coordinates into a local game coordinate system using a documented origin and scale.
7. Build a routable road graph from the imported line geometry, including junction snapping and road direction where available.
8. Keep source data and generated game data separate so future source refreshes are reproducible.

## Important limits

- No full road geometry dataset has yet been committed.
- No accurate game-space road mesh or navigation graph has been generated from the municipal geometry yet.
- The earlier Sprint 21 19-waypoint graph remains provisional and must not be described as an accurate Durban road map.
- Road geometry alone does not establish lane counts, traffic rules, speed limits, bridges, elevation, road quality or current passability.
- The selected suburb filters are an initial extraction scope and require human map review.

## Acceptance

Sprint 22 is not geographically complete until the full selected GeoJSON has been extracted, inspected on a map, corrected for connectivity and transformed into the game's coordinate system. The extraction pipeline itself is committed and ready for execution.
