# Project Mzansi – Known Issues and Unverified Work

This file keeps unfinished and untested work visible. Do not remove an item until it has been fixed and retested.

## Critical – local project validation

- The project loads and runs in Godot 4.7.2 on the target Dell. The first delivery, saving, loading, walking and driving passed an automated check, but a full hands-on play-test is still needed.
- The browser demo ran at about 30 frames per second at 1280 x 720 on the target Dell. It has no sound and no touch controls.
- No Windows export has been created.
- Sprint 19–21 police response has not been tested in Godot; officer and vehicle movement, obstacle avoidance, line of sight, compliance, arrest, search reacquisition, route following and cleanup are unverified.
- Sprint 21's Greater Durban road graph is a hand-authored provisional game-space network. It is not based on exported municipal road geometry and must not be treated as an accurate Durban map.
- Sprint 22 has confirmed the public eThekwini Roads layer and added a paginated GeoJSON extraction script, but the full selected-area dataset has not yet been downloaded or map-validated. The selected filters cover an initial 3,424 road features, not necessarily every required connecting road.
- Sprint 23 adds a GeoJSON-to-game-graph converter, but it has not yet been run against the full dataset. Its vertex snapping does not detect every geometric crossing; bridge/overpass joins and disconnected components require map QA. The provisional Sprint 21 graph remains active.
- Sprint 24 adds automated GeoJSON validation and an SVG overview preview, but neither has yet been run against the full selected-area extraction. Live service sampling confirms LineString and MultiLineString responses; complete data and visual QA are still pending.
- Sprint 25 adds a Godot runtime loader for the Sprint 23 graph format with automatic fallback to the provisional network. The generated graph has not been created or loaded in Godot; calibration and engine validation remain pending.
- Sprint 26 adds a read-only graph topology QA tool for components, isolated/dangling nodes, duplicate/invalid edges and long segments. It has not been run on a real calibrated Greater Durban graph; its warnings require map interpretation and do not prove roads are missing.
- Sprint 27 adds an extraction audit for per-area files, overlapping/missing OBJECTIDs and merged-file integrity. It has not been run because the full source download remains pending. The current downloader merges by OBJECTID, so records without OBJECTIDs may be omitted; the audit flags this rather than silently claiming completeness.
- Sprint 28 adds a seven-landmark P1 control-point CSV and validator. Latitude/longitude fields are intentionally blank until authoritative GIS review; the tool exports only rows with valid coordinates, a source URL and an explicit verified status. No landmark pins or building footprints have yet been approved.
- Sprint 20 uses simple obstacle-aware steering. Sprint 21 adds a provisional waypoint graph for the patrol vehicle only; officers still use direct steering. Full road-network navigation, geographic accuracy and a navigation mesh are not yet validated.

## Geography and environment

- The first CBD block is a fictionalised low-poly prototype with placeholder dimensions and placements.
- Municipal road geometry has not yet been exported and validated for the playable block.
- The four agreed Greater Durban regions have a provisional connected-world blockout; road geometry, scale, terrain, landmarks and travel connections still need geographic and in-engine validation.
- Commercial reuse permissions for municipal GIS-derived data require confirmation before incorporation.

- Sprint 31 adds a road/river 2D intersection screening tool and blank bridge registry, but it has not been run against full downloaded datasets. Any output will be an unverified candidate only; no crossing is automatically classified as a bridge. Elevation, grade separation, culverts, fords, bridge dimensions and real-world structure verification remain outstanding.

## Gameplay

- The Durban lead now has an original low-poly placeholder body and identity resource; final character artwork, clothing detail, animation, voice and biography are not complete.
- Camera collision, slopes, stairs and varied terrain are not implemented.
- Vehicle handling is a basic prototype; wheels, suspension, sound, damage, ownership and customisation are not implemented.
- Pedestrians use simple waypoint loops; they do not yet avoid one another or react to the wider world.
- Dialogue is a temporary one-line interaction, not a full conversation system.
- The first mission is a simple parcel delivery; the R reward and inventory flow are untested.
- The pause overlay, save/load and story choice have not been tested.

## Long-term game scope

- The three-protagonist framework and six-level wanted/evidence logic now have early code prototypes. Full playable character switching, independent character routines, automatic witness/CCTV detection, visible police characters and vehicles, road-aware pursuit AI, tested arrest gameplay, heat decay, full economy, businesses, property, broader activities and detailed Greater Durban regions remain unfinished.

## Test ownership and exit

The first complete local test is deferred to Sprint 12 by Product Owner direction. Record the exact Godot version, PC configuration, test date, failures, fixes and retest results in the integration test record. Do not call the prototype playable until the acceptance checks pass.

- Sprint 29 adds an ESRI ASCII Grid terrain tiler and a Godot heightfield mesh/collision loader. No SRTM raster has yet been downloaded or processed; no terrain has been loaded in Godot. The current flat/provisional world remains unchanged. Converter and loader are untested in the target engine/runtime.

- Sprint 30 adds an eThekwini hydrology downloader, river-line coordinate converter and Godot ribbon renderer. The municipal source layers have been identified but the full data has not been downloaded, mapped or aligned. The live world has no new water surfaces, shoreline, bridges or water physics. Code remains untested in Godot.

- Sprint 32 adds a human-review CSV and verified-only crossing GeoJSON exporter. It has not been run against actual candidate data. Evidence URLs and reviewer declarations are recorded but not independently authenticated; verified output is a point register, not surveyed bridge geometry. No bridge dimensions or Godot structures are generated.


- Sprint 33 adds a verified-crossing placement-manifest generator. It has not been run against real verified crossings because Sprint 22/30 extraction and Sprint 32 review are still pending. Its local equirectangular X/Z anchors are preparation coordinates only and require calibration against the final road/terrain origin and scale. It creates no bridge meshes, collision, road snapping or live-world changes; missing dimensions remain null.


- Sprint 34 adds an isolated procedural straight-bridge blockout script using built-in Godot box meshes and optional collision. It is not attached to any scene, has not been tested in Godot, and has not generated a real Durban bridge. Dimensions default to zero and must be supplied explicitly; support count/depth are blockout parameters, not engineering guidance. Bearing, elevation, span, bank geometry and road approaches still require verified data and calibration.


- Sprint 35 adds an isolated bridge-road approach generator with explicit dimensions and elevations. It has not been run in Godot or connected to the bridge blockout, road graph or live world. The configured grade threshold is a prototype rejection guard, not an engineering or accessibility standard. Real road snapping, terrain conformity, curved approaches and verified elevations remain outstanding.


- Sprint 36 adds a read-only bridge/road approach terrain-contact QA component. It requires manually supplied probe positions, expected heights and a terrain collision mask. It has not been tested in Godot or run against real terrain. It does not snap, deform or repair geometry; probe accuracy depends on the supplied calibration and collision-layer setup.


- Sprint 37 unifies the road-graph and crossing-placement projection formula and adds read-only proximity QA. The validator has not been run because the full road graph and verified crossing placement manifest are not yet generated. Nearby graph nodes are candidates only; no road-to-bridge links are automatically created. Common origin/scale calibration and map review remain essential.


- Sprint 38 adds an empty explicit road/bridge connection registry and a read-only validator. No real crossing records are present. The registry requires common calibration, verified crossing IDs, existing road graph node IDs, measured bridge/approach dimensions, source evidence, explicit human approval and a passing terrain alignment review. It has not been populated or validated against real Greater Durban data. No road edges or scene geometry are generated.


- Sprint 39 replaces the route search's repeated full-node scan with a binary min-heap Dijkstra implementation and adds detailed route results plus bounded position snapping. The code has not been tested in Godot. The fallback graph remains illustrative, and no full calibrated Greater Durban GIS graph exists yet. Routing currently treats roads as bidirectional and does not account for turn restrictions, one-way streets, traffic, closures, speed limits or travel time. Route cost is graph cost units only.

- Sprint 40 improves the police patrol vehicle's route following with bounded route snapping, periodic destination updates, acceleration/braking, turn/waypoint speed reduction, waypoint overshoot prevention and stopping on route failure. It remains a kinematic placeholder and has not been tested in Godot. The provisional road graph remains geographically unverified. Taxi/bus and general traffic vehicles are not connected to this routing system yet.

- Sprint 41 replaces the single taxi's short CBD loop with a graph-routed CBD–Cato Manor–CBD–KwaMashu–CBD–Umlazi service prototype. Named stop markers, a short dwell, route status and abstract passenger counts are included. It remains one kinematic placeholder; passenger boarding animations, fleet simulation, timetables, traffic rules and real taxi-rank coordinates are not implemented. The routes and stops use provisional game-space positions, and the code has not been tested in Godot.

- Sprint 42 adds three low-poly ambient cars that follow road-graph routes between the CBD and Cato Manor, KwaMashu and Umlazi. They reverse along each route and have no rigid-body physics, lane offsets, collision avoidance, traffic signals, vehicle spacing or realistic congestion. Routes still depend on the provisional or unverified generated road graph; the new scripts have not been tested in Godot.


- Sprint 43 adds same-direction proximity-based spacing, smoothed acceleration/braking and lower speeds for sharper upcoming turns. Two lightweight cars now spawn on each of the three provisional corridors. The system has no collision bodies, obstacle/pedestrian detection, signals, lane discipline, junction priority, overtaking or realistic congestion. Spacing is based on world-space proximity and heading, not lane/road-segment identity. Godot and target-hardware tests remain outstanding.
