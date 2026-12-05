# Project Mzansi – Sprint 21: Police Road-Network Navigation

**Status:** Provisional Greater Durban waypoint graph and shortest-route solver committed; patrol vehicle follows graph waypoints during pursuit; local Godot and geographic validation pending.

## Goal

Replace the patrol vehicle's direct player-seeking movement with a route-based prototype using a small connected Greater Durban road graph. This sprint establishes the navigation architecture without falsely presenting provisional game-space coordinates as real Durban GIS geometry.

## Implemented

- Added `scripts/world/durban/durban_road_network.gd` as the `DurbanRoadNetwork` autoload.
- Added a small bidirectional waypoint graph linking the CBD prototype to provisional west/Cato Manor, north/KwaMashu and south/Umlazi corridors.
- Added local cross-street waypoint branches in each outlying region.
- Added nearest-road-node lookup for a world position.
- Added a Dijkstra shortest-route solver using road-segment distance as its current cost.
- Changed the police patrol vehicle to request a route and follow successive road waypoints.
- Recalculates the route periodically so a moving player can change the destination road node.
- Keeps the existing lightweight obstacle steering as a secondary movement aid.
- Clears the active route when the wanted state clears.

## Files added

- `scripts/world/durban/durban_road_network.gd`
- `docs/SPRINT_21_POLICE_ROAD_NETWORK_NAVIGATION.md`

## Files updated

- `project.godot` – registers `DurbanRoadNetwork` as an autoload.
- `scripts/police/police_response.gd` – patrol vehicle uses graph routes during pursuit.
- `docs/MASTER_GAME_FEATURES_REGISTER.md` – connected-road-network status updated to Prototype.
- `docs/DEVELOPMENT_ROADMAP.md` – Sprint 21 status and Sprint 22 next stage.
- `docs/KNOWN_ISSUES.md` – records that the graph is provisional and untested.
- `README.md` – adds Sprint 21 documentation.

## Geographic accuracy and limitations

- This graph is hand-authored from the existing provisional game-space corridor layout.
- It is not imported from municipal road geometry and does not prove the real roads connect in these ways.
- The graph does not yet include the full CBD grid, all township streets, ramps, bridges, one-way roads, road classes, turn restrictions, traffic, closures or terrain barriers.
- The route cost is straight segment length; it does not yet account for road speed, junction delay, road hierarchy or traffic.
- Patrol officers still use direct steering; this sprint changes the patrol vehicle route logic only.
- Obstacle steering remains a simple raycast adjustment and is not a full navigation/pathfinding solution.
- Real GIS extraction, coordinate-system confirmation, licence review and map validation remain outstanding.

## Local validation checklist

- [ ] Open the project in Godot 4.7 stable and confirm the new autoload parses.
- [ ] Confirm the project imports without missing resource or script errors.
- [ ] Run the main scene and trigger a debug wanted incident with F6.
- [ ] Confirm the patrol vehicle follows the CBD-to-region waypoint route rather than heading directly across the map.
- [ ] Test routes from the CBD toward each of the three provisional regional corridors.
- [ ] Move the player between regions and confirm the destination route recalculates.
- [ ] Confirm the vehicle advances through waypoints without oscillating or becoming stuck.
- [ ] Confirm the route clears when wanted status clears.
- [ ] Check obstacle steering, collisions, frame rate and memory use on the target Dell.

## Definition of done

The route-graph source and patrol-vehicle integration are committed. Sprint 21 is not accepted as geographically accurate or engine-verified until the local checks pass and the actual Greater Durban road geometry is extracted, validated and licensed for the intended use.
