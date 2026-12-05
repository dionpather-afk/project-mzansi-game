# Sprint 41 – Greater Durban Minibus Taxi Route Service

**Status:** Route-based minibus-taxi prototype committed. Godot runtime testing and geographic validation remain outstanding.

## Objective

Replace the earlier short CBD back-and-forth taxi animation with a public-transport prototype that requests routes from the shared Greater Durban road graph and visits the four agreed core areas.

## Delivered

Updated `scripts/world/durban/greater_durban_world.gd`:

- Replaced the two-point taxi animation with a repeating six-leg service pattern: Durban CBD → Cato Manor → CBD → KwaMashu / Bridge City → CBD → Umlazi → CBD.
- Each leg requests a route from the Sprint 39 `DurbanRoadNetwork.get_route_details()` API.
- Uses a 65-game-unit maximum snap distance. If a route is unavailable, the taxi waits five seconds and retries rather than driving directly across the map.
- Follows the returned road graph waypoints, turns towards its direction of travel and limits movement to the remaining waypoint distance.
- Adds a short three-second stop dwell at each destination.
- Adds named taxi/bus stop markers in the CBD, Cato Manor, KwaMashu and Umlazi.
- Adds an overhead route/status label and a simple passenger count with an eight-passenger capacity.
- Uses abstract passenger accounting only: passengers are counted as boarding/leaving at stops, but no boarding animations, passenger seats, fares or individual passenger journeys are implemented.
- Keeps the taxi as a lightweight visual placeholder to limit hardware cost.

## Geographic and gameplay limitations

- The route stop positions are provisional game-space coordinates that match the current fallback graph layout. They are not surveyed taxi ranks or verified real-world routes.
- If the generated GIS graph is active, the taxi follows that graph only if its calibration, topology and stop proximity are correct.
- The fallback graph is illustrative, not a real Durban street map.
- Graph edges are currently treated as bidirectional; one-way streets, turn restrictions, traffic, road closures, speed limits, fares, timetables and route variants are not modelled.
- The prototype represents one minibus taxi only. It does not simulate a fleet, taxi associations, dispatch, queues, passenger AI or bus schedules.
- Taxi movement is a simple kinematic waypoint follower, not a full vehicle physics controller.
- No Godot parser, gameplay or performance test has been run.

## Validation still required

1. Open the project in Godot and confirm the script parses.
2. Confirm the taxi completes the full CBD–Cato Manor–CBD–KwaMashu–CBD–Umlazi cycle.
3. Confirm the taxi waits at stops and updates its route/status and passenger count.
4. Confirm it waits and retries when a route cannot be found.
5. Check that the vehicle remains on the road surfaces and does not collide with stop props or pedestrians.
6. Test frame rate and memory use on the target Dell.
7. Replace provisional stops and routes with geographically reviewed locations after the Greater Durban GIS network is generated and calibrated.
