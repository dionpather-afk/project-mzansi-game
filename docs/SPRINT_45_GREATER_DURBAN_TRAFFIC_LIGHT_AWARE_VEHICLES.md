# Sprint 45 – Greater Durban traffic-light-aware vehicles

## Goal

Connect the existing CBD prototype traffic lights to route-following ambient vehicles and the Greater Durban minibus taxi. Vehicles should approach the junction predictably, stop for red, make a safe stop on amber, and resume smoothly on green.

## Implemented

- Added a shared traffic-signal approach helper used by both ambient traffic cars and the minibus taxi.
- Registered the CBD prototype junction as a traffic-signal controller.
- Exposed the current signal state for a vehicle's travel direction:
  - North/south traffic receives green, amber and red in the existing north/south phases.
  - East/west traffic receives green, amber and red in the existing east/west phases.
- Vehicles detect a controller ahead, ignore controllers behind them and ignore approaches outside the junction corridor.
- Vehicles reduce speed progressively as they approach a red light and stop at the prototype stop-line buffer.
- Amber uses the current speed and configured braking rate to decide whether there is enough distance to stop. If not, the vehicle continues rather than attempting an unsafe late stop.
- Existing acceleration-rate smoothing is retained when slowing and moving off.
- The taxi now uses the same signal helper and tracks its speed so it can brake and depart smoothly.

## Files

- `scripts/vehicles/traffic_signal_approach.gd`
- `scripts/vehicles/ambient_traffic_vehicle.gd`
- `scripts/world/durban/cbd_block.gd`
- `scripts/world/durban/greater_durban_world.gd`

## Prototype assumptions and limitations

- The first signal controller is the existing single CBD prototype junction at the world origin. This does not yet create traffic lights throughout all four Greater Durban regions.
- The approach detector uses a lightweight forward-distance and lateral-distance check, not physics raycasts or a full lane/junction model.
- The stop-line buffer and amber braking calculation are prototype values, not verified South African traffic-engineering measurements or a legal driving model.
- The signal phases remain illustrative prototype timings, not actual eThekwini signal plans.
- The taxi and ambient traffic use route-following movement, not full vehicle physics.
- The feature depends on the CBD block being present in the running scene so its controller is registered.

## Validation checklist

- [ ] Open the project in the pinned Godot 4.7.2 editor and confirm no parse/resource errors.
- [ ] Confirm the CBD block registers in the `traffic_signal_controllers` group.
- [ ] Confirm north/south and east/west signal states match the visible lamps through all four phases.
- [ ] Confirm ambient cars stop before the junction on red.
- [ ] Confirm ambient cars resume smoothly on green.
- [ ] Confirm amber stops vehicles that have enough braking distance and allows vehicles too close for a safe stop to continue.
- [ ] Confirm the minibus taxi follows the same behaviour.
- [ ] Confirm vehicles do not stop for signals behind them or outside their route corridor.
- [ ] Check repeated approaches, endpoint reversals and interactions with vehicle spacing and pedestrian slowdown.
- [ ] Profile performance on the target Dell.

**Status:** Code and documentation committed. Godot parsing, runtime behaviour, junction alignment and target-hardware performance remain unverified.
