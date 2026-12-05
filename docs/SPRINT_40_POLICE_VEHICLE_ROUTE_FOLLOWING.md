# Sprint 40 – Police Vehicle Road-Route Following

**Status:** Vehicle route-following improvements committed. Godot runtime testing and real Greater Durban road validation remain outstanding.

## Objective

Improve the way a road vehicle follows the route returned by the Greater Durban navigation graph. A vehicle should slow near waypoints and sharp turns, avoid overshooting a waypoint, and stop safely when a route cannot be found.

## Delivered

Updated `scripts/police/police_response.gd`:

- Uses Sprint 39's detailed route result API rather than accepting any non-empty path as proof of success.
- Applies a maximum 65-game-unit snap distance when requesting a pursuit route. This prevents a distant road node from being silently selected.
- Recalculates the moving player's destination route every 1.25 seconds.
- Adds acceleration and braking instead of instantly moving at a fixed speed.
- Reduces target speed when approaching a waypoint or taking a sharper turn.
- Advances waypoints using ground-plane distance and limits each movement step to the remaining waypoint distance, reducing overshoot.
- Smooths vehicle heading changes.
- Retains the existing lightweight obstacle-ray steering as a secondary aid.
- Brings the vehicle to a stop when route calculation fails or the route ends.
- Resets vehicle speed when wanted status clears.

## Limitations

- This is still a lightweight kinematic placeholder, not a full vehicle physics controller.
- The patrol vehicle has no wheel steering, suspension, tyre grip, braking physics, traffic rules or collision-aware lane following.
- Obstacle steering is a simple raycast deflection and can still produce awkward movement.
- The route graph remains provisional until actual Greater Durban GIS roads are extracted, calibrated and reviewed.
- Current road graph edges are bidirectional; one-way streets, turn restrictions, road classes, traffic, closures and travel-time costs are not modelled.
- Taxi/bus public transport still uses its earlier short visual placeholder route and has not yet been connected to the road graph.
- No Godot parser, gameplay or performance test has been run.

## Validation still required

1. Run the pursuit scenario in Godot and confirm the patrol vehicle follows each route.
2. Check slowing at turns and waypoints, route recalculation, and stopping when no route exists.
3. Check obstacle steering and ensure it does not push the vehicle off the road.
4. Test on the target Dell for frame rate and memory use.
5. Repeat with the geographically reviewed road graph when it becomes available.
