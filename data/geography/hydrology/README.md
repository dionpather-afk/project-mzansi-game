# Greater Durban hydrology data

Reserved for official source GeoJSON, source metadata, converted game water-line data and QA reports.

Sprint 30 source candidates are eThekwini Environmental Services Publisher Rivers (layer 7), Coastal Erosion Line (layer 6) and Coastal Zone (layer 3). The coastal erosion line is not a surveyed shoreline, and coastal-zone polygons are not ocean-water polygons.

Run `python tools/gis/download_greater_durban_hydrology.py` from the repository root to retrieve the source layers. Inspect and record source date, CRS, geometry types, feature counts and applicable data-use terms before use. Do not treat downloaded data as automatically cleared for commercial redistribution.
