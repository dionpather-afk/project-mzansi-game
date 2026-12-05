# Project Mzansi – Sprint 9: Economy and Save/Load

**Status:** Basic economy, inventory and local JSON save/load committed; persistence tests pending.

## Current features

- Player money balance.
- Simple item inventory.
- Mission completion adds the reward to the player's money.
- Parcel pickup and delivery update inventory.
- Save to a local file in Godot's user data folder.
- Load money, inventory, mission progress and the selected story choice.
- Keyboard shortcuts: F5 save, F9 load.

## Files

- `scripts/core/game_state.gd` – autoloaded offline game state and save service.
- `scripts/missions/mission_manager.gd` – stores and restores mission progress.
- `scripts/story/story_manager.gd` – stores and restores the opening choice.
- `project.godot` – registers the GameState autoload and save/load inputs.

## Save data

The JSON save includes a version number, money, inventory, mission state and story choice. It is stored locally; no account or online service is required.

## Validation pending

- [ ] Complete the delivery and confirm money increases.
- [ ] Confirm parcel inventory is added and removed at the correct points.
- [ ] Press F5 and confirm save succeeds.
- [ ] Change game state, press F9 and confirm saved values return.
- [ ] Close and reopen the game, then load again.
- [ ] Confirm missing/corrupt save files fail safely.
