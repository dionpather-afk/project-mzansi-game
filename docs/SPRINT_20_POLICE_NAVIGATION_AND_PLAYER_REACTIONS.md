# Project Mzansi – Sprint 20: Police Navigation and Player Reactions

**Status:** Obstacle-aware pursuit steering, officer line-of-sight checks, police warnings, a player compliance control and a basic arrest outcome committed; local Godot validation pending.

## Goal

Improve Sprint 19's visible police response so officers and the patrol vehicle react more intelligently to nearby obstacles, the player receives clear feedback, and a fair opportunity to comply exists before an arrest outcome.

## Implemented

- Added lightweight raycast obstacle checks to officer and patrol-vehicle movement.
- Added simple steering adjustment around detected obstacles.
- Added officer line-of-sight checks using the physics world.
- Added a police warning when an officer is close and can see the player.
- Added the **G** key as the compliance action when the player is close to responding officers.
- Added a short capture window after an officer remains very close to the player.
- If the player does not comply during that short capture window, the prototype resolves an arrest automatically.
- Added a prototype arrest outcome that clears immediate wanted stars, preserves evidence and lingering heat, and applies a fictional R200 in-game fine (up to the player's available cash).
- Added the compliance instruction to the wanted HUD.

## Files updated

- \`scripts/police/police_response.gd\` – obstacle-aware steering, line-of-sight detection, warning, capture window and compliance action.
- \`scripts/police/wanted_system.gd\` – prototype arrest resolution and in-game fine.
- \`scripts/core/main.gd\` – G-key input and wanted HUD instruction.
- \`docs/MASTER_GAME_FEATURES_REGISTER.md\` – arrest outcome status.
- \`docs/DEVELOPMENT_ROADMAP.md\` – Sprint 20 and next-stage record.
- \`docs/KNOWN_ISSUES.md\` – remaining navigation and testing limitations.
- \`README.md\` – Sprint 20 link and status.

## Important limitations

- This is not full road-aware navigation. The current Greater Durban road geometry is still provisional and has no validated navigation graph or navigation mesh. Officers and the patrol vehicle still steer toward the player, with simple obstacle avoidance.
- Raycast avoidance is a lightweight prototype; it does not guarantee that a vehicle can navigate complex junctions, narrow streets or moving traffic.
- Line-of-sight checks use the current physics collision world. They are not a witness, CCTV or evidence simulation.
- The warning and capture timings and R200 fine are fictional game-balancing values, not real-world police procedures or penalties.
- The arrest outcome is a simple gameplay resolution. There is no custody scene, court system, legal process, police dialogue tree or character transport.
- The player can press G to comply only while close enough to an active response officer.
- No local Godot test has been performed. Do not mark this feature Built until the acceptance checks pass.

## Local validation checklist

- [ ] Open the project in Godot 4.7 stable and confirm all changed scripts parse.
- [ ] Trigger a two-star debug incident with F6.
- [ ] Confirm the patrol vehicle and officers move toward the player.
- [ ] Place a building or wall between an officer and the player and inspect obstacle avoidance.
- [ ] Confirm the warning only appears when an officer has line of sight and is close enough.
- [ ] Press G near an officer and confirm the wanted level clears and the in-game fine is applied.
- [ ] Allow an officer to reach the capture distance and confirm the player receives a short compliance window.
- [ ] Do not comply and confirm the prototype arrest outcome occurs after the window.
- [ ] Confirm evidence and lingering heat remain after arrest.
- [ ] Confirm the response visuals are removed and character switching is no longer blocked.
- [ ] Confirm save/load preserves money, wanted state, evidence and heat.
- [ ] Check collisions, frame rate and memory use on the target Dell.

## Definition of done

Sprint 20 source work is committed. It remains unverified until the complete local checklist passes. Full road-network navigation, traffic-aware pursuit and a deeper arrest/custody system remain future work.
