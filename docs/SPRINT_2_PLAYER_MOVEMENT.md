# Project Mzansi – Sprint 2: First Playable Character

**Status:** Prototype files committed; local Godot validation pending.  
**Target:** Godot 4.7 feature line, GDScript, Compatibility renderer.

## Sprint goal

Create the first controllable character prototype in a small test arena. This is a movement and camera test, not the final Durban protagonist model or a finished district.

## Prototype files

- `scenes/player/player.tscn`: CharacterBody3D with capsule collision, temporary capsule appearance, spring arm and third-person camera.
- `scripts/player/player_controller.gd`: walking, running, jumping, gravity, acceleration, facing rotation and mouse-look.
- `scenes/core/main.tscn`: player scene in a simple flat test arena with on-screen controls.

## Controls

| Input | Action |
|---|---|
| W / A / S / D | Move |
| Shift | Run |
| Space | Jump |
| Mouse movement | Rotate view |
| Esc | Release or recapture the mouse |
| Left mouse click | Recapture the mouse |

The mouse controls the character's horizontal facing direction and the camera's vertical angle. Movement follows the character's facing direction. The camera pitch is limited to avoid flipping over.

## Not included yet

Final character art, animation, camera collision testing in buildings, controller support, slopes, stairs, interaction, vehicles and a full pause menu.

## Local test checklist

- [ ] Open the project in the target Godot 4.7 stable editor.
- [ ] Run the main project with F5.
- [ ] Confirm the temporary character appears on the test floor.
- [ ] Test forward, backward, left and right movement.
- [ ] Test running and jumping.
- [ ] Move the mouse and confirm horizontal view rotation and vertical camera pitch.
- [ ] Press Esc to release the mouse; click to capture it again.
- [ ] Confirm the camera follows the character.
- [ ] Confirm the character stays on the floor and does not fall through.
- [ ] Record any errors or unexpected movement.

## Definition of done

Sprint 2 is complete only after the prototype is run and the movement, jump, collision and camera checks pass on the development PC. The temporary capsule is a placeholder, not the final protagonist design.

## Next work after validation

Add a basic animation setup and improve movement feel, then start the first compact Durban environment. Sprint 1 local validation remains a prerequisite for accepting the project foundation.
