# Greater Durban terrain data

Reserved for source metadata, generated terrain tiles and QA reports.

Do not commit large source elevation rasters or generated tile collections without checking repository size and Git LFS implications. Keep a source manifest recording provider, product, tile IDs, download date, horizontal CRS, vertical datum, processing steps and required acknowledgement.

## Planned source

USGS/NASA SRTM 1 Arc-Second Global (approximately 30 m) is the initial free baseline candidate. It uses WGS84 horizontal datum and EGM96 vertical datum with elevations in metres. See the Sprint 29 report and official USGS references.

## Processing

Reproject the source in QGIS to EPSG:32736 (WGS 84 / UTM zone 36S), clip to the reviewed Greater Durban boundary, and export ESRI ASCII Grid. The repository converter creates small JSON heightfield tiles.

No elevation data is included here yet. Verify CRS, vertical datum, origin and coverage before accepting generated terrain.
