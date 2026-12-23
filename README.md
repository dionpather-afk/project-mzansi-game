# Project Mzansi

An original South African open-world, single-player adventure game.

## [▶ Play the demo in your browser](https://dionpather-afk.github.io/project-mzansi-game/)

![The Durban beachfront in Project Mzansi, with palm trees, beach umbrellas and the city skyline](docs/screenshots/beachfront.jpg)

This is an early prototype. You need a computer with a keyboard and mouse. The first load is about 12 MB, and there is no sound yet.

| Key | Action |
|---|---|
| Click the game, then move the mouse | Look around. If that does nothing, hold the button and drag |
| W A S D | Walk or drive |
| Arrow keys | Up and down walk, left and right turn. They also drive the car |
| Shift / Space | Run / jump, or brake while driving |
| E | Talk, collect or deliver the parcel, get in or out of the car |
| 1 or 2 | Make the opening choice |
| Esc | Release the mouse or pause |

| City centre | Stadium |
|---|---|
| ![A street in the city centre](docs/screenshots/cbd.jpg) | ![The stadium and its arch](docs/screenshots/stadium.jpg) |

## Vision

Project Mzansi aims to create a memorable open-world experience rooted in South African places, culture, everyday life and original storytelling. The first world is a connected, fictionalised **Greater Durban**, including Durban CBD and beachfront, Cato Manor / Umkhumbane, KwaMashu and Umlazi.

All four regions are part of the agreed first world. They will be developed in stages and then connected. Johannesburg and Cape Town will only be considered after Greater Durban is properly established.

The game takes inspiration from the broad freedom and systemic gameplay of the open-world genre. The target is **familiar breadth of gameplay, slimline depth and scale**. All characters, stories, missions, dialogue, art, audio, interfaces and designs must be original or properly licensed.

## Long-term protagonist design

The planned main cast has three regionally rooted protagonists: a black South African Zulu man from Durban, a Coloured South African man from Cape Town, and a white South African man from Gauteng. Character switching, story restrictions, independent character routines and a layered wanted/police-response system are recorded as later requirements.

See [Character switching and wanted-system design](docs/CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md).

## First playable milestone

The first vertical slice is intended to contain:
- A compact fictionalised Durban CBD environment.
- One playable character and basic movement.
- One drivable vehicle.
- A small number of interactive pedestrians.
- An opening story choice and mission.
- Basic rewards and local save/load.

The current CBD block and connected district layout are prototypes with placeholder dimensions and positions, not a geographically verified Durban map. All four Greater Durban regions are represented in the framework, but accurate roads, landmarks, terrain and regional detail remain to be built.

## Running the prototype

1. Install [Godot 4.7](https://godotengine.org/download) or later (standard version).
2. Download or clone this repository.
3. In Godot, choose **Import**, select `project.godot`, then press **F5** to run.

See the [player quick-start guide](docs/PLAYER_QUICK_START.md) for controls.

## Technology direction

- **Engine:** Godot 4.
- **3D creation:** Blender.
- **Version control:** Git and GitHub.
- **Code editor:** Visual Studio Code.
- **2D art:** GIMP / Krita.
- **Audio editing:** Audacity.

Prefer free tools. No paid services, subscriptions or asset purchases without explicit Product Owner approval.

## Project documents

- [Project overview](docs/PROJECT_OVERVIEW.md)
- [Master game features register](docs/MASTER_GAME_FEATURES_REGISTER.md)
- [Character switching and wanted system](docs/CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md)
- [Greater Durban geographical master plan](docs/DURBAN_GEOGRAPHICAL_MASTER_PLAN.md)
- [Greater Durban road reference atlas](docs/DURBAN_ROAD_REFERENCE_ATLAS.md)
- [Greater Durban landmarks and business atlas](docs/DURBAN_LANDMARKS_AND_BUSINESS_ATLAS.md)
- [Technical architecture](docs/ARCHITECTURE.md)
- [Development roadmap](docs/DEVELOPMENT_ROADMAP.md)
- [Sprint 1 – Game foundation](docs/SPRINT_1_GAME_FOUNDATION.md)
- [Sprint 2 – Player movement](docs/SPRINT_2_PLAYER_MOVEMENT.md)
- [Sprint 3 – Durban CBD environment](docs/SPRINT_3_DURBAN_CBD_ENVIRONMENT.md)
- [Sprint 4 – First vehicle](docs/SPRINT_4_FIRST_VEHICLE.md)
- [Sprint 5 – Living world](docs/SPRINT_5_LIVING_WORLD.md)
- [Sprint 6 – Interaction and dialogue](docs/SPRINT_6_INTERACTION_DIALOGUE.md)
- [Sprint 7 – Mission system](docs/SPRINT_7_MISSION_SYSTEM.md)
- [Sprint 8 – Opening story](docs/SPRINT_8_OPENING_STORY.md)
- [Sprint 9 – Economy and save/load](docs/SPRINT_9_ECONOMY_SAVE_LOAD.md)
- [Sprint 10 – Polish and reliability](docs/SPRINT_10_POLISH_RELIABILITY.md)
- [Sprint 11 – Demo preparation](docs/SPRINT_11_DEMO_PREPARATION.md)
- [Sprint 12 – Integration test plan](docs/INTEGRATION_TEST_PLAN.md)
- [Sprint 13 – Greater Durban world framework](docs/SPRINT_13_GREATER_DURBAN_WORLD_FRAMEWORK.md)
- [Sprint 14 – Durban GIS road data pipeline](docs/SPRINT_14_GIS_ROAD_DATA_PIPELINE.md)
- [Sprint 15 – Greater Durban landmarks](docs/SPRINT_15_DURBAN_REGIONAL_IDENTITY_AND_LANDMARKS.md)
- [Sprint 16 – Living Greater Durban](docs/SPRINT_16_LIVING_GREATER_DURBAN.md)
- [Sprint 17 – Durban Protagonist and Character Framework](docs/SPRINT_17_DURBAN_PROTAGONIST_AND_CHARACTER_FRAMEWORK.md)
- [Sprint 18 – Police and Wanted Framework](docs/SPRINT_18_POLICE_AND_WANTED_FRAMEWORK.md)
- [Sprint 19 – Visible Police Response](docs/SPRINT_19_VISIBLE_POLICE_RESPONSE.md)
- [Sprint 20 – Police Navigation and Player Reactions](docs/SPRINT_20_POLICE_NAVIGATION_AND_PLAYER_REACTIONS.md)
- [Sprint 21 – Police Road-Network Navigation](docs/SPRINT_21_POLICE_ROAD_NETWORK_NAVIGATION.md)
- [Sprint 22 – Greater Durban GIS Road Import and Validation](docs/SPRINT_22_GREATER_DURBAN_GIS_ROAD_IMPORT_AND_VALIDATION.md)
- [Sprint 23 – Greater Durban Road Graph Conversion](docs/SPRINT_23_GREATER_DURBAN_ROAD_GRAPH_CONVERSION.md)
- [Sprint 24 – Generate and Inspect Greater Durban Road Data](docs/SPRINT_24_GENERATE_AND_INSPECT_GREATER_DURBAN_ROAD_DATA.md)
- [Sprint 25 – GIS Graph Calibration and Godot Integration](docs/SPRINT_25_GIS_GRAPH_CALIBRATION_AND_GODOT_INTEGRATION.md)
- [Sprint 26 – Greater Durban Road Connectivity QA](docs/SPRINT_26_GREATER_DURBAN_ROAD_CONNECTIVITY_QA.md)
- [Sprint 27 – Greater Durban Extraction Audit](docs/SPRINT_27_GREATER_DURBAN_EXTRACTION_AUDIT.md)
- [Sprint 28 – Greater Durban Landmark Control Points](docs/SPRINT_28_GREATER_DURBAN_LANDMARK_CONTROL_POINTS.md)
- [Sprint 29 – Greater Durban Terrain and Elevation](docs/SPRINT_29_GREATER_DURBAN_TERRAIN_AND_ELEVATION.md)
- [Sprint 30 – Greater Durban Water and Coast](docs/SPRINT_30_GREATER_DURBAN_WATER_AND_COAST.md)
- [Sprint 31 – Greater Durban River Crossings and Bridge Foundation](docs/SPRINT_31_GREATER_DURBAN_RIVER_CROSSINGS_AND_BRIDGES.md)
- [Sprint 32 – Greater Durban Crossing Verification](docs/SPRINT_32_GREATER_DURBAN_CROSSING_VERIFICATION.md)
- [Sprint 33 – Greater Durban Crossing Game-Geometry Preparation](docs/SPRINT_33_GREATER_DURBAN_CROSSING_GAME_GEOMETRY_PREPARATION.md)
- [Sprint 34 – Greater Durban Bridge Structure Generation](docs/SPRINT_34_GREATER_DURBAN_BRIDGE_STRUCTURE_GENERATION.md)
- [Sprint 35 – Greater Durban Bridge Approaches and Road Integration](docs/SPRINT_35_GREATER_DURBAN_BRIDGE_APPROACHES_AND_ROAD_INTEGRATION.md)
- [Sprint 36 – Greater Durban Bridge Terrain Alignment QA](docs/SPRINT_36_GREATER_DURBAN_BRIDGE_TERRAIN_ALIGNMENT.md)
- [Sprint 37 – Greater Durban Road and Bridge Integration](docs/SPRINT_37_GREATER_DURBAN_ROAD_BRIDGE_INTEGRATION.md)
- [Sprint 38 – Greater Durban Explicit Road and Bridge Connection Registry](docs/SPRINT_38_GREATER_DURBAN_CONNECTION_REGISTRY.md)
- [Sprint 39 – Greater Durban Road Network Route Planning](docs/SPRINT_39_GREATER_DURBAN_ROAD_ROUTE_PLANNING.md)
- [Sprint 40 – Police Vehicle Road-Route Following](docs/SPRINT_40_POLICE_VEHICLE_ROUTE_FOLLOWING.md)
- [Sprint 41 – Greater Durban Minibus Taxi Route Service](docs/SPRINT_41_GREATER_DURBAN_MINIBUS_TAXI_ROUTE_SERVICE.md)
- [Sprint 42 – Greater Durban Ambient Road Traffic](docs/SPRINT_42_GREATER_DURBAN_AMBIENT_ROAD_TRAFFIC.md)
- [Sprint 43 – Greater Durban Traffic Behaviour and Road Safety](docs/SPRINT_43_GREATER_DURBAN_TRAFFIC_BEHAVIOUR_AND_ROAD_SAFETY.md)
- [Player quick-start guide](docs/PLAYER_QUICK_START.md)
- [Demo release checklist](docs/DEMO_RELEASE_CHECKLIST.md)
- [Known issues and unverified work](docs/KNOWN_ISSUES.md)
- [Working rules and safety](docs/WORKING_RULES.md)
- [Third-party asset register](docs/ASSET_REGISTER.md)

## Current status

**Phase:** Prototype. Work for Sprints 1–11 and 13–46 is committed. Sprint 12 remains reserved for full integration, testing and fixes.  
**Release:** An early [browser demo](https://dionpather-afk.github.io/project-mzansi-game/) is available. There is no downloadable build yet.

The demo loads and its first delivery, saving and driving have been tested automatically in Godot 4.7.2. Most other features still need play-testing.


## Licence

The code is open source under the [MIT License](LICENSE). The Project Mzansi name, story, characters, dialogue and design documents are not covered by it and remain reserved. See [what the licence covers](LICENSE-CONTENT.md).

The browser demo includes [Godot Engine](https://dionpather-afk.github.io/project-mzansi-game/GODOT_LICENSES.txt), used under its own MIT licence.
