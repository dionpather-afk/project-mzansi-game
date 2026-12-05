# Project Mzansi – Sprint 18: Police and Wanted Framework

**Status:** Six-level wanted-state framework, pursuit/search transitions, evidence records, lingering heat, character-switch lock integration, HUD display and save/load support committed; local Godot validation pending.

## Goal

Build the first technical foundation for a believable fictional police-response system in Greater Durban. This sprint implements the wanted-state logic and consequences, not finished police vehicle AI or real-world police procedures.

## Implemented

- Added the `WantedSystem` autoload.
- Added six wanted levels, clamped from one to six stars.
- Added state phases: Clear, Reported, Pursuit, Search and Cooldown (reserved for later use).
- Added an incident-report API for future witnessed or detected gameplay events.
- Added pursuit start, loss-of-direct-contact/search and renewed-pursuit transitions.
- Added level-based placeholder response-unit counts for future AI integration.
- Added a search timer that ends the immediate wanted state only after the search window completes.
- Kept evidence records and character heat after immediate wanted stars clear.
- Added evidence-based identification hook to renew a pursuit when a previously recorded clue matches.
- Added per-character evidence and heat records.
- Connected wanted state to the character roster's no-switch rules.
- Added wanted status / search countdown / lingering heat to the HUD.
- Added wanted state, evidence and heat to local save/load data.

## State flow

```text
CLEAR
  -> REPORT INCIDENT
REPORTED
  -> START PURSUIT
PURSUIT
  -> LOSE DIRECT CONTACT
SEARCH
  -> SEARCH TIMER EXPIRES
CLEAR (evidence and heat remain)

SEARCH
  -> MATCHING EVIDENCE / REACQUIRED
PURSUIT
```

## Six-level response design

The current unit counts are placeholders for balancing and later AI work. They do not represent actual SAPS deployment patterns.

| Wanted level | Placeholder response count | Search duration |
|---|---:|---:|
| 1 star | 1 | 8 seconds |
| 2 stars | 2 | 12 seconds |
| 3 stars | 3 | 16 seconds |
| 4 stars | 4 | 22 seconds |
| 5 stars | 5 | 28 seconds |
| 6 stars | 6 | 35 seconds |

These values are temporary game-balancing values, not real-world response timings.

## Important character-switch rule

The wanted system updates the character roster whenever wanted status changes:
- Active pursuit blocks switching.
- Reported incidents and search/evasion remain unresolved and block switching.
- When the immediate search ends, the wanted stars clear, but evidence and heat remain on that character.
- The player cannot transfer or erase another character's wanted consequences by switching.

## Files added

- `scripts/police/wanted_system.gd`
- `docs/SPRINT_18_POLICE_AND_WANTED_FRAMEWORK.md`

## Files updated

- `project.godot` – WantedSystem autoload.
- `scripts/core/game_state.gd` – wanted-state save/load.
- `scripts/core/main.gd` – wanted HUD and message display.
- `docs/MASTER_GAME_FEATURES_REGISTER.md` – feature prototype statuses.
- `docs/DEVELOPMENT_ROADMAP.md` – Sprint 18 record.
- `README.md` – current project status and sprint links.

## Not yet implemented

- No police officer or patrol vehicle models have been added.
- No police driving, foot pursuit, roadblocks, arrest or custody gameplay exists yet.
- No automatic witness, CCTV, vehicle-description or clothing detection is connected.
- Evidence recognition is currently a callable framework hook, not an automatic world event.
- No real SAPS procedures, equipment or response timings are represented.
- The response counts and search durations are temporary game values.
- Heat currently persists; investigation decay, evidence removal and legal resolution rules need a later design pass.

## Local validation checklist

- [ ] Open the project in Godot 4.7 stable; confirm WantedSystem autoload has no parser errors.
- [ ] Confirm the HUD displays WANTED: CLEAR.
- [ ] Trigger a test incident through a temporary debug call and confirm stars display from one to six.
- [ ] Start pursuit and confirm the character-switch request is blocked.
- [ ] Lose direct contact and confirm the search countdown appears and switching remains blocked.
- [ ] Let the search timer expire and confirm stars clear while heat/evidence remain.
- [ ] Trigger matching evidence recognition and confirm pursuit can renew.
- [ ] Save during pursuit and reload; confirm wanted state and switch restriction are restored.
- [ ] Save after search expiry and reload; confirm heat and evidence remain.
- [ ] Confirm movement, vehicle, mission, story and world systems still run.
- [ ] Profile performance on the target Dell.

## Definition of done

Sprint 18 source work is committed. It is not accepted as working until the local Godot validation checklist passes. The police response remains a logic prototype until later sprints add visible officers, vehicles, navigation and gameplay interactions.
