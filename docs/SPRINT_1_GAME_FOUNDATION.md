# Project Mzansi – Sprint 1: Game Foundation

**Status:** Project scaffold committed; local Godot validation pending.  
**Target engine:** Godot 4.x  
**Target device:** Dell Latitude 5420, Windows 11 Pro, Intel Core i5-1145G7, 8 GB RAM, Intel Iris Xe integrated graphics.

## Sprint goal

Create the smallest valid Godot project foundation that can be opened and launched locally. This sprint does not yet implement the playable character, vehicles, NPCs, missions or Durban map.

## Deliverables added

- `project.godot`: project identity, main scene, 1280 × 720 starting window, input actions and Compatibility renderer.
- `scenes/core/main.tscn`: lightweight 3D boot scene with a floor, light, camera and status label.
- `scripts/core/main.gd`: startup confirmation in the Godot output panel.
- `.gitignore`: excludes Godot-generated cache and local editor/build files.
- Initial folders for scenes and scripts.

## Input actions prepared

| Action | Default key | Purpose |
|---|---|---|
| Move forward | W | Forward movement in Sprint 2 |
| Move backward | S | Backward movement in Sprint 2 |
| Move left | A | Left movement in Sprint 2 |
| Move right | D | Right movement in Sprint 2 |
| Sprint | Shift | Faster movement in Sprint 2 |
| Jump | Space | Jump/step testing in Sprint 2 |
| Interact | E | Interaction in a later sprint |
| Pause | Esc | Pause/menu foundation for later use |

These actions are configured but are not connected to gameplay yet.

## Hardware-conscious settings

The project uses Godot's Compatibility renderer as a conservative starting point for the Intel Iris Xe integrated graphics. The initial scene is deliberately simple. This is a starting configuration, not a performance guarantee; actual frame rate and stability must be measured on the target PC.

## Local verification checklist

Do these checks after Godot 4.x is installed:

- [ ] Open the project by selecting the folder containing `project.godot`.
- [ ] Confirm Godot imports the project without parse or resource errors.
- [ ] Press F6 only if testing the scene directly; use F5 to run the project main scene.
- [ ] Confirm the window opens and displays the Project Mzansi Sprint 1 status text.
- [ ] Confirm the Output panel prints the startup confirmation.
- [ ] Close the game and editor normally.
- [ ] Reopen the project and run it a second time.
- [ ] Record the exact Godot version and any warnings/errors.

## Definition of done

Sprint 1 is complete only after the local verification checklist passes on the target PC and the Product Owner confirms the result. A GitHub commit alone does not prove that the project runs.

## Not included in this sprint

- Player movement or character model.
- Camera-follow behaviour.
- Durban streets, buildings or landmarks.
- Vehicle driving.
- NPCs, dialogue, missions, economy or save/load.
- Any paid tools, plugins, assets or cloud services.

## Next sprint

Sprint 2 adds a temporary player character, third-person camera, walking/running, and collision tests in a small test environment.
