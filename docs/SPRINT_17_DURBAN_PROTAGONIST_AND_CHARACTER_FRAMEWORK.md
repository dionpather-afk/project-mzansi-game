# Project Mzansi – Sprint 17: Durban Protagonist and Character Framework

**Status:** Durban protagonist data profile, original low-poly placeholder body, three-lead roster, story unlock foundation, switching restrictions and save-data support committed; local Godot validation pending.

## Goal

Create the first protagonist foundation for Greater Durban and make the game architecture ready for the later Cape Town and Gauteng leads. Keep the Durban lead first and do not start either future city expansion.

## Implemented

- Added a reusable `ProtagonistProfile` Resource type.
- Added the Durban lead's approved identity profile: a black South African Zulu man from Durban.
- Added an original low-poly placeholder body using built-in Godot meshes and original materials.
- Kept the character's personal name, family, biography, voice and detailed story pending creative approval; no unapproved personal backstory has been invented.
- Added a central `CharacterRoster` autoload with records for all three planned leads.
- Kept the Durban protagonist available and Cape Town/Gauteng leads locked.
- Added a story unlock method for future leads.
- Added switching gate checks for locked characters, active police pursuit, unresolved wanted state, mission locks and story-controlled sequences.
- Added a Tab input hook for future switching; at this stage it correctly reports that only the Durban protagonist is available.
- Added active protagonist identity to the HUD.
- Added character roster save/load data to the existing offline save system.

## Files added

- `scripts/characters/protagonist_profile.gd`
- `scripts/characters/character_roster.gd`
- `resources/characters/durban_protagonist.tres`

## Files updated

- `project.godot` – registers CharacterRoster and the Tab action.
- `scenes/player/player.tscn` – original placeholder human-shaped character model and profile reference.
- `scripts/player/player_controller.gd` – profile metadata and future switch input.
- `scripts/core/main.gd` – active protagonist HUD display.
- `scripts/core/game_state.gd` – roster save/load support.

## Character design boundaries

The placeholder establishes the agreed broad identity only. It is not the final character art. Clothing, hairstyle, facial details, voice, name, family, life history, personality and motivations need original creative design and review. Do not treat cultural identity as a personality or behaviour template.

## Switching limitations

- Only the Durban lead is currently unlocked.
- Tab does not switch to a different playable character yet; it returns a clear locked-roster message.
- The roster API provides the future switching gate and checks the approved no-switch rules.
- Separate playable scenes, persistent per-character world positions, inactive-character routines, a character selector and story-directed switching remain future work.
- The wanted/pursuit flags are framework state only. No police system is implemented in this sprint.

## Local validation checklist

- [ ] Open the project in Godot 4.7 stable and confirm the custom Resource script is recognised.
- [ ] Confirm the player scene loads with the new placeholder model and correct collision.
- [ ] Confirm the CharacterRoster autoload starts without errors.
- [ ] Confirm the HUD displays “Durban Protagonist”.
- [ ] Press Tab and confirm the locked-roster message appears.
- [ ] Test roster unlock and switching gate methods in a controlled debug test before connecting future protagonists.
- [ ] Save and reload; confirm the roster data remains valid.
- [ ] Confirm existing player movement, vehicle, pedestrian, mission and story systems still load.
- [ ] Measure frame rate and memory use on the target Dell.

## Definition of done

Sprint 17 source work is committed. It is not accepted as working until the local Godot validation checklist passes. The character's original name and full story are intentionally not finalised by this technical sprint.
