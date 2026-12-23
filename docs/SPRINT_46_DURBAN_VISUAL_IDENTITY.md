# Sprint 46 – Durban Visual Identity

**Status:** Built and tested; awaiting Product Owner review
**Budget:** R0. No paid tools, downloads or third-party assets.

## Goal

Move the prototype from a black-void "greybox" towards a world that reads as
Durban: daylight, real surfaces, a recognisable skyline, landmarks and
neighbourhood character.

## What changed

| Area | Change |
|---|---|
| Sky and light | Daytime procedural sky, warm sun with soft shadows, light coastal haze, filmic tone mapping (`scenes/core/main.tscn`) |
| Surfaces | New `DurbanMaterials` library (`scripts/world/durban/durban_materials.gd`): asphalt, paving, concrete, painted plaster, grass, sand, corrugated iron, glass, animated ocean. All textures are generated in-engine from noise, so there is no licence or download dependency |
| Building windows | Facade material draws real window grids (punched, ribbon office and narrow civic styles) on every side, aligned to 3.2 m storeys |
| Ground and coast | Walkable grass ground everywhere inland; Marine Parade road; palm-lined promenade; beach, surf lines, three piers and the Indian Ocean |
| Skyline | CBD tower blocks and a beachfront hotel row |
| Durban City Hall | Stone block, columned portico with pediment, green copper central dome and four corner domes |
| Moses Mabhida Stadium | Open white oval bowl, seating, pitch, roof ring and the arch with split south legs |
| uShaka Marine World | Stranded ship hull with funnels and masts, pools and two water slides; moved to the south end of the beachfront |
| Townships | Cato Manor, KwaMashu and Umlazi now have small plastered homes with corrugated roofs, doors, windows, boundary walls, trees, informal dwellings (Cato Manor) and occasional spaza/tuck shops |
| Malls | Bridge City and Umlazi Mega City get glass shopfronts and car parks |
| Signs | Fixed backwards (mirrored) lettering on shop, street, bus stop, vendor and A-frame signs |

## Testing performed

- Godot 4.7.1 headless import: 0 script errors.
- Main scene run headless for 900 frames: 0 script errors.
- Rendered screenshots (software OpenGL, 1600x900) of the CBD, City Hall,
  stadium, beachfront, uShaka, Cato Manor, KwaMashu, Umlazi and an aerial view,
  reviewed visually.

## Not yet tested / known limitations

- Frame rate on a real gaming PC has not been measured. The townships add a
  few thousand simple objects; performance work (merging meshes) may be needed.
- Shapes are original, simplified interpretations, not surveyed models.
- Distances between areas are still far shorter than real Greater Durban.
- Marine Parade is visual only; it is not yet part of the AI road network.
- Characters and vehicles are still simple block models.

## Rollback

Revert the Sprint 46 merge commit. Gameplay scripts (player, vehicles,
police, missions, traffic logic) were not changed.

## Proposed next step (zero budget)

Use free CC0 ("no rights reserved") 3D asset packs hosted on GitHub for
cars, people and street props, recorded in `docs/ASSET_REGISTER.md`.
