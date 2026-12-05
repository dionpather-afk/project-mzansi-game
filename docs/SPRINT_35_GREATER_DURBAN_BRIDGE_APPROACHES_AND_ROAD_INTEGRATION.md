# Sprint 35 – Greater Durban Bridge Approaches and Road Integration

**Status:** Reusable approach-ramp blockout component committed. It is isolated from the live world and has not been tested in Godot.

## Objective

Prepare road approach surfaces that meet a configured bridge deck, avoiding a visible gap between the bridge and its connecting road surfaces.

## Delivered

- `scripts/world/durban/bridge_road_approaches.gd`
  - Godot 4 Node3D component creating a left and right wedge-shaped road approach.
  - Local bridge direction is +X; the component's parent must be oriented to the separately verified bridge/road bearing.
  - Inner ends meet the configured bridge deck top elevation.
  - Outer ends use separately supplied road-surface elevations.
  - Road width, approach length and deck dimensions must be supplied explicitly.
  - Optional static collision is generated from each approach mesh.
  - Configurable maximum grade ratio blocks generation when either approach exceeds the selected blockout threshold.
  - Generation is opt-in; `build_on_ready` defaults to false.
  - Regeneration clears previous approach parts.
- Uses built-in Godot mesh tools only; no paid tools or third-party assets.

## Geometry assumptions

- The bridge deck is centred on the parent origin and its top surface is at `deck_thickness_m / 2`.
- Each approach is a straight wedge between the deck end and its outer road elevation.
- The approach road width is explicit; it is not inferred from municipal road class or lane data.
- The default maximum grade ratio is a configurable prototype guard, not a legal, engineering or accessibility standard.
- The underside thickness of the approach wedge is a small visual/collision blockout value, not a structural specification.

## Not included

- No automatic snapping to road graph nodes or generated road meshes.
- No road bearing inference, curved approaches, junctions, sidewalks, barriers, abutments, terrain conformity, drainage or water clearance.
- No bridge or road geometry is added to the live world.
- The component is not connected automatically to Sprint 33 placement manifests or Sprint 34 bridge blockouts.
- No real Durban bridge location, dimension or elevation is claimed.

## Validation still outstanding

- Run the full GIS road/river extraction and crossing evidence workflow.
- Confirm bridge deck dimensions, deck elevation, road surface elevations, approach lengths, widths and bearing from reviewed sources.
- Calibrate the shared origin and game scale against road and terrain data.
- Test an isolated scene in Godot 4.7.2 on the target Dell, checking end alignment, winding/normals, collision and grade rejection.
- Integrate only after review and Product Owner approval.
