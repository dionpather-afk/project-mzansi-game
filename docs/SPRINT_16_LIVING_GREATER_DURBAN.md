# Project Mzansi – Sprint 16: Living Greater Durban

**Status:** Lightweight regional pedestrian routes, transport-stop markers and a moving minibus-taxi prototype committed; local Godot validation pending.

## Goal

Give the connected Greater Durban prototype visible everyday activity without expensive crowd simulation. Add a small number of pedestrians in Cato Manor, KwaMashu and Umlazi, basic public-transport stop markers and one moving minibus-taxi placeholder in the CBD test area.

## Implemented

- Added two pedestrian instances to each of Cato Manor, KwaMashu and Umlazi (six new pedestrians).
- Reused the existing lightweight pedestrian scene and waypoint controller.
- Gave the regional pedestrians short local pavement routes and simple neighbourhood greetings.
- Added a simple taxi/bus stop marker, sign and bench in each of the three outlying regions.
- Added one original low-poly minibus-taxi placeholder that moves along a short north-south CBD test route.
- Kept the population and geometry deliberately small for the target 8 GB RAM / Intel Iris Xe PC.
- Kept the existing three CBD pedestrians in place.

## Files changed

- `scripts/world/durban/greater_durban_world.gd` – creates regional pedestrians, transport-stop props and the moving minibus-taxi placeholder.

## Important limitations

- These are prototype routes, not real public-transport routes or timetables.
- Taxi-stop positions are provisional game-space locations, not verified real-world ranks or stops.
- Pedestrians currently use the existing capsule placeholder; no final human models, animation system, crowd avoidance, traffic rules or time-of-day schedule have been added.
- The minibus taxi is a visual moving prototype only. It is not yet a drivable vehicle, has no passenger system and does not interact with traffic.
- No claim is made that pedestrian routes or taxi movement match real Durban behaviour.

## Performance approach

The build adds six pedestrians, three small stop markers and one simple moving vehicle. It avoids navigation meshes, complex pathfinding, high-resolution assets and large crowds. Actual frame rate and memory use must still be measured on the target Dell.

## Local validation checklist

- [ ] Open the project in Godot and confirm there are no parse or resource errors.
- [ ] Confirm six new pedestrians appear in the three outlying regions.
- [ ] Confirm pedestrians remain on the intended pavement surfaces and their routes loop.
- [ ] Confirm the existing CBD pedestrians and player interaction still work.
- [ ] Confirm all three transport-stop markers appear.
- [ ] Confirm the minibus-taxi moves along the CBD road without obstructing the player.
- [ ] Measure frame rate and memory use on the Dell.
- [ ] Adjust or disable population/vehicle activity if performance is poor.

## Definition of done

Sprint 16 source work is committed. It is not accepted as working until the local Godot validation checklist passes. The next deeper step is a proper world clock and time-based NPC routines, followed by more complete public-transport behaviour after the road network is geographically validated.
