# Project Mzansi – Sprint 26: Greater Durban Road Connectivity QA

**Status:** A standard-library graph QA tool and review procedure are committed. It has not yet been run on the real municipal road extraction or a calibrated graph.

## Objective

Find topology problems before a generated road graph is allowed to drive police or vehicle navigation across Greater Durban.

## Added

`tools/gis/validate_greater_durban_road_graph.py`

The tool reads a Sprint 23 graph JSON and reports:

- Node and edge totals.
- Malformed nodes, duplicate node IDs and invalid edge references/costs.
- Duplicate undirected edges.
- Connected component count, component sizes, edge counts and coordinate bounds.
- Isolated nodes and degree-one endpoints (possible dead ends).
- Degree distribution.
- Minimum, median, 95th-percentile and maximum edge lengths.
- Edges above a configurable length threshold.
- A machine-readable JSON report at `data/geography/qa/greater_durban_graph_qa.json`.

It uses Python's standard library only. It never edits the source graph and never automatically joins or deletes anything.

## Run sequence

After Sprint 22 extraction and Sprint 24 GeoJSON QA have passed initial review:

1. Convert the reviewed GeoJSON with the Sprint 23 converter, using a verified origin and scale.
2. Run graph topology QA:

   ```bash
   python tools/gis/validate_greater_durban_road_graph.py data/geography/game/greater_durban_road_graph.json
   ```

3. Inspect `data/geography/qa/greater_durban_graph_qa.json`.
4. Compare disconnected components, isolated nodes, dead ends and long edges against the SVG road preview and authoritative reference maps.
5. Correct the source selection, conversion parameters or graph-building logic only after identifying the actual cause. Then regenerate and rerun QA.

To change the long-edge diagnostic threshold:

```bash
python tools/gis/validate_greater_durban_road_graph.py data/geography/game/greater_durban_road_graph.json --long-edge-units 150
```

The threshold is expressed in the graph's game units, so it must be interpreted alongside the chosen converter scale.

## Review rules

- Multiple components are not automatically defects; municipal extracts may include legitimate isolated cul-de-sacs or disconnected road sections.
- Degree-one nodes can be legitimate dead ends.
- Long edges can be real uninterrupted road segments or missing geometry.
- A geometric crossing is not automatically a junction. Bridges, flyovers and grade-separated crossings need separate review.
- The converter currently joins nearby vertices within its snap tolerance. Excessive snapping can create false connections; too little can leave gaps.
- The four agreed regions and the connecting corridors must all be represented. A large component alone does not prove the right roads are connected.

## Not yet completed

- Full municipal extraction and Sprint 24 validation.
- Actual graph generation using a verified origin and scale.
- Running this QA tool on that graph and reviewing its output.
- Map-based confirmation of CBD, Cato Manor, KwaMashu, Umlazi and the inter-region corridors.
- Geometric intersection detection and grade-separation classification.
- Godot route testing and target-Dell performance validation.

## Acceptance

Sprint 26 delivers repeatable connectivity diagnostics. It does not certify the Greater Durban graph or switch the runtime away from its provisional fallback. Geographic and gameplay acceptance still require the full source dataset, map review and Godot testing.
