# Project Mzansi – Sprint 2: First Playable Character

**Status:** Prototype files committed; local Godot validation pending.  
**Target:** Godot 4.7 feature line, GDScript, Compatibility renderer.

## Sprint goal

Create the first controllable character prototype in a small test arena. This is a movement and camera test, not the final Durban protagonist model or a finished district.

## Added prototype files

- `scenes/player/player.tscn`: CharacterBody3D with capsule collision, temporary capsule appearance, spring arm and third-person camera.
- `scripts/player/player_controller.gd`: walking, running, jumping, gravity, acceleration and movement-facing rotation.
- `scenes/core/main.tscn`: uses the player scene in a simple flat test arena.

## Controls

| Key | Action |
|---|---|
| W / A / S / D | Move |
| Shift | Run |
| Space | Jump |
| Esc | Reserved for pause; not implemented in this prototype |

Movement is currently relative to the character's facing direction. Mouse camera orbit, animations, final character art, slopes, stairs, interaction and vehicles are not included yet.

## Local test checklist

- [ ] Open the project in the target Godot 4.7 stable editor.
- [ ] Run the main project with F5.
- [ ] Confirm the temporary character appears on the test floor.
- [ ] Test forward, backward, left and right movement.
- [ ] Test running and jumping.
- [ ] Confirm the camera follows the character.
- [ ] Confirm the character stays on the floor and does not fall through.
- [ ] Record any errors or unexpected movement.

## Definition of done

Sprint 2 is complete only after the prototype is run and the movement, jump, collision and camera checks pass on the development PC. The temporary capsule is a placeholder, not the final protagonist design.

## Next work after validation

Improve camera control and movement feel, then add a basic animation setup before starting the first compact Durban environment.
