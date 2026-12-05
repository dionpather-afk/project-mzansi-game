# Project Mzansi – Technical Architecture

**Document version:** 1.0  
**Status:** Proposed baseline – validate during implementation

## 1. Architecture goals

- Modular systems that can be tested separately.
- Reusable systems and assets across different locations.
- A small initial footprint suitable for the available PC hardware.
- Offline-first operation.
- Reliable save/load and clear ownership of game data.
- No unnecessary paid infrastructure.
- Original or properly licensed content.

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
2. **Player:** character state, movement, camera, interaction and progression.
3. **Vehicles:** vehicle data, entry/exit, driving and ownership.
4. **Characters:** non-player characters, dialogue, routines and reactions.
5. **Story and missions:** objectives, dialogue, mission states, choices and consequences.
6. **Economy and inventory:** money, rewards, items and unlocks.
7. **Game services:** saving, loading, settings, audio and scene transitions.
8. **Presentation:** menus, HUD, prompts, sound and visual effects.

## 4. Modular location design

Each city or major location should be a separately managed module. The first module is Durban.

The game should load only the areas needed for the current experience. Moving between areas should not require the entire future country map to remain in memory.

Shared systems should not be duplicated for each city. The player, inventory, money, mission history and story decisions should remain available when moving between supported locations.

## 5. Proposed project structure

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
│           ├── suburbs/
│           ├── umlazi/
│           └── kw_mashu/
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

## 6. Shared player data

The save system is expected to retain:
- Player identity and selected appearance options
- Current location and safe respawn point
- Money and inventory
- Owned or unlocked vehicles
- Completed missions and mission state
- Important story choices
- Unlocked locations and activities
- Game settings

The exact save format and migration approach must be decided and tested before the save system is considered complete.

## 7. Mission design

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

Mission data should be separated from general player movement and vehicle code wherever practical.

## 8. Performance approach

- Begin with a small playable area.
- Reuse modular buildings, props and materials.
- Prefer stylised 3D over expensive photorealism.
- Use level-of-detail and visibility techniques when justified by testing.
- Profile performance on the actual development PC.
- Do not set final graphics targets until the hardware has been checked.

## 9. Quality and testing

Test each system in isolation before connecting it to the full game. Test the complete player journey after integration. Keep known issues visible in GitHub Issues and do not describe an untested feature as complete.
