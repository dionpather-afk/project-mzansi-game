# Sprint 34 – Greater Durban Bridge Structure Generation Framework

**Status:** Reusable Godot bridge blockout component committed. It is not attached to any live scene and has not been tested in Godot.

## Objective

Create a reusable, lightweight procedural bridge blockout that can be placed later when a real crossing has been verified and its dimensions, bearing and elevation are known.

## Delivered

- `scripts/world/durban/procedural_bridge_blockout.gd`
  - Godot 4 Node3D component using built-in BoxMesh and BoxShape3D resources.
  - Creates a simple straight deck, configurable supports and optional side railings.
  - Can create collision boxes for the generated parts.
  - Uses local +X as the bridge direction; the parent Node3D must be rotated to a separately validated road bearing.
  - Requires positive explicit deck length, width, thickness and support depth. Defaults are zero so an unconfigured bridge will not generate.
  - Railing dimensions are either both zero (disabled) or both positive.
  - Generation is opt-in; `build_on_ready` defaults to false.
  - Regeneration clears previously generated bridge parts first.
- No third-party assets, paid tools or external models are required.

## How it will be used later

1. Verify a crossing using the Sprint 32 review process.
2. Confirm the bridge's actual length, width, deck elevation, road bearing, support arrangement and clearance from reliable source data.
3. Calibrate the location and orientation against the final road graph and terrain.
4. Attach this component to a dedicated test scene, set reviewed dimensions, and inspect the blockout.
5. Only after testing and approval should a bridge be integrated into the Greater Durban world.

## Important limits

- This is a generic straight bridge blockout, not a replica of any named Durban bridge.
- Support count and support depth are explicit blockout inputs, not engineering recommendations.
- It does not infer bridge bearing, deck elevation, span, river width, water depth, bank profile, foundations or load capacity.
- It does not create curved decks, ramps, abutments, piers shaped to a real structure, navigation clearance, road snapping or terrain-conforming approaches.
- The script is not connected to the Sprint 33 placement manifest or any live scene.
- No real bridge has been generated because no crossing has yet completed the full data and evidence workflow.

## Validation still outstanding

- Open the project in the target Godot 4.7.2 standard build.
- Create a temporary isolated test scene and assign reviewed test dimensions.
- Check mesh orientation, collision, support placement and performance.
- Compare against a real verified crossing before using any real-world dimensions.
- Keep Sprint 12 full integration and acceptance testing outstanding until all relevant systems are ready.
