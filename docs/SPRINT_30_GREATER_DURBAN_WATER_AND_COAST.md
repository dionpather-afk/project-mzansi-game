# Project Mzansi – Sprint 30: Greater Durban Rivers, Coast and Water Foundation

**Status:** Official hydrology source layers identified; source downloader, local-coordinate converter and Godot river-ribbon loader committed. No full river dataset has yet been downloaded or aligned in the game.

## Objective

Establish a source-driven natural-water foundation for the four-region Greater Durban world: CBD/beachfront/Point, Cato Manor/Umkhumbane, KwaMashu/Bridge City and Umlazi.

## Official geographical references

The eThekwini Environmental Services Publisher exposes:
- Rivers – MapServer layer 7, polyline features.
- Coastal Zone – layer 3.
- Coastal Erosion Line – layer 6, polyline features.
- Contours 2m – layer 2.

The municipal Infrastructure Services Publisher also exposes a Rivers layer 25. The Sprint 30 downloader uses Environmental Services Publisher layers 7, 6 and 3 as its initial consistent source set.

Sources:
- Environmental Services MapServer: https://gis.durban.gov.za/server/rest/services/WebViewers/Environmental_Services_Publisher/MapServer
- Layer inventory and field definitions: https://gis.durban.gov.za/server/rest/services/WebViewers/Environmental_Services_Publisher/MapServer/layers
- Rivers layer metadata: https://gis.durban.gov.za/server/rest/services/WebViewers/Infrastructural_Services_Publisher/MapServer/25
- eThekwini GIS data distribution agreement: https://gis.durban.gov.za/GIS_Website/DataDistributionAgreement/DataDistributionAgreement.pdf

## Added files

- `tools/gis/download_greater_durban_hydrology.py` – downloads rivers, coastal erosion lines and coastal zone polygons as WGS84 GeoJSON.
- `tools/gis/build_greater_durban_water_lines.py` – converts river linework into the game's local X/Z coordinate system. Requires the same reviewed origin and scale as roads and terrain.
- `scripts/world/durban/water_line_renderer.gd` – renders converted river centre-lines as lightweight ribbon meshes, with optional collision.
- `docs/SPRINT_30_GREATER_DURBAN_WATER_AND_COAST.md` – source, workflow and limitations.
- `data/geography/hydrology/README.md` – source-data handling guidance.

## Processing workflow

1. Run the downloader from the repository root:

```bash
python tools/gis/download_greater_durban_hydrology.py
```

2. Inspect `data/geography/hydrology/source/hydrology_source_metadata.json` and the three GeoJSON outputs. Confirm geometry types, counts, fields and WGS84 output.
3. Review the rivers and coastal references in QGIS. Check the full Greater Durban extent, especially rivers crossing the four core regions and connections to the coast.
4. Use the same reviewed WGS84 origin and game-units-per-metre scale selected for the road graph and terrain.
5. Convert rivers:

```bash
python tools/gis/build_greater_durban_water_lines.py data/geography/hydrology/source/greater_durban_rivers.geojson --origin-lon VERIFIED_LONGITUDE --origin-lat VERIFIED_LATITUDE --scale 0.1
```

6. Attach `water_line_renderer.gd` to a test Node3D and assign the generated JSON. Compare river positions with the roads, terrain and verified landmarks.
7. Add water surfaces, bridges, banks and crossings only after their geometry and vertical relationships have been reviewed.

## What the code does

- Downloads paginated ArcGIS REST results using Python's standard library.
- Requests output coordinates in WGS84 (EPSG:4326).
- Preserves source attributes and writes source metadata.
- Converts river polylines to local game coordinates using an explicitly supplied origin and scale.
- Builds low-poly ribbon meshes in Godot. The width is a uniform visual prototype setting, not a measured river width.
- Supports optional static collision, disabled by default.

## Accuracy and safety limits

- A river centreline is not a surveyed river bank, channel width, depth or navigable water boundary.
- A coastal erosion line is not the shoreline. A coastal-zone polygon is not an ocean-water polygon. These are reference layers only until interpreted in GIS.
- Do not use the river ribbons as flood boundaries or real-world navigation/safety information.
- The downloader does not alter source data, infer missing geometry or resolve licensing.
- The same verified origin and scale must be used for roads, terrain, water and landmark controls; otherwise layers will not align.
- The live world is not modified in this sprint. No ocean plane, river bank, bridge, water physics, swimming or boat gameplay is yet connected.
- The municipal GIS data agreement and any reuse conditions still require review before distribution.

## Acceptance

The source and runtime pipelines are committed. Geographic acceptance remains pending until the data is downloaded, checked, aligned with the road and terrain layers, visually reviewed across all four regions and tested in Godot on the target Dell.
