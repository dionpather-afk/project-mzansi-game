# Sprint 43 – Greater Durban Traffic Behaviour and Road Safety

## Objective

Make the ambient road traffic feel less like isolated moving props by introducing a lightweight first layer of vehicle awareness. Keep the implementation small enough for the project's low-spec target and do not pretend it is a full traffic simulator.

## Delivered

- Updated `scripts/vehicles/ambient_traffic_vehicle.gd`.
- Added a shared active-vehicle registry with cleanup when a vehicle leaves the scene.
- Added same-direction proximity checks. A car slows when another ambient car is ahead, close to its route line and travelling broadly in the same direction.
- Added smoothed acceleration and braking so speed changes are gradual.
- Added a simple speed reduction for sharper upcoming route turns.
- Updated `scripts/world/durban/greater_durban_world.gd` to spawn two cars on each of the three existing CBD-to-region corridors (six cars in total when all routes are available).
- Kept route acquisition on the shared road graph with bounded snapping and no off-road fallback.

## Behaviour rules

1. A vehicle only considers another active ambient vehicle; it does not treat opposing traffic as a vehicle to follow.
2. The vehicle checks whether another car is ahead and close to the same route line.
3. A close following gap reduces the desired speed. A larger gap allows the car to return gradually to its configured speed.
4. Sharper upcoming route turns reduce the desired speed.
5. Existing route endpoint reversal remains in place.

## Acceptance checks for later engine testing

- [ ] All six vehicles spawn only when their corridor routes are valid.
- [ ] Vehicles follow their assigned route and reverse at endpoints.
- [ ] A following vehicle slows when it approaches another vehicle travelling in the same direction.
- [ ] Opposing-direction vehicles do not cause unnecessary braking.
- [ ] Vehicles do not visibly overlap during repeated route cycles.
- [ ] Turn-speed reduction does not cause vehicles to stop or oscillate.
- [ ] No persistent invalid references remain after traffic nodes are removed.
- [ ] Performance is acceptable on the target Dell Latitude 5420.

## Not included

- Rigid-body vehicle physics or collision shapes.
- Pedestrian or static-obstacle detection.
- Lane offsets, lane changes, overtaking or traffic-side rules.
- Traffic lights, stop signs, junction priority or roundabout rules.
- Real traffic density, congestion, parking or timetables.
- Real-world route accuracy; the current graph is provisional or awaits GIS extraction, calibration and review.

## Test status

The code and documentation are committed to the private GitHub repository. They have not been parsed or run in Godot, and no gameplay, collision or performance tests have been completed. Sprint 12 remains the planned full integration and testing stage.
