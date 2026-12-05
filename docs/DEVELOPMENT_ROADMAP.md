# Project Mzansi – Development Roadmap

**Document version:** 2.3  
**Status:** Build-ahead approved; prototype work is committed through Sprint 45, including the first vehicle, connected Greater Durban framework, road navigation, taxis, ambient traffic, pedestrian-aware traffic and traffic-light-aware vehicles. Sprint 12 remains deferred for integration, testing and fixes; all untested features remain unverified.  
**Sprint duration:** One week is a planning assumption, not a fixed promise.

## Delivery approach

The Product Owner has approved building the planned prototype systems before the first full local play-test. Every feature remains **implemented but unverified** until it is run in Godot. Sprint 12 is the dedicated integration, bug-fix, performance and acceptance phase.

The [Master Game Features Register](MASTER_GAME_FEATURES_REGISTER.md) remains the product checklist. A planned feature is not a completed feature, and an untested code scaffold is not a verified working feature.

## Sprint 0 – Foundation

- [x] Establish private GitHub repository and working rules.
- [x] Record target PC specifications and free-tool direction.
- [x] Establish the project overview, architecture and feature register.
- [x] Confirm Greater Durban as the first world: CBD/beachfront, Cato Manor, KwaMashu and Umlazi.
- [x] Establish geographical master plan, road atlas and landmark/business atlas.
- [x] Record the long-term three-protagonist, character-switching and wanted-system requirements.
- [ ] Complete municipal GIS extraction, geographic validation and commercial-use review.

**Exit note:** The planning foundation is documented. Actual Godot installation and municipal GIS extraction are still to be verified.

## Sprint 1 – Game foundation

**Status:** Project scaffold committed; local Godot validation pending.

- [x] Godot project configuration and Compatibility renderer.
- [x] Main scene and startup script.
- [x] Keyboard input actions and ignore rules.
- [ ] Open and run on the target Dell; record the exact Godot version and any errors.

See [Sprint 1 – Game Foundation](SPRINT_1_GAME_FOUNDATION.md).

## Sprint 2 – First playable character

**Status:** Player controller, temporary capsule, camera and movement code committed; local validation pending.

- [x] Walking, running, jumping and gravity.
- [x] Third-person spring-arm camera and mouse-look.
- [x] Temporary player collision and visual.
- [ ] Validate movement, camera and collision in Godot.

See [Sprint 2 – Player Movement](SPRINT_2_PLAYER_MOVEMENT.md).

## Sprint 3 – First Durban environment

**Status:** Lightweight CBD-inspired block committed; local and geographic validation pending.

- [x] Crossing roads and pavements with collision.
- [x] Eight placeholder building masses and simple windows.
- [x] Road markings and street lamps.
- [x] Integrated into the main scene.
- [ ] Validate performance and player movement through the block.
- [ ] Replace placeholder dimensions/positions with a GIS-reviewed layout before claiming geographic accuracy.

See [Sprint 3 – Durban CBD Environment](SPRINT_3_DURBAN_CBD_ENVIRONMENT.md).

## Sprint 4 – First vehicle

**Status:** Basic low-poly vehicle, entry/exit, driving controls and camera committed; physics tests pending.

- [x] Vehicle placeholder and collision.
- [x] Proximity-based entry and exit.
- [x] Acceleration, reverse, steering and braking.
- [x] Third-person driving camera.
- [ ] Validate handling, collision and player/camera restoration.

See [Sprint 4 – First Vehicle](SPRINT_4_FIRST_VEHICLE.md).

## Sprint 5 – Living world

**Status:** Three placeholder pedestrians with waypoint movement committed; validation pending.

- [x] Small pedestrian population.
- [x] Lightweight waypoint walking.
- [ ] Validate routes, collisions and performance.
- [ ] Add traffic/public transport only if hardware performance allows.

See [Sprint 5 – Living World](SPRINT_5_LIVING_WORLD.md).

## Sprint 6 – Interaction and dialogue

**Status:** Proximity interaction and timed dialogue HUD committed; validation pending.

- [x] Pedestrian interaction areas.
- [x] Press E to speak to a nearby pedestrian.
- [x] Temporary on-screen dialogue.
- [x] Vehicle entry takes priority when close to the car.
- [ ] Validate interaction ranges and input priority.

See [Sprint 6 – Interaction and Dialogue](SPRINT_6_INTERACTION_DIALOGUE.md).

## Sprint 7 – Mission system

**Status:** First delivery mission, objectives, timer, failure and retry committed; validation pending.

- [x] Pickup and delivery objectives.
- [x] Mission progress and completion.
- [x] Time limit, failure and retry.
- [x] Prototype reward result.
- [ ] Validate all mission paths in Godot.

See [Sprint 7 – Mission System](SPRINT_7_MISSION_SYSTEM.md).

## Sprint 8 – Opening story

**Status:** Opening setup and meaningful two-way choice committed; branch testing pending.

- [x] Original Durban opening situation.
- [x] Choice to help a neighbour first or prioritise delivery.
- [x] Choice changes the mission time limit and reward.
- [ ] Validate both story branches and consequences.

See [Sprint 8 – Opening Story](SPRINT_8_OPENING_STORY.md).

## Sprint 9 – Economy and save/load

**Status:** Offline money, inventory and JSON save/load scaffolds committed; persistence tests pending.

- [x] Money and inventory data.
- [x] Delivery reward connected to the player balance.
- [x] Parcel inventory changes on pickup/delivery.
- [x] Local save/load for money, inventory, mission and story choice.
- [ ] Validate save/load after closing and reopening the game.

See [Sprint 9 – Economy and Save/Load](SPRINT_9_ECONOMY_SAVE_LOAD.md).

## Sprint 10 – Polish and reliability

**Status:** Basic pause/resume overlay committed; further polish and checks pending.

- [x] Pause/resume with Escape.
- [x] Mouse released while paused and recaptured on resume.
- [ ] Improve visuals, animation, audio and accessibility.
- [ ] Profile and fix performance issues during Sprint 12.
- [ ] Add controller support if feasible.

See [Sprint 10 – Polish and Reliability](SPRINT_10_POLISH_RELIABILITY.md).

## Sprint 11 – Demo preparation

**Status:** Player instructions, release checklist and integration plan committed; no export or publication performed.

- [x] Player quick-start guide.
- [x] Demo release checklist.
- [x] Full integration test plan.
- [ ] Prepare Windows export after testing and matching export templates.
- [ ] Review asset licences and credits.
- [ ] Obtain Product Owner approval before any distribution.

See [Sprint 11 – Demo Preparation](SPRINT_11_DEMO_PREPARATION.md).

## Sprint 12 – Full integration, testing and acceptance

**Status:** Planned. This is the deferred test-and-fix sprint approved by the Product Owner.

- [ ] Open the complete project in Godot on the target Dell.
- [ ] Check project import, scenes, scripts, resource paths and input actions.
- [ ] Test player, camera, collision, vehicle, pedestrians and interactions.
- [ ] Test both story choices, mission completion, failure and retry.
- [ ] Test money, inventory, save/load and pause/resume.
- [ ] Fix errors and repeat failed tests.
- [ ] Check performance and memory use on the actual hardware.
- [ ] Review asset rights, credits and release safety.
- [ ] Present a demo candidate for Product Owner acceptance.

See [Sprint 12 – Integration Test Plan](INTEGRATION_TEST_PLAN.md).

## Sprint 13 – Greater Durban connected world framework

**Status:** Procedural connected-region layout committed; local and geographic validation pending.

- [x] Add a reusable Greater Durban world scene and procedural builder.
- [x] Add provisional west, north and south corridor road surfaces from the CBD.
- [x] Add initial low-poly district blocks for Cato Manor, KwaMashu and Umlazi.
- [x] Integrate the regional framework into the main scene.
- [ ] Replace provisional positions and dimensions with GIS-reviewed geography.
- [ ] Validate scene loading, collision, scale and performance during Sprint 12.

See [Sprint 13 – Greater Durban World Framework](SPRINT_13_GREATER_DURBAN_WORLD_FRAMEWORK.md).

## Sprint 14 – Durban GIS road data pipeline

**Status:** Official municipal source and safe ingestion requirements documented; geometry export and CRS validation outstanding.

- [x] Identify the eThekwini Roads feature layer and query endpoint.
- [x] Record available road attributes, formats and pagination limit.
- [x] Record that the layer reports an unknown spatial reference (WKID 0).
- [x] Define a source-preserving extraction and validation workflow.
- [ ] Export the actual road geometry.
- [ ] Confirm coordinate reference system, datum and axis order.
- [ ] Validate known intersections and control points.
- [ ] Convert to documented game coordinates and replace provisional roads.

See [Sprint 14 – Durban GIS Road Data Pipeline](SPRINT_14_GIS_ROAD_DATA_PIPELINE.md).

## Sprint 15 – Greater Durban regional identity and landmark silhouettes

**Status:** Original low-poly landmark silhouettes committed; local Godot and geographic validation pending.

- [x] Add a Durban City Hall-inspired civic silhouette.
- [x] Add a Moses Mabhida Stadium-inspired arch silhouette.
- [x] Add a uShaka Marine World-inspired waterfront complex.
- [x] Add Cato Manor Heritage Centre, Bridge City and Umlazi Mega City regional anchors.
- [x] Add in-world labels and collision for the main landmark masses.
- [ ] Validate scene loading, landmark placement, collision and performance in Godot.
- [ ] Replace provisional positions and dimensions with GIS-reviewed locations and references.

See [Sprint 15 – Greater Durban Regional Identity and Landmarks](SPRINT_15_DURBAN_REGIONAL_IDENTITY_AND_LANDMARKS.md).

## Sprint 16 – Living Greater Durban

**Status:** Six regional pedestrians, three transport-stop markers and one moving minibus-taxi placeholder committed; local Godot validation pending.

- [x] Add two lightweight pedestrians to each of Cato Manor, KwaMashu and Umlazi.
- [x] Give regional pedestrians short local waypoint routes and simple greetings.
- [x] Add a basic taxi/bus stop marker in each outlying region.
- [x] Add one moving minibus-taxi placeholder on a short CBD test route.
- [ ] Validate pedestrian movement, collision, taxi movement and interaction in Godot.
- [ ] Measure frame rate and memory use on the target Dell.
- [ ] Develop time-based routines and proper public-transport behaviour after the world clock and geographic road network are ready.

See [Sprint 16 – Living Greater Durban](SPRINT_16_LIVING_GREATER_DURBAN.md).

## Sprint 17 – Durban protagonist and character framework

**Status:** Durban protagonist profile, original low-poly placeholder, three-lead roster, story unlock foundation, switching restrictions and save-data support committed; local Godot validation pending.

- [x] Add reusable protagonist profile data.
- [x] Establish the Durban lead's approved identity and keep personal biography/name open for creative approval.
- [x] Add an original low-poly placeholder body for the Durban protagonist.
- [x] Register all three planned protagonists, with only Durban unlocked.
- [x] Add story unlock and future character-switch gate methods.
- [x] Add restrictions for pursuit, unresolved wanted state, mission lock and story control.
- [x] Add active protagonist identity to the HUD and roster data to save/load.
- [ ] Validate custom Resource loading, player scene, HUD, Tab response and save/load in Godot.
- [ ] Build separate playable characters and persistent independent character states in a later sprint.

See [Sprint 17 – Durban Protagonist and Character Framework](SPRINT_17_DURBAN_PROTAGONIST_AND_CHARACTER_FRAMEWORK.md).

## Sprint 18 – Police and wanted framework

**Status:** Six-level wanted-state logic, pursuit/search transitions, evidence records, lingering heat, character-switch lock integration, HUD display and save/load support committed; local Godot validation pending.

- [x] Add six-level wanted-state framework and state phases.
- [x] Add incident reporting, pursuit start, loss-of-contact search and renewed-pursuit methods.
- [x] Add level-based placeholder response counts and search durations for game balancing.
- [x] Keep evidence and lingering heat after immediate wanted stars clear.
- [x] Add evidence-based recognition hook for future witness/CCTV/world integrations.
- [x] Block character switching during reported, pursuit and search states.
- [x] Display wanted stars, phase, search countdown and lingering heat on the HUD.
- [x] Include wanted state, evidence and heat in local save/load.
- [ ] Validate the complete state flow, switch restriction and save/load in Godot.
- [ ] Add visible police characters/vehicles, navigation and pursuit AI in later stages.

See [Sprint 18 – Police and Wanted Framework](SPRINT_18_POLICE_AND_WANTED_FRAMEWORK.md).

## Sprint 19 – Visible police response prototype

**Status:** Original low-poly officers, patrol vehicle placeholder, wanted-state response connection, direct pursuit steering, search-state reacquisition and debug-only F6 test trigger committed; local Godot validation pending.

- [x] Add a police response controller to the main game scene.
- [x] Add original low-poly officer placeholders and one patrol vehicle placeholder.
- [x] Spawn visible response when an incident is reported.
- [x] Scale the visible response up to three officers as wanted level rises.
- [x] Add direct-steering officer and patrol-vehicle pursuit prototypes.
- [x] Add a short search grace period and reacquisition near the last-known position.
- [x] Remove response visuals when wanted status clears.
- [x] Add debug-only F6 test incident trigger.
- [ ] Validate scene loading, officer movement, vehicle movement, search/reacquisition and clearing in Godot.
- [ ] Replace direct steering with road-aware navigation and add arrest/interaction behaviour in later stages.

See [Sprint 19 – Visible Police Response](SPRINT_19_VISIBLE_POLICE_RESPONSE.md).

## Sprint 20 – Police navigation and player reactions

**Status:** Obstacle-aware pursuit steering, officer line-of-sight checks, police warnings, G-key compliance and a basic arrest outcome with a fictional in-game fine committed; local Godot validation pending.

- [x] Add lightweight obstacle raycasts for officers and the patrol vehicle.
- [x] Add simple steering adjustments around detected obstacles.
- [x] Add officer line-of-sight checks.
- [x] Warn the player when an officer is close and has a clear view.
- [x] Add G-key compliance when close to responding officers.
- [x] Add a short capture window and automatic arrest resolution if the player does not comply.
- [x] Clear immediate wanted stars after arrest while preserving evidence and lingering heat.
- [x] Apply a fictional R200 in-game fine, limited to available cash.
- [ ] Validate obstacle avoidance, line of sight, compliance, arrest, save/load and performance in Godot.
- [ ] Build full road-network navigation only after the Greater Durban road graph is validated.

See [Sprint 20 – Police Navigation and Player Reactions](SPRINT_20_POLICE_NAVIGATION_AND_PLAYER_REACTIONS.md).

## Sprint 21 – Police road-network navigation

**Status:** Provisional Greater Durban waypoint graph, nearest-node lookup, Dijkstra route solver and patrol-vehicle waypoint following committed; local Godot and geographic validation pending.

- [x] Add a bidirectional waypoint graph for the provisional CBD, Cato Manor, KwaMashu and Umlazi corridor layout.
- [x] Add nearest-road-node lookup.
- [x] Add a shortest-route solver using segment distance.
- [x] Register the road graph as a project autoload.
- [x] Connect the police patrol vehicle to route-based waypoint following.
- [x] Recalculate the patrol route periodically as the player moves.
- [ ] Validate the graph and route-following behaviour in Godot.
- [ ] Extract and validate actual Greater Durban road geometry, coordinate system and licensing before replacing provisional nodes.
- [ ] Add full CBD street grid, one-way roads, junction rules, traffic and road hierarchy in later stages.

See [Sprint 21 – Police Road-Network Navigation](SPRINT_21_POLICE_ROAD_NETWORK_NAVIGATION.md).

## Sprint 22 – Greater Durban GIS road import and validation

**Status:** Official eThekwini Roads layer inspected; four area filters return 3,424 road features; repeatable paginated GeoJSON extraction tool committed. Full dataset download and spatial QA remain pending.

- [x] Inspect official Roads layer metadata, geometry type, fields and query capabilities.
- [x] Confirm source service has 31,273 road features and supports paginated GeoJSON queries.
- [x] Count selected road features: CBD/Point 227; Cato Manor 279; KwaMashu/Bridge City 782; Umlazi 2,136.
- [x] Inspect sample actual road geometry and attributes.
- [x] Add standard-library extraction tool requesting WGS 84 output.
- [ ] Run extraction and save the full selected-area GeoJSON dataset.
- [ ] Inspect map alignment, duplicates, missing roads and connectivity.
- [ ] Convert validated road geometry to game-space coordinates and build the replacement routable graph.

See [Sprint 22 – Greater Durban GIS Road Import and Validation](SPRINT_22_GREATER_DURBAN_GIS_ROAD_IMPORT_AND_VALIDATION.md).

## Sprint 23 – Greater Durban road graph conversion

**Status:** Standard-library GeoJSON-to-game-graph converter committed. Actual dataset conversion, map QA, geographic calibration and Godot integration remain pending.

- [x] Add a repeatable converter for LineString and MultiLineString road geometry.
- [x] Require a reviewed WGS84 origin and document local game-space scale.
- [x] Add configurable vertex snapping, duplicate-edge handling and road-name/source-ID preservation.
- [x] Produce QA counts for connected components, isolated nodes and node degree.
- [ ] Run Sprint 22 extraction and generate the full selected-area graph.
- [ ] Review geometry, regional coverage, junctions, false joins and grade-separated crossings on a map.
- [ ] Calibrate origin/scale against known landmarks and the world blockout.
- [ ] Load the reviewed graph in Godot and migrate police/vehicle route consumers.

See [Sprint 23 – Greater Durban Road Graph Conversion](SPRINT_23_GREATER_DURBAN_ROAD_GRAPH_CONVERSION.md).

## Sprint 24 – Generate and inspect Greater Durban road data

**Status:** Automated GeoJSON validation and SVG overview-map tools committed. Full extraction, QA execution and map review remain pending.

- [x] Recheck the live eThekwini query endpoint and confirm LineString/MultiLineString GeoJSON responses.
- [x] Add a standard-library validator for feature counts, geometry, IDs, coordinate ranges and source-length diagnostics.
- [x] Add an SVG overview-map generator for visual inspection.
- [ ] Run the full Sprint 22 extraction and validate the resulting dataset.
- [ ] Inspect the SVG for regional coverage, missing corridors and suspicious alignment.
- [ ] Review junctions, bridges, overpasses and disconnected components on a map.
- [ ] Calibrate a verified WGS84 origin and scale before using the Sprint 23 graph converter.

See [Sprint 24 – Generate and Inspect Greater Durban Road Data](SPRINT_24_GENERATE_AND_INSPECT_GREATER_DURBAN_ROAD_DATA.md).

## Sprint 25 – GIS graph calibration and Godot integration

**Status:** Runtime loader and fallback protection committed. The real municipal graph is not yet generated or calibrated.

- [x] Add a generated-graph loader to the DurbanRoadNetwork autoload.
- [x] Validate graph format and basic node/edge structure before activation.
- [x] Preserve the Sprint 21 provisional graph as an automatic fallback.
- [x] Keep the existing route API stable for police vehicle consumers.
- [ ] Extract and visually inspect the full road dataset.
- [ ] Confirm a real-world origin and game-space scale using mapped control points.
- [ ] Generate the reviewed graph JSON and test loading/routing in Godot.

See [Sprint 25 – GIS Graph Calibration and Godot Integration](SPRINT_25_GIS_GRAPH_CALIBRATION_AND_GODOT_INTEGRATION.md).

## Sprint 26 – Greater Durban road connectivity QA

**Status:** Standard-library topology checker and review procedure committed. Actual graph QA is pending full GIS extraction and calibration.

- [x] Add graph structure checks for malformed nodes and invalid edges.
- [x] Report duplicate edges, connected components and component bounds.
- [x] Report isolated nodes, degree-one endpoints and degree distribution.
- [x] Report edge-length statistics and configurable long-edge warnings.
- [x] Keep source graph read-only; do not auto-join or delete roads.
- [ ] Run the full extraction and validate the source GeoJSON.
- [ ] Generate a calibrated graph and run connectivity QA.
- [ ] Inspect component locations, missing corridors, false joins and long segments against the road map.
- [ ] Test reviewed graph routing in Godot before changing the provisional runtime network.

See [Sprint 26 – Greater Durban Road Connectivity QA](SPRINT_26_GREATER_DURBAN_ROAD_CONNECTIVITY_QA.md).

## Sprint 27 – Greater Durban extraction audit and road-data readiness

**Status:** Extraction-integrity audit committed. Full source extraction and audit execution remain pending.

- [x] Audit all four area files and the merged GeoJSON.
- [x] Report duplicate and overlapping OBJECTIDs between area filters.
- [x] Detect source records without OBJECTIDs that may be omitted by the current merge.
- [x] Compare the union of area OBJECTIDs with the merged file.
- [x] Report road names, suburb/district coverage, geometry types and WGS84 bounds.
- [ ] Run the full municipal download and extraction audit.
- [ ] Resolve any missing records, overlaps or invalid geometries.
- [ ] Review four-region map coverage and inter-region arterial links.
- [ ] Generate and validate the calibrated graph only after map review.

See [Sprint 27 – Greater Durban Extraction Audit](SPRINT_27_GREATER_DURBAN_EXTRACTION_AUDIT.md).

## Sprint 28 – Greater Durban landmark control points

**Status:** Seven P1 landmark control-point register and coordinate validator committed. All coordinates remain pending GIS verification.

- [x] Register seven P1 landmarks across the four agreed Greater Durban regions.
- [x] Record existing address references without treating them as precise pins.
- [x] Add coordinate, source URL, region, duplicate and coverage validation.
- [x] Export verified points only to GeoJSON; pending or unverified points are excluded.
- [ ] Obtain and review authoritative WGS84 pins for all seven landmarks.
- [ ] Run the validator and confirm all four regions have verified anchors.
- [ ] Compare landmark pins with extracted roads and the world blockout before placement.

See [Sprint 28 – Greater Durban Landmark Control Points](SPRINT_28_GREATER_DURBAN_LANDMARK_CONTROL_POINTS.md).

## Sprint 29 – Greater Durban terrain and elevation foundation

**Status:** ESRI ASCII Grid-to-tile converter and Godot heightfield tile loader committed. Real elevation download, reprojection, conversion, map review and Godot validation remain pending.

- [x] Select a free global elevation-data baseline and record its resolution/datum constraints.
- [x] Add a standard-library converter that tiles a reviewed projected elevation grid.
- [x] Require explicit EPSG:32736 input CRS and reviewed UTM origin; do not guess coordinates.
- [x] Add NODATA handling, elevation range and slope diagnostics, and a tile manifest.
- [x] Add a Godot heightfield mesh loader with optional collision, not yet connected to the live world.
- [ ] Obtain and process real SRTM coverage for the full Greater Durban study area.
- [ ] Review coastline, hills, valleys, rivers and all four regional transitions.
- [ ] Align terrain against verified road and landmark control points.
- [ ] Test terrain mesh, collision, seams and performance in Godot on the target Dell.

See [Sprint 29 – Greater Durban Terrain and Elevation](SPRINT_29_GREATER_DURBAN_TERRAIN_AND_ELEVATION.md).

## Sprint 30 – Greater Durban rivers, coast and water foundation

**Status:** Official eThekwini hydrology layers identified; source downloader, coordinate converter and Godot river-ribbon renderer committed. Actual source extraction, map review, alignment and Godot validation remain pending.

- [x] Identify municipal Rivers, Coastal Zone and Coastal Erosion Line reference layers.
- [x] Add a paginated source downloader with WGS84 GeoJSON output and metadata.
- [x] Add a river centreline converter requiring the reviewed shared game origin and scale.
- [x] Add a lightweight Godot ribbon renderer with optional collision disabled by default.
- [ ] Download and inspect source features and metadata.
- [ ] Review river routes, coastline references and crossings in all four Greater Durban regions.
- [ ] Align water, roads, terrain and landmark control points.
- [ ] Build reviewed water surfaces, banks and bridge structures in later integration work.
- [ ] Test geometry, seams, collision and performance in Godot on the target Dell.

See [Sprint 30 – Greater Durban Water and Coast](SPRINT_30_GREATER_DURBAN_WATER_AND_COAST.md).

## Next planned build stages

The next geographical stages depend on real source-data processing rather than adding more placeholder map systems:

- Complete road extraction and connectivity QA using actual Greater Durban road data.
- Verify the seven P1 landmark control points and align them with terrain and roads.
- Build the first terrain-backed regional blockout, keeping CBD/Point, Cato Manor, KwaMashu and Umlazi connected.
- Only after those checks, replace provisional road routing and terrain placeholders in the live world.

Sprint 12 remains the deferred integration and acceptance gate. Build-ahead does not mean untested systems are considered working.

## Long-term systems after the first vertical slice

These are documented requirements for later development, not included in the current small prototype:

- Complete the three-protagonist cast and regional story arcs.
- Add free, story-locked and story-directed character switching.
- Give inactive protagonists independent routines and current activities.
- Prevent switching away during an unresolved wanted state or active pursuit.
- Build the evidence-aware wanted, heat, search, escape and escalating police-response systems.
- Add vehicle ownership/customisation, a richer economy, broader activities and deeper world simulation.

See [Character Switching and Wanted System](CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md) and the [Master Game Features Register](MASTER_GAME_FEATURES_REGISTER.md).

## Greater Durban expansion

The first prototype block is only a technology test. Sprint 13 now adds a provisional connected layout for all four regions. The full agreed Greater Durban world must still be geographically validated and expanded in this order:

1. Durban CBD and beachfront foundation.
2. Cato Manor / Umkhumbane and western connections.
3. KwaMashu and northern connections.
4. Umlazi and southern connections.
5. Integrate and validate all four as one connected Greater Durban world.

The current CBD block and Sprint 13 district/corridor layout are fictionalised prototypes with placeholder dimensions and positions. Do not treat them as accurate maps of Durban until GIS review is complete.

## Release control

No public upload, distribution or announcement without explicit Product Owner approval. No paid tools, subscriptions or asset purchases without explicit approval.


## Sprint 31 – Greater Durban river crossings and bridge foundation

**Status:** GIS-first road/river intersection screening tool and unverified candidate/bridge registry templates committed. Full source extraction, screening execution and manual bridge verification remain pending.

- [x] Add LineString/MultiLineString road and river segment intersection screening.
- [x] Preserve source road/river identifiers, names and regional attributes.
- [x] Add spatial-grid filtering and same-pair candidate deduplication.
- [x] Separate unverified geometric candidates from the blank verified bridge registry.
- [x] Record projection and grade-separation limitations; do not auto-classify crossings as bridges.
- [ ] Download and audit the full road and river datasets.
- [ ] Run screening using a reviewed WGS84 origin.
- [ ] Manually verify crossings and classify bridges, culverts, fords or other structures from reliable evidence.
- [ ] Build only verified crossing structures into the game world in a later sprint.

See [Sprint 31 – Greater Durban River Crossings and Bridge Foundation](SPRINT_31_GREATER_DURBAN_RIVER_CROSSINGS_AND_BRIDGES.md).


## Sprint 32 – Greater Durban crossing verification system

**Status:** Human-review template, controlled crossing classification, evidence validation and verified-only GeoJSON export committed. No candidate has been reviewed or approved yet.

- [x] Generate a review template from Sprint 31 candidate records without overwriting an existing review.
- [x] Support bridge, culvert, ford, tunnel, causeway, other crossing and not-a-crossing classifications.
- [x] Require evidence method, evidence URL, access date and reviewer for verified records.
- [x] Protect source IDs, road/river names and candidate coordinates from accidental edits.
- [x] Export only valid records explicitly marked verified.
- [x] Report rejected, pending and invalid records separately.
- [ ] Run the workflow against actual Greater Durban road/river candidates.
- [ ] Complete human verification for priority crossings in CBD/Point, Cato Manor, KwaMashu and Umlazi.
- [ ] Approve verified crossing records for later game geometry preparation.

See [Sprint 32 – Greater Durban Crossing Verification](SPRINT_32_GREATER_DURBAN_CROSSING_VERIFICATION.md).


## Sprint 33 – Greater Durban crossing game-geometry preparation

**Status:** Verified-crossing placement manifest generator committed. No actual verified dataset has been processed and no geometry has been created in Godot.

- [x] Read only the Sprint 32 verified-crossings GeoJSON.
- [x] Require a reviewed WGS84 origin and explicit shared game-units-per-metre scale.
- [x] Convert verified point locations to local game X/Z anchors.
- [x] Carry through road/river IDs, evidence references, crossing type and connection IDs.
- [x] Preserve missing span, deck width, deck elevation and water clearance as null; infer no measurements.
- [x] Exclude unverified, malformed, duplicate-ID and unsupported records.
- [ ] Run after the full road/river extraction and human verification are complete.
- [ ] Calibrate anchors against the final road graph and terrain.
- [ ] Build and test actual crossing structures in Godot only after dimensions and connections are validated.

See [Sprint 33 – Greater Durban Crossing Game-Geometry Preparation](SPRINT_33_GREATER_DURBAN_CROSSING_GAME_GEOMETRY_PREPARATION.md).


## Sprint 34 – Greater Durban bridge structure generation framework

**Status:** Reusable procedural straight-bridge blockout component committed. Not attached to the live world and not yet tested in Godot.

- [x] Create a low-poly deck, configurable supports and optional side railings from built-in Godot meshes.
- [x] Provide optional box collision for generated parts.
- [x] Require explicit positive deck and support dimensions; unconfigured defaults generate nothing.
- [x] Keep generation opt-in and support regeneration without duplicate parts.
- [ ] Test in an isolated Godot scene on the target Dell.
- [ ] Supply only dimensions, orientation and elevations supported by reviewed crossing evidence and final GIS calibration.
- [ ] Add bridge approaches, terrain conformity and real-world structure detail only after validation.

See [Sprint 34 – Greater Durban Bridge Structure Generation](SPRINT_34_GREATER_DURBAN_BRIDGE_STRUCTURE_GENERATION.md).


## Sprint 35 – Greater Durban bridge approaches and road integration

**Status:** Isolated bridge-approach wedge generator committed. Not connected to the live world and not tested in Godot.

- [x] Generate left and right road approach wedges meeting the configured bridge deck top.
- [x] Accept explicit outer road elevations, approach length and road width.
- [x] Optionally create static collision from the approach meshes.
- [x] Reject invalid dimensions and approaches exceeding the configured prototype grade limit.
- [ ] Test mesh alignment, normals, collision and grade rejection in an isolated Godot scene.
- [ ] Calibrate road bearings, elevations, widths and lengths from verified crossing/road data.
- [ ] Connect to the road graph only after GIS extraction and geometry QA.

See [Sprint 35 – Greater Durban Bridge Approaches and Road Integration](SPRINT_35_GREATER_DURBAN_BRIDGE_APPROACHES_AND_ROAD_INTEGRATION.md).


## Sprint 36 – Greater Durban bridge connection and terrain alignment QA

**Status:** Read-only terrain-contact QA component committed. Not connected to the live world and not tested in Godot.

- [x] Add configurable terrain collision probes at manually supplied road/approach sample points.
- [x] Compare terrain hit heights with explicit expected road-surface heights.
- [x] Report missing hits, height differences and pass/review status.
- [x] Keep the tool read-only; it does not deform terrain or move road geometry.
- [ ] Test collision-layer filtering and probe results in an isolated Godot scene.
- [ ] Run against calibrated, reviewed terrain and bridge/road geometry.

See [Sprint 36 – Greater Durban Bridge Terrain Alignment QA](SPRINT_36_GREATER_DURBAN_BRIDGE_TERRAIN_ALIGNMENT.md).


## Sprint 37 – Greater Durban road and bridge integration framework

**Status:** Shared coordinate projection unified and read-only integration QA tool committed. No real datasets processed; no live-world changes.

- [x] Use the same spherical-radius local projection in road graph and crossing placement generation.
- [x] Require matching reviewed origin, game scale and coordinate method.
- [x] Find nearest candidate road graph nodes for each verified crossing anchor.
- [x] Report declared connection IDs and missing core bridge measurements.
- [x] Keep the process read-only; never auto-connect, snap or generate geometry.
- [ ] Run against the full extracted road graph and verified crossing placements.
- [ ] Review candidate nodes on maps and approve explicit connections.

See [Sprint 37 – Greater Durban Road and Bridge Integration](SPRINT_37_GREATER_DURBAN_ROAD_BRIDGE_INTEGRATION.md).


## Sprint 38 – Greater Durban explicit road and bridge connection registry

**Status:** Empty registry schema and read-only validator committed. No actual Durban connection records have been approved or added.

- [x] Add an empty connection registry without invented crossing IDs or coordinates.
- [x] Require common reviewed origin, scale and coordinate method.
- [x] Validate crossing IDs against verified crossing placements.
- [x] Validate explicit start/end road node IDs against the generated road graph.
- [x] Require source evidence, human approval, measured geometry and passing terrain-alignment review.
- [x] Keep validation read-only; do not create graph edges or scene geometry.
- [ ] Populate records only after actual GIS data and crossing evidence have been reviewed.
- [ ] Run registry validation against generated data and review the QA report.

See [Sprint 38 – Greater Durban Explicit Road and Bridge Connection Registry](SPRINT_38_GREATER_DURBAN_CONNECTION_REGISTRY.md).


## Sprint 39 – Greater Durban road network route planning

**Status:** Runtime route API and binary-heap Dijkstra search committed. Godot testing and real GIS graph validation remain outstanding.

- [x] Replace repeated full-node scans with binary min-heap shortest-path search.
- [x] Add exact road-node route requests.
- [x] Add position-based routes with configurable maximum snap distance.
- [x] Return route success/failure, reason, ordered node IDs, world path, graph cost and snap distances.
- [x] Preserve the existing `get_route(start_position, destination_position)` interface.
- [ ] Test route success and failure cases in Godot.
- [ ] Generate, calibrate and map-review the actual Greater Durban road graph.
- [ ] Add one-way streets, turn restrictions, road classes, traffic and travel-time costs in later navigation work.

See [Sprint 39 – Greater Durban Road Network Route Planning](SPRINT_39_GREATER_DURBAN_ROAD_ROUTE_PLANNING.md).


## Sprint 40 – Police vehicle road-route following

**Status:** Pursuit vehicle route-following improvements committed; Godot testing and geographic road validation remain outstanding.

- [x] Use detailed route success/failure results and a bounded 65-unit road-node snap.
- [x] Recalculate the moving player's route periodically.
- [x] Add acceleration, braking and reduced speed for tight turns and waypoint approaches.
- [x] Prevent waypoint overshoot and smooth heading changes.
- [x] Stop when no valid route is available and clear speed on wanted-state reset.
- [ ] Validate pursuit driving, obstacle steering and performance in Godot.
- [ ] Replace provisional geography with the reviewed Greater Durban road graph.
- [ ] Connect taxi/bus and general traffic vehicles to the road network in later work.

See [Sprint 40 – Police Vehicle Road-Route Following](SPRINT_40_POLICE_VEHICLE_ROUTE_FOLLOWING.md).


## Sprint 41 – Greater Durban minibus taxi route service

**Status:** One route-based minibus taxi prototype committed. Godot runtime and real-world geography validation remain outstanding.

- [x] Replace the short CBD shuttle with a repeating CBD–Cato Manor–CBD–KwaMashu–CBD–Umlazi service pattern.
- [x] Request every leg from the shared road graph and use bounded route snapping.
- [x] Follow road waypoints and retry after route failures instead of driving directly to a destination.
- [x] Add named taxi/bus stop markers in all four core areas.
- [x] Add stop dwell, overhead route status and abstract passenger counting.
- [ ] Validate the complete route cycle, stop behaviour and failure/retry behaviour in Godot.
- [ ] Replace provisional stop positions with geographically reviewed taxi ranks/stops after GIS calibration.
- [ ] Add multiple vehicles, passenger AI, fares, timetables, traffic rules and realistic vehicle physics in later work.

See [Sprint 41 – Greater Durban Minibus Taxi Route Service](SPRINT_41_GREATER_DURBAN_MINIBUS_TAXI_ROUTE_SERVICE.md).


## Sprint 42 – Greater Durban ambient road traffic

**Status:** Three lightweight road-graph traffic car prototypes committed. Godot, collision and performance validation remain outstanding.

- [x] Add a reusable low-poly ambient car route follower.
- [x] Add one route-following car for each CBD–Cato Manor, CBD–KwaMashu and CBD–Umlazi corridor.
- [x] Use the shared road graph, bounded route snapping and no off-road fallback.
- [x] Spawn vehicles partway along separate corridors and reverse them at route endpoints.
- [ ] Validate movement, route completion and failure behaviour in Godot.
- [ ] Test vehicle interactions and performance on the target Dell.
- [ ] Add lane discipline, traffic lights, junction priority, vehicle spacing and collision avoidance in later work.

See [Sprint 42 – Greater Durban Ambient Road Traffic](SPRINT_42_GREATER_DURBAN_AMBIENT_ROAD_TRAFFIC.md).


## Sprint 43 – Greater Durban traffic behaviour and road safety

**Status:** Lightweight vehicle-spacing and turn-speed behaviour committed. Godot and target-hardware validation remain outstanding.

- [x] Register active ambient traffic vehicles and clean up registrations when they leave the scene.
- [x] Add same-direction proximity checks so a vehicle slows when another vehicle is directly ahead on the same corridor.
- [x] Smooth acceleration and braking rather than changing speed instantly.
- [x] Reduce speed for sharper upcoming route turns.
- [x] Increase ambient traffic to two low-cost vehicles per CBD–Cato Manor, CBD–KwaMashu and CBD–Umlazi corridor.
- [ ] Validate following gaps, turning, endpoint reversals and route failures in Godot.
- [ ] Check that vehicles do not overlap or become stuck during repeated route cycles.
- [ ] Profile traffic performance on the target Dell.
- [ ] Add collision-aware obstacle response, lane offsets, junction priority and signals only after road geometry and traffic rules are available.

**Limitations:** This is a small visual traffic prototype. It does not implement collision physics, pedestrian detection, traffic lights, stop signs, lane discipline, overtaking, traffic congestion, road rules or real vehicle handling. Vehicle spacing only considers other ambient vehicles travelling broadly in the same direction and close to the same route line. Routes remain dependent on the provisional or unverified road graph.

See [Sprint 43 – Greater Durban Traffic Behaviour and Road Safety](SPRINT_43_GREATER_DURBAN_TRAFFIC_BEHAVIOUR_AND_ROAD_SAFETY.md).


## Sprint 44 – Greater Durban pedestrian-aware traffic

**Status:** Lightweight pedestrian proximity slowdown committed. Godot behaviour, stopping distance and target-hardware validation remain outstanding.

- [x] Detect pedestrians registered in the shared `pedestrians` group.
- [x] Reduce ambient vehicle speed when a pedestrian is ahead and close to the vehicle's route line.
- [x] Blend braking through the existing acceleration-rate limit rather than stopping instantly.
- [x] Keep the check lightweight and avoid changing pedestrian AI or road geometry.
- [ ] Validate that vehicles slow before reaching pedestrians and do not visibly overlap them.
- [ ] Check that pedestrians outside the vehicle's forward path do not cause unnecessary braking.
- [ ] Confirm traffic resumes smoothly after the pedestrian clears the path.
- [ ] Profile the added checks on the target Dell.

**Limitations:** This is proximity-based visual behaviour. It does not provide physical collision avoidance, pedestrian crossing rules, traffic signals, emergency braking guarantees or a complete road-safety simulation.

See [Sprint 44 – Greater Durban Pedestrian-Aware Traffic](SPRINT_44_GREATER_DURBAN_PEDESTRIAN_AWARE_TRAFFIC.md).


## Sprint 45 – Greater Durban traffic-light-aware vehicles

**Status:** Shared signal-approach logic connected to ambient traffic and the minibus taxi. Godot parsing, signal behaviour and target-hardware validation remain outstanding.

- [x] Expose the CBD prototype junction's current signal state by travel direction.
- [x] Add a reusable traffic-signal approach helper.
- [x] Slow and stop ambient traffic before a red light.
- [x] Treat amber as a stop only when the vehicle has sufficient braking distance.
- [x] Resume smoothly when the relevant direction receives green.
- [x] Apply the same behaviour to the Greater Durban minibus taxi.
- [ ] Validate all four signal phases and both travel axes in Godot.
- [ ] Confirm stop-line positioning, safe amber decisions and smooth departures.
- [ ] Confirm vehicles ignore signals behind them and outside their approach corridor.
- [ ] Check interaction with pedestrian slowdown, vehicle spacing and route reversals.
- [ ] Profile performance on the target Dell.

**Limitations:** The first implementation is connected to the single CBD prototype junction only. It does not yet add signals to Cato Manor, KwaMashu or Umlazi, and it is not a complete lane, intersection-priority or vehicle-physics simulation.

See [Sprint 45 – Greater Durban Traffic-Light-Aware Vehicles](SPRINT_45_GREATER_DURBAN_TRAFFIC_LIGHT_AWARE_VEHICLES.md).
