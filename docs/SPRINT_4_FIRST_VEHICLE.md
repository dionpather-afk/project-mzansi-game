# Project Mzansi – Sprint 4: First Drivable Vehicle

**Status:** Basic vehicle prototype committed; local physics and interaction tests pending.

## Goal

Add one original placeholder vehicle with a third-person driving camera, entry/exit and basic driving controls. This is a prototype, not a final branded or licensed vehicle model.

## Files

- `scenes/vehicles/test_vehicle.tscn` – low-poly placeholder vehicle, collision and proximity area.
- `scripts/vehicles/test_vehicle.gd` – acceleration, reverse, steering, braking, entry and exit.
- Main scene integration – one vehicle placed near the player in the CBD prototype block.

## Controls

| Key | Action |
|---|---|
| E | Enter nearby vehicle / exit when stopped |
| W | Accelerate |
| S | Reverse |
| A / D | Steer |
| Space | Brake |

The vehicle can only be exited when nearly stopped. The player character is hidden and paused while driving, then restored beside the vehicle on exit.

## Validation pending

- [ ] Enter only when close to the vehicle.
- [ ] Confirm player hides and vehicle camera becomes active.
- [ ] Test acceleration, reverse, steering and braking.
- [ ] Confirm vehicle collision and road/pavement interaction.
- [ ] Stop and exit; confirm player and camera are restored.
- [ ] Check stability and frame rate on the target PC.

Driving feel, suspension, wheels, sound, damage, ownership and vehicle customisation are later improvements.
