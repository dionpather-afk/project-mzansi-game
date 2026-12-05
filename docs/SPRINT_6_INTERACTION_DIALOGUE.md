# Project Mzansi – Sprint 6: Player Interaction and Dialogue

**Status:** Basic proximity interaction and temporary dialogue HUD committed; local interaction testing pending.

## Goal

Allow the player to approach a pedestrian and press E to receive a short original line of dialogue. The same interaction key also supports entering a nearby vehicle.

## Current behaviour

- Pedestrians expose a small proximity area.
- The player can interact when close enough.
- Each pedestrian can have a display name and original greeting.
- A simple on-screen dialogue label displays the line for five seconds.
- Vehicle entry takes priority if the player is inside a vehicle's interaction area.

## Files updated

- `scripts/characters/pedestrian.gd`
- `scenes/characters/pedestrian.tscn`
- `scripts/player/player_controller.gd`
- `scripts/core/main.gd`
- `scenes/core/main.tscn`

## Controls

| Key | Action |
|---|---|
| E | Speak to a nearby pedestrian / enter a nearby vehicle |

## Not included

Branching dialogue, subtitles/localisation, voice acting, conversation choices, mission-specific dialogue and a full interaction system.

## Validation pending

- [ ] Approach a pedestrian and press E.
- [ ] Confirm dialogue appears and disappears.
- [ ] Confirm interaction stops working after moving out of range.
- [ ] Confirm vehicle entry still works and takes priority.
