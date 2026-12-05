# Sprint 44 – Greater Durban Pedestrian-Aware Traffic

## Objective

Make the ambient road traffic respond more carefully to pedestrians while keeping the system lightweight for the target laptop.

## Delivered

- Updated `scripts/vehicles/ambient_traffic_vehicle.gd`.
- Ambient vehicles inspect the small shared `pedestrians` group.
- A pedestrian ahead and close to the vehicle's forward path reduces the vehicle's desired speed.
- Existing smoothed acceleration/braking applies the slowdown gradually.
- Pedestrians outside the forward path do not affect the vehicle.

## Behaviour limits

This is a simple proximity check for the prototype. It is not physical collision avoidance, a guaranteed stopping system, a pedestrian crossing rule set or a full traffic simulator. The road graph and world positions remain provisional until GIS extraction, calibration and review.

## Acceptance checks for later Godot testing

- [ ] A vehicle slows when a pedestrian is ahead and close to its route line.
- [ ] A pedestrian well to the side does not cause unnecessary braking.
- [ ] The vehicle resumes smoothly after the pedestrian clears the path.
- [ ] No visible overlap occurs during repeated passes.
- [ ] Performance remains acceptable on the target Dell Latitude 5420.

## Test status

The code and documentation are committed to the private GitHub repository. They have not been parsed or run in Godot. Runtime behaviour and performance remain unverified.
