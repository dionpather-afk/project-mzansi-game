# Project Mzansi – Sprint 29: Greater Durban Terrain and Elevation Foundation

**Status:** Terrain data conversion pipeline and Godot heightfield tile loader committed. No elevation raster has yet been downloaded, reprojected, converted or loaded in Godot.

## Objective

Create a repeatable foundation for real Durban hills, valleys, slopes and coastal lowlands across all four required regions: Durban CBD/beachfront/Point, Cato Manor/Umkhumbane, KwaMashu/Bridge City and Umlazi.

## Free elevation-data direction

The baseline candidate is **USGS/NASA SRTM 1 Arc-Second Global**, approximately 30 metres per sample. USGS describes the global product as open distribution, with WGS84 horizontal datum, EGM96 vertical datum, elevations in metres and one-degree tiles. EarthExplorer requires free registration for downloads.

Official references:
- USGS SRTM product and access information: https://www.usgs.gov/centers/eros/science/usgs-eros-archive-digital-elevation-shuttle-radar-topography-mission-srtm
- USGS global elevation data FAQ: https://www.usgs.gov/faqs/where-can-i-get-global-elevation-data
- NASA SRTM quick guide: https://www.earthdata.nasa.gov/s3fs-public/2025-05/SRTM_Quick_Guide.pdf

Copernicus DEM is an alternative free-licence dataset, but current Copernicus Data Space documentation says access to its 30 m instance is restricted to authorised user categories/CCM registration, while the 90 m instance is the default. It is therefore not the assumed no-barrier route for this sprint.

## Added files

- `tools/gis/build_greater_durban_terrain_tiles.py` – standard-library converter from ESRI ASCII Grid to small JSON heightfield tiles and manifest.
- `scripts/world/durban/terrain_heightfield_tile.gd` – Godot Node3D script that loads one tile, builds a triangle mesh and optionally creates collision.
- `docs/SPRINT_29_GREATER_DURBAN_TERRAIN_AND_ELEVATION.md` – workflow and acceptance.
- `data/geography/terrain/README.md` – terrain source and processing instructions.

## Preparation workflow

1. Obtain SRTM 1 Arc-Second Global elevation tiles covering the agreed Greater Durban study area from USGS EarthExplorer (free registration).
2. Use QGIS (free) to mosaic source tiles if needed, reproject to **EPSG:32736 (WGS 84 / UTM zone 36S)**, clip to a reviewed Greater Durban study boundary, and export as ESRI ASCII Grid.
3. Record source tile IDs, download date, vertical datum and QGIS processing settings.
4. Confirm the grid's six-line ASCII header and that its cell size is in metres.
5. Choose a reviewed UTM easting/northing origin only after map boundaries and landmark controls are confirmed.
6. Run from the repository root:

```bash
python tools/gis/build_greater_durban_terrain_tiles.py path/to/greater_durban_dem.asc --crs EPSG:32736 --origin-easting VERIFIED_EASTING --origin-northing VERIFIED_NORTHING
```

7. Inspect `data/geography/terrain/terrain_manifest.json`, including generated/skipped tiles, elevation range and slope diagnostics.
8. Attach `terrain_heightfield_tile.gd` to a test Node3D and assign one generated tile JSON path. Do not replace the flat world floor or move existing landmarks until alignment is reviewed.

## Technical behaviour

- Requires explicit CRS and reviewed origin; does not guess either.
- Adjacent tiles overlap by one sample to support seamless edges.
- Defaults to 65 × 65 samples per tile, a modest chunk size for the target 8 GB laptop.
- Horizontal scale is one game unit per metre; vertical scale defaults to 1.0 and is configurable.
- Tiles containing NODATA are skipped by default. A fill elevation can be supplied explicitly, but must be justified; never fill large gaps blindly.
- Manifest records source extent, elevation range, generated/skipped tiles, tile origins and maximum adjacent slope ratio.
- Godot loader builds an ArrayMesh and optional static triangle-mesh collision for one tile. It is not connected to the live world.

## Accuracy limits

- SRTM is approximately 30 m resolution and is not survey-grade. It will not reproduce every embankment, road cut, retaining wall, drainage channel or building pad.
- Radar-derived elevation can include vegetation and structures; it is not guaranteed bare-earth terrain.
- Preserve and record horizontal CRS and vertical datum. Reprojection alone does not convert vertical datum.
- UTM origin, game scale, study boundary, coastline, rivers and landmark pins still require review.
- Do not infer precise road gradients or building elevations from the DEM alone.
- No final terrain has been generated or tested in Godot in this sprint.

## Acceptance

Code foundation is committed. Geographical acceptance remains pending until source data is obtained, processed, audited, visually compared with Durban references and tested in Godot on the target Dell.

## Attribution

Retain source/product metadata and follow the applicable provider acknowledgement terms for the exact downloaded SRTM product before any distribution. No public release is authorised.
