# Project Mzansi – Sprint 19: Visible Police Response Prototype

**Status:** Original low-poly police officer placeholders, a patrol vehicle placeholder, wanted-state response connection, direct pursuit steering, search-state reacquisition and a debug-only test trigger committed; local Godot validation pending.

## Goal

Make the Sprint 18 wanted framework visible in the Greater Durban game scene. The response is an original fictional gameplay prototype, not a simulation of actual SAPS tactics, equipment, staffing or procedures.

## Implemented

- Added a police response controller to the main game scene.
- Added original low-poly officer placeholders using built-in Godot meshes and materials.
- Added an original patrol vehicle placeholder with body, windows, wheels and a blue roof light.
- Connected the response controller to wanted-state changes.
- On a reported incident, the visible response appears and the pursuit phase begins.
- Added up to three lightweight officer placeholders as wanted level increases.
- Added one patrol vehicle from two wanted stars upward.
- Officers move towards the player during pursuit using simple direct steering.
- The patrol vehicle follows the player using simple direct steering.
- When direct contact is lost, the response enters a search state around the last-known player position.
- If the player remains close to the search centre after a short grace period, the system can reacquire the player and renew pursuit.
- Response visuals are removed when the wanted state clears.
- Added a debug-only F6 test trigger in debug builds to create a two-star incident and display the response.

## Files added

- `scripts/police/police_response.gd`
- `docs/SPRINT_19_VISIBLE_POLICE_RESPONSE.md`

## Files updated

- `scenes/core/main.tscn` – adds the police response controller to the main world.
- `scripts/core/main.gd` – adds the debug-only F6 test incident trigger.
- `docs/DEVELOPMENT_ROADMAP.md` – records Sprint 19.
- `docs/MASTER_GAME_FEATURES_REGISTER.md` – updates the reporting and pursuit prototype statuses.
- `docs/KNOWN_ISSUES.md` – records the remaining police-response limitations.
- `README.md` – adds the Sprint 19 record and current status.

## Current limitations

- Officer and vehicle models are simple original placeholders, not final character art or branded SAPS replicas.
- Movement is direct game-space steering. There is no road graph, pathfinding, obstacle avoidance, traffic awareness or realistic vehicle handling.
- The patrol vehicle is a visual follower, not a fully drivable or physics-based police car.
- Officers do not yet arrest, detain, search or interact with the player.
- No automatic crime detection, witness simulation or CCTV system is connected. F6 is only a development test trigger.
- The response is deliberately limited to a maximum of three officer placeholders and one patrol vehicle to protect performance on the target hardware.
- The police response is fictional and must not be described as real SAPS policy or procedure.

## Local validation checklist

- [ ] Open the project in Godot 4.7 stable and confirm the new response script parses.
- [ ] Run the main scene and confirm no police objects appear while wanted status is clear.
- [ ] In a debug build, press F6 and confirm a two-star incident is reported.
- [ ] Confirm officers and the patrol vehicle appear and follow the player.
- [ ] Trigger loss of direct contact from a controlled debug test and confirm the response enters search.
- [ ] Remain near the last-known position and confirm pursuit can be reacquired.
- [ ] Move outside the search radius and confirm the search can expire without an immediate reacquisition.
- [ ] Confirm the response disappears when wanted status clears.
- [ ] Test wanted-level increases and confirm the response scales up without duplicate vehicles.
- [ ] Confirm character switching remains blocked during pursuit and search.
- [ ] Check collisions, frame rate and memory use on the target Dell.

## Definition of done

Sprint 19 source work is committed. It is not accepted as working until the local Godot validation checklist passes. Road-aware navigation, proper police vehicle physics, officer animations, arrest outcomes and automatic crime detection remain later development work.
