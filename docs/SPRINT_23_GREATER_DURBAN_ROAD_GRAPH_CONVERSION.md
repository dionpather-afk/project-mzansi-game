# Project Mzansi – Sprint 23: Greater Durban Road Graph Conversion

**Status:** Conversion and QA pipeline committed. Actual graph generation, map review, and Godot integration remain pending until Sprint 22's GeoJSON extraction is run and a reviewed geographic origin is supplied.

## Objective

Turn the extracted municipal road centre-lines into a reproducible, local game-space network that can later replace the Sprint 21 placeholder graph. Keep the source GeoJSON untouched and generate a separate derived graph.

## What was added

- `tools/gis/build_greater_durban_road_graph.py`
  - Python standard library only; no paid tools or third-party packages.
  - Reads the merged Sprint 22 GeoJSON.
  - Requires an explicit WGS84 origin (longitude and latitude); it will not guess a location.
  - Projects longitude/latitude into a local east/south game plane using a documented equirectangular approximation.
  - Converts line and multiline features into graph edges.
  - Snaps nearby vertices using a configurable tolerance (default 8 metres).
  - Removes zero-length/self-loop segments and merges duplicate undirected edges.
  - Preserves road names and source road IDs on edges.
  - Writes graph JSON and QA counts including connected components and node-degree distribution.

## Run instructions

First run the Sprint 22 downloader from the repository root:

```bash
python tools/gis/download_greater_durban_roads.py
```

Then choose and verify a real-world origin from an authoritative map control point. Do not copy the example below without checking it. Run:

```bash
python tools/gis/build_greater_durban_road_graph.py data/geography/source/greater_durban_roads.geojson --origin-lon LONGITUDE --origin-lat LATITUDE
```

The output is written to:

```
data/geography/game/greater_durban_road_graph.json
```

The default scale is 0.1 game units per metre (10 metres = 1 game unit). This is a starting conversion setting, not a final world-scale decision. Adjust with `--scale` after checking known landmarks and travel distances.

## QA rules before engine integration

1. Confirm extraction feature counts against the Sprint 22 live query counts and record any changes.
2. Inspect the generated graph visually in a GIS viewer or a generated diagnostic map.
3. Check all four regions and the connecting corridors; do not accept four disconnected islands.
4. Investigate disconnected components, isolated nodes, duplicate edges and suspicious high-degree junctions.
5. Check known roads and landmarks against map control points.
6. Review grade-separated crossings manually; bridges and flyovers must not be joined merely because their 2D lines cross.
7. Confirm the local origin and scale against the existing world blockout.
8. Only after QA, adapt the runtime road-network autoload and police/vehicle route consumers to the generated graph.

## Known limitations

- This is a centreline graph, not a drivable road mesh, lane graph, traffic simulation or navigation mesh.
- Snapping joins nearby vertices; it does not yet calculate geometric intersections between lines whose vertices do not meet.
- It does not infer one-way direction, lane count, speed limits, road hierarchy, bridge height, road closures or turn restrictions.
- A simple equirectangular projection is appropriate for a local prototype area but is not a substitute for a verified projected municipal CRS.
- The converter has not been run against the full extracted dataset, because that dataset is not yet present in the repository.
- No Godot integration or engine test is claimed in this sprint.

## Acceptance

Sprint 23's conversion tool is committed. Sprint 23 is not geographically accepted until the real dataset is generated, reviewed on a map, calibrated to the four-region blockout, and successfully loaded in Godot. The Sprint 21 provisional graph remains active until then.
