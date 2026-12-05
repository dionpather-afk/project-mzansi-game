# Project Mzansi – Sprint 3: First Durban CBD Environment

**Status:** Procedural CBD block with road markings, cycling traffic signals, provisional signs, bus shelter, public-realm details, detailed upper-floor facades and original street-life props committed; local Godot validation and geographic review pending.

## Goal

Create the first small, lightweight, fictionalised city block to replace the empty test floor. This is an original low-poly block inspired by the broad urban form of Durban CBD, not a surveyed or exact reproduction of a real street.

## Files

- `scenes/cities/durban/cbd/cbd_block.tscn` – reusable environment scene.
- `scripts/world/durban/cbd_block.gd` – creates roads, pavements, placeholder buildings, windows, road markings and street lamps.
- `scenes/core/main.tscn` – loads the block as the current player test environment.

## Current layout

- One north-south road and one crossing road.
- Raised pavements.
- Eight building masses with road-facing upper-floor windows.
- Varied upper-floor facades with projecting balconies on selected buildings, sun-shading fins on others, roof parapets and rooftop service units.
- Eight original fictional ground-floor shopfronts with display glazing, central doors, fascia signs and shallow awnings.
- Road markings and street lamps.
- Four generic zebra crossings at the junction and stop lines on each approach.
- Four low-poly traffic-signal heads with a simple north-south / east-west red, amber and green cycle.
- Two street-name signposts using clearly provisional labels (“CBD STREET” and “CROSS STREET”); these are placeholders, not verified Durban road names.
- One original low-poly bus shelter with a bench and a “BUS STOP” panel.
- Four public litter bins, six pavement bollards, two planted street planters and two utility cabinets.
- Two original vendor-display stalls, two pavement A-frame boards, delivery/display crates and a community noticeboard. These are static visual props; working vendors, pedestrians and shop interactions are reserved for later gameplay sprints.
- Static collision for the pavements and building masses.
- No copied map tiles, photographs, logos or third-party models.

## Accuracy warning

All dimensions, placements, crossing positions, signal positions, street-sign locations, placeholder street names, bus-stop location, litter-bin/bollard/planter/cabinet positions, vendor-stall and display-prop positions, noticeboard placement, building shapes, upper-floor facade details, shopfronts and fictional shop names are temporary game-design placeholders. Signal timing is illustrative, not an operational traffic plan. They are not claimed to match the measured position, height or footprint of any real Durban building or street. The Greater Durban geographical master plan and municipal GIS layers remain the reference for the next geography pass. Commercial reuse conditions for any external GIS data must be checked before derived data is incorporated.

## Performance approach

The block uses simple box meshes and materials with no high-resolution textures. It is intended as a small performance-conscious first environment for the target 8 GB laptop. Actual frame rate and stability must be measured on the Dell.

## Validation still required

- [ ] Open the project in Godot and confirm no parse or resource errors.
- [ ] Confirm player can walk along the road and pavements.
- [ ] Confirm building and pavement collisions.
- [ ] Check zebra crossing markings are visible and aligned with the junction.
- [ ] Confirm traffic signals cycle through red, amber and green for the two crossing directions.
- [ ] Check camera behaviour near buildings.
- [ ] Check the vendor displays, A-frame boards, delivery crates and noticeboard are visible and do not obstruct the player route.
- [ ] Check frame rate on the target PC.
- [ ] Compare the block's scale and orientation with the approved Durban map plan before replacing placeholders with geographically grounded geometry.
