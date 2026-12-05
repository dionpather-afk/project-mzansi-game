# Project Mzansi – Sprint 15: Greater Durban Regional Identity and Landmark Silhouettes

**Status:** Original low-poly landmark silhouettes and regional anchor structures committed; local Godot validation and geographic placement review pending.

## Goal

Make the connected Greater Durban prototype easier to recognise as Durban by adding a first set of named civic, tourism, heritage, retail and transport anchors. Keep the assets lightweight and original.

## Implemented

- Added an original simplified Durban City Hall-inspired civic building and tower silhouette.
- Added a lightweight segmented arch and stadium bowl silhouette labelled Moses Mabhida Stadium.
- Added a simplified waterfront attraction complex labelled uShaka Marine World.
- Added a low-rise heritage-centre anchor in the Cato Manor region, labelled Cato Manor Heritage Centre.
- Added a combined retail/transport-node anchor in KwaMashu, labelled Bridge City.
- Added a large retail-centre anchor in Umlazi, labelled Umlazi Mega City.
- Added floating in-world location labels.
- Added collision to the main landmark building masses.
- Reused simple box meshes and materials; no external models, textures, logos, photographs or copied sign artwork were added.

## Files changed

- `scripts/world/durban/greater_durban_world.gd` – creates the landmark structures and labels as part of the Greater Durban scene.

## Geographic accuracy warning

The real place names are used as reference labels, but the prototype structures are original approximations. Their positions, dimensions, orientation, architecture, entrances and distances are provisional game-space values. They are **not** accurate real-world footprints or surveyed placements. The municipal road geometry export, coordinate reference system, scale calibration and landmark control points remain outstanding.

Do not describe the current build as a faithful map of Durban. The purpose of this sprint is to establish visual anchors that can later be repositioned and refined using verified geographic references.

## Rights and representation

- Real place names are factual references; their use does not imply endorsement.
- No third-party logos or photographs have been copied.
- Future branded signage, exact architectural reproductions, photographs and other protected assets require separate rights review.
- The four regions must be represented as lived-in places with varied everyday activity, not stereotypes or crime-only backdrops.

## Local validation checklist

- [ ] Open the project in the target Godot 4.7 stable editor.
- [ ] Confirm the Greater Durban scene loads without script or resource errors.
- [ ] Confirm all six landmark labels appear in their intended regions.
- [ ] Check collision around the landmark building masses.
- [ ] Check that landmarks do not block the provisional corridor roads.
- [ ] Measure frame rate and memory use on the Dell with 8 GB RAM / Intel Iris Xe.
- [ ] Review landmark locations against verified municipal GIS and trusted public references before claiming geographic accuracy.

## Definition of done

Sprint 15 source work is committed. It is not accepted as working until the local validation checklist passes. Geographic accuracy remains a separate task and cannot be signed off until the GIS coordinate system and control points are verified.
