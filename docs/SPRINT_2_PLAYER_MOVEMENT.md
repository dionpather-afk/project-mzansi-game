# Project Mzansi – Sprint 2: First Playable Character

**Status:** Player controller, temporary model, third-person camera and procedural placeholder walk/run cycle committed; local Godot validation pending.  
**Target:** Godot 4.7 feature line, GDScript, Compatibility renderer.

## Sprint goal

Create the first controllable character prototype in a small test arena. This is a movement and camera test, not the final Durban protagonist model or a finished district.

## Prototype files

- `scenes/player/player.tscn`: CharacterBody3D with capsule collision, temporary low-poly body parts, spring arm and third-person camera.
- `scripts/player/player_controller.gd`: walking, running, jumping, gravity, acceleration, facing rotation, mouse-look and lightweight procedural limb movement.
- `scenes/core/main.tscn`: player scene integrated into the current Greater Durban prototype.

## Controls

| Input | Action |
|---|---|
| W / A / S / D | Move |
| Shift | Run |
| Space | Jump |
| Mouse movement | Rotate view |
| E | Interact / enter vehicle |
| Left mouse click | Recapture the mouse if released |

The mouse controls the character's horizontal facing direction and the camera's vertical angle. Movement follows the character's facing direction. The camera pitch is limited to avoid flipping over. The temporary walk/run cycle swings the arms and legs in opposition; it is a placeholder until proper character animation assets are produced.

## Not included yet

Final character art, authored animation clips, camera collision testing inside buildings, controller support, slope/stair tuning and polished locomotion transitions.

## Local test checklist

- [ ] Open the project in the target Godot 4.7 stable editor.
- [ ] Run the main project with F5.
- [ ] Confirm the temporary character appears in the test world.
- [ ] Test forward, backward, left and right movement.
- [ ] Test walking, running and jumping.
- [ ] Confirm arms and legs move while walking/running and return to rest when stopped.
- [ ] Move the mouse and confirm horizontal view rotation and vertical camera pitch.
- [ ] Confirm the camera follows the character.
- [ ] Confirm the character stays on the floor and does not fall through.
- [ ] Record any errors or unexpected movement.

## Definition of done

Sprint 2 is complete only after the prototype is run and the movement, jump, collision, camera and placeholder locomotion checks pass on the development PC. The temporary model and procedural limb motion are placeholders, not final character art or animation.

## Next work after validation

Tune camera collision and locomotion transitions, then proceed with the first compact Durban environment. Sprint 1 local validation remains a prerequisite for accepting the project foundation.
