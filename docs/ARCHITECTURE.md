# Project Mzansi – Technical Architecture

**Document version:** 1.2  
**Status:** Proposed baseline – validate during implementation

## 1. Architecture goals

- Modular systems that can be tested separately.
- Reusable systems and assets across different locations.
- A small initial footprint suitable for the available PC hardware.
- Offline-first operation.
- Reliable save/load and clear ownership of game data.
- No unnecessary paid infrastructure.
- Original or properly licensed content.
- One connected Greater Durban world assembled from manageable region modules.
- Support a long-term cast of three protagonists without making the first playable build unnecessarily complex.

## 2. Proposed technology

| Area | Proposed tool | Purpose |
|---|---|---|
| Game engine | Godot 4 | Game runtime, scenes, scripting and export |
| 3D modelling | Blender | Characters, vehicles and environments |
| Code editing | Visual Studio Code | Editing scripts and project files |
| 2D artwork | GIMP / Krita | Textures, UI artwork and image editing |
| Audio | Audacity | Editing and preparing audio |
| Version control | Git / GitHub | History, backup and collaboration |

These are proposed choices, not a claim that software has already been installed or tested on the development PC. Confirm current versions, licences and hardware compatibility before implementation.

## 3. High-level game areas

1. **World:** locations, roads, buildings, weather, lighting and world activity.
2. **Player and protagonists:** character state, movement, camera, interaction, switching and progression.
3. **Vehicles:** vehicle data, entry/exit, driving and ownership.
4. **Characters:** non-player characters, dialogue, routines and reactions.
5. **Story and missions:** objectives, dialogue, mission states, choices and consequences.
6. **Police and wanted system:** reports, evidence, heat, wanted levels, pursuit, search, escape and arrest outcomes.
7. **Economy and inventory:** money, rewards, items and unlocks.
8. **Game services:** saving, loading, settings, audio and scene transitions.
9. **Presentation:** menus, HUD, prompts, sound and visual effects.

## 4. Protagonist and switching architecture

The long-term game design has three regionally rooted protagonists: a Zulu South African man from Durban, a Coloured South African man from Cape Town, and a white South African man from Gauteng. The Durban protagonist is the first implementation target; the other two are future scope after the Greater Durban foundation is established.

The eventual architecture should separate:
- Protagonist definitions and individual profile data.
- The currently controlled protagonist.
- Each protagonist's world position, routine and state.
- Switching eligibility and story/mission restrictions.
- Shared world state and shared mission consequences.

The switching manager should support free switching, story-locked control and story-directed switching. It must not treat inactive protagonists as frozen placeholders; they should continue appropriate routines where practical.

**Police restriction:** The intended rule is to block switching away from a protagonist during an unresolved wanted state or active pursuit. This must be enforced by the switching-eligibility system, not only by hiding a UI option.

Detailed behaviour is specified in [Character Switching and Wanted System](CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md).

## 5. Greater Durban world modules

The initial world is Greater Durban and includes all four agreed regions:

- `durban/cbd`
- `durban/beachfront`
- `durban/cato_manor`
- `durban/kwamashu`
- `durban/umlazi`
- Shared connecting roads, transport corridors and transition areas

These are logical development modules, not separate disconnected game maps. The world manager should support continuous or staged travel between them while retaining player and mission state.

Build and test one manageable area at a time. Use shared road, building, vegetation, street-prop and environment systems where appropriate. Do not duplicate common game systems for each region.

## 6. Proposed project structure

```text
project-mzansi/
├── project.godot
├── README.md
├── docs/
├── scenes/
│   ├── core/
│   ├── player/
│   ├── characters/
│   ├── vehicles/
│   ├── missions/
│   └── cities/
│       └── durban/
│           ├── cbd/
│           ├── beachfront/
│           ├── cato_manor/
│           ├── kwamashu/
│           ├── umlazi/
│           └── connectors/
├── scripts/
│   ├── core/
│   ├── player/
│   ├── vehicles/
│   ├── characters/
│   ├── missions/
│   ├── economy/
│   ├── world/
│   └── saving/
├── assets/
│   ├── characters/
│   ├── vehicles/
│   ├── buildings/
│   ├── environments/
│   ├── textures/
│   ├── audio/
│   └── animations/
├── data/
│   ├── missions/
│   ├── dialogue/
│   ├── characters/
│   ├── items/
│   └── vehicles/
├── ui/
├── tests/
└── exports/
```

This is a target structure. Create folders as the relevant work begins; do not add empty complexity just to fill the tree.

## 7. Geographic data and map construction

- Use the Greater Durban geographical master plan as the source-of-truth planning document.
- Validate roads, suburb boundaries, contours and transport layers against municipal GIS before detailed construction.
- Record the source and licence for every external dataset.
- Never copy proprietary map tiles or satellite imagery into the game.
- Convert reference geography into original game-ready geometry, textures, signs and buildings.
- Keep an explicit list of unverified streets, boundaries and landmarks; do not silently guess.

## 8. Shared player data

The save system is expected to retain:
- Unlocked protagonist roster and each protagonist's profile/state
- Currently selected protagonist
- Each protagonist's current location and safe respawn point where applicable
- Money and inventory
- Owned or unlocked vehicles
- Completed missions and mission state
- Important story choices
- Unlocked locations and activities
- Wanted/heat state and relevant pursuit consequences
- Game settings

The exact save format and migration approach must be decided and tested before the save system is considered complete.

## 9. Mission design

Each mission should have:
- A unique, stable identifier
- A title and short description
- Start conditions
- Objectives and completion conditions
- Optional objectives where appropriate
- Rewards
- Failure and retry behaviour
- Story consequences, if any
- Dependencies on earlier missions, if any
- Any protagonist lock, required switch or allowed switching window

Mission data should be separated from general player movement and vehicle code wherever practical.

## 10. Performance approach

- Begin with a small playable area.
- Reuse modular buildings, props and materials.
- Prefer stylised 3D over expensive photorealism.
- Use level-of-detail and visibility techniques when justified by testing.
- Profile performance on the actual development PC.
- Stream or load region modules as required rather than loading all of Greater Durban at once.
- Do not set final graphics targets until the hardware has been checked.

## 11. Quality and testing

Test each system in isolation before connecting it to the full game. Test the complete player journey after integration. Test regional travel and save-state continuity as connectors are added. Keep known issues visible in GitHub Issues and do not describe an untested feature as complete.
