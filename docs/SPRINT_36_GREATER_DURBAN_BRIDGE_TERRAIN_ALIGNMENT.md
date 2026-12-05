# Sprint 36 – Greater Durban Bridge Connection and Terrain Alignment QA

**Status:** Read-only terrain-contact QA component committed. It does not modify the world and has not been tested in Godot.

## Objective

Add a safe way to inspect whether bridge-road approach endpoints meet the surrounding terrain elevation, without automatically moving or reshaping any real-world geometry.

## Delivered

- `scripts/world/durban/bridge_terrain_alignment_check.gd`
  - Godot 4 Node3D component with manually supplied local X/Z probe positions and expected local road-surface heights.
  - Casts physics rays against a specifically selected terrain collision layer.
  - Compares the terrain hit height with the expected road-surface height at each probe.
  - Reports missing terrain hits, height differences, pass/review status and the configured tolerance.
  - Supports multiple probes, including points across the road width if supplied.
  - Can run manually through `validate_terrain_contact()`; automatic startup is off by default.
  - Read-only: it does not move, deform, cut or fill terrain, and does not alter bridge or road meshes.

## Safe use

1. Use only after terrain collision is present in an isolated test scene.
2. Put terrain collision on a dedicated physics layer and set the matching collision mask.
3. Enter probe positions and expected surface heights from reviewed bridge/road geometry.
4. Run the check after physics is available.
5. Review every reported difference; do not automatically correct it from this report.

## Important limits

- A ray hit only proves that a collider exists beneath a probe; the user must ensure the selected collision layer contains terrain and not unrelated objects.
- Probe positions and expected heights are supplied manually; the component does not discover bridge ends or road edges.
- The configured tolerance is a prototype QA setting, not a construction or engineering standard.
- It does not validate road bearing, mesh seam normals, lateral alignment, road width, water clearance, drainage, structural safety or vehicle handling.
- It does not edit terrain or generate a conforming road surface.
- No real Durban crossing or terrain dataset has been processed or validated by this sprint.

## Validation still outstanding

- Run the component in an isolated Godot 4.7.2 scene with a known test terrain collider.
- Confirm collision-layer filtering, ray results, expected-height comparisons and multi-probe reporting.
- Run against reviewed road/bridge/terrain data only after the GIS extraction, origin and scale are calibrated.
- Keep the live Greater Durban world unchanged until the Product Owner approves integration.
