# Sprint 42 – Greater Durban Ambient Road Traffic

**Status:** Three lightweight road-graph traffic vehicle prototypes committed. Godot runtime, collision and performance testing remain outstanding.

## Objective

Make the connected Greater Durban prototype feel less empty by adding a small number of ordinary vehicles moving between the CBD and the three outlying core regions.

## Delivered

- Added `scripts/vehicles/ambient_traffic_vehicle.gd`, a reusable low-poly ambient car that follows a supplied road-graph path.
- Added three ambient traffic vehicles to `scripts/world/durban/greater_durban_world.gd`: CBD–Cato Manor, CBD–KwaMashu / Bridge City and CBD–Umlazi.
- Each vehicle requests its route from the shared `DurbanRoadNetwork.get_route_details()` API.
- Vehicles are spawned partway along their route to avoid placing all three at the CBD at once.
- Vehicles reverse along their route at the endpoints, creating a repeating two-way visual flow.
- Each corridor has a slightly different speed and paint colour.
- Cars use simple box meshes for body, cabin and wheels; no external assets or expensive physics are required.
- Traffic is only created when the route request succeeds and returns at least two road points with a meaningful graph cost. No direct off-road fallback is used.

## Current scope and limitations

- Three ambient cars only; this is a deliberately small first traffic pass for the 8 GB RAM / Intel Iris Xe target.
- Vehicles are visual kinematic placeholders, not rigid-body cars. They have no suspension, steering-wheel simulation, engine audio, damage, fuel, lights or player entry.
- No lane-level road geometry exists yet. Vehicles follow graph node centre-lines, so they do not keep realistic left/right lane offsets.
- No vehicle-to-vehicle spacing, collision avoidance, traffic lights, stop signs, junction priority, overtaking, parking, pedestrians crossing or traffic congestion is implemented.
- One vehicle uses each corridor and reverses along the same route. This is not a realistic traffic-volume or route-frequency simulation.
- Generated GIS routes are only as accurate as the source graph and its calibration. The provisional fallback graph remains illustrative rather than geographically accurate.
- No Godot parser, gameplay, collision or performance test has been run.

## Validation still required

1. Open the project in Godot and confirm both scripts parse.
2. Confirm all three vehicles spawn only when their graph routes are valid.
3. Confirm each car travels to its destination and reverses without jumping or getting stuck.
4. Check overlap with the minibus taxi, police vehicle, pedestrians, buildings and road props.
5. Confirm route behaviour when a destination cannot be reached.
6. Measure frame rate and memory use on the target Dell.
7. After GIS calibration, review each route against Greater Durban roads and add lane offsets, junction rules and safe vehicle spacing.

