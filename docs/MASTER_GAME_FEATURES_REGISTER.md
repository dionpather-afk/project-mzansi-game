# Project Mzansi – Master Game Features Register

**Document version:** 1.0  
**Status:** Initial product baseline  
**Purpose:** One master checklist of the player-facing features, intended behaviour, priority and proof of completion. This register guides planning; it does not mean every feature is already built.

## 1. How to read this register

**Priority**
- **P0 – First playable:** Needed to prove the first small game slice.
- **P1 – Core game:** Needed for the first complete Greater Durban experience.
- **P2 – Later feature:** Important to the full vision, but can wait until the core is stable.
- **P3 – Expansion:** Optional future depth; only add if the game benefits and the project can support it.

**Status**
- **Planned:** Agreed product requirement; not yet implemented.
- **Research:** Needs factual, technical or licensing checks.
- **Prototype:** A small test implementation is required.
- **Built:** Implemented and tested against its acceptance checks.
- **Deferred:** Deliberately postponed.

A feature is not complete just because a scene, script or document exists. It must work in the game and pass its acceptance checks.

## 2. Player, camera and controls

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| PLY-001 | Player movement | Walk, turn, stop and move naturally on foot | P0 | Player moves reliably in all directions without falling through or sticking to the ground | Planned |
| PLY-002 | Camera | Third-person camera follows the player and remains controllable | P0 | Camera tracks smoothly, does not pass through nearby walls excessively and can be repositioned | Planned |
| PLY-003 | Running | Player can move faster when required | P0 | Running starts and stops predictably and does not break collision | Planned |
| PLY-004 | Jump / step handling | Handle ordinary steps and small obstacles sensibly | P1 | Player can cross intended small obstacles without unrealistic bouncing | Planned |
| PLY-005 | Interaction control | One clear action button for nearby usable objects and people | P0 | Prompt appears in range and the correct action occurs | Planned |
| PLY-006 | Control settings | Sensitivity and key/controller mapping can be adjusted | P1 | Settings persist after restarting | Planned |
| PLY-007 | Animation | Movement transitions look believable | P1 | No obvious sliding, snapping or animation lock during normal movement | Planned |
| PLY-008 | Accessibility options | Readable text, adjustable audio and practical control options | P2 | Options can be changed and remain saved | Planned |

## 3. Protagonists and character switching

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| CHA-001 | Durban lead | First playable protagonist is a black South African Zulu man from Durban, written as an individual | P0 | Character is playable and represented respectfully; identity is not used as a stereotype | Prototype |
| CHA-002 | Three-lead cast | Long-term cast includes Durban, Cape Town and Gauteng protagonists with the agreed identities | P2 | Each lead has a distinct biography, motivation, voice and story arc | Planned |
| CHA-003 | Unlock progression | Additional leads become available through the story when their arcs are ready | P2 | Locked characters cannot be selected early; unlock is saved | Prototype |
| CHA-004 | Free-roam switching | Switch between unlocked leads in eligible situations | P2 | Switching works only when allowed and preserves each character's state | Planned |
| CHA-005 | Mission switching rules | Missions can lock the player to one lead or direct a planned switch | P2 | Mission rules are obeyed and cannot be bypassed through the switch control | Prototype |
| CHA-006 | Independent character state | Inactive leads retain sensible locations, activities and status | P2 | Switching back does not reset or teleport a character without a story reason | Planned |
| CHA-007 | Wanted-state lock | Cannot switch away from a lead with active pursuit or unresolved wanted status | P2 | Attempted switch is blocked until the required wanted state is resolved | Prototype |
| CHA-008 | Shared story state | Important choices and consequences remain consistent across leads | P2 | A choice made by one lead is reflected correctly in later shared story content | Planned |

See [Character Switching and Wanted System](CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md).

## 4. World, geography and exploration

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| WRL-001 | Greater Durban first world | Initial game world covers CBD/beachfront, Cato Manor, KwaMashu and Umlazi | P1 | All four agreed regions are represented in the connected world plan | Planned |
| WRL-002 | CBD first slice | First test environment is a compact Durban CBD-inspired area | P0 | Player can explore the bounded test area without blocking gaps | Planned |
| WRL-003 | Connected road network | Roads and junctions connect districts in a believable layout | P1 | A player can travel between built regions using tested routes | Prototype |
| WRL-004 | Recognisable landmarks | Selected real civic, cultural, sports and commercial landmarks anchor the world | P1 | Priority landmarks are placed and visually identifiable in context | Research |
| WRL-005 | Neighbourhood variety | Streets and buildings reflect different local environments and communities | P1 | Each district has a recognisable visual character without stereotyping | Planned |
| WRL-006 | Terrain and coastline | Elevation, rivers, coast and major barriers guide navigation | P1 | Main terrain relationships are consistent with validated references | Research |
| WRL-007 | Enterable locations | Selected useful or story-critical buildings can be entered | P1 | Entry and exit work without losing player or mission state | Planned |
| WRL-008 | World map | Player can view their location and key discovered destinations | P1 | Map marker and destination position correspond to the game world | Planned |
| WRL-009 | District transitions | Movement between areas does not reset player or mission state | P1 | Crossing a district boundary preserves gameplay state | Planned |
| WRL-010 | Later regional expansion | Other South African regions are considered only after Greater Durban is established | P3 | No new city scope is started without a Product Owner decision | Deferred |

See the Greater Durban geographical master plan, road atlas and landmark documents.

## 5. Vehicles and transport

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| VEH-001 | First drivable vehicle | Player can enter, drive and exit one vehicle | P0 | Full enter-drive-stop-exit loop works without losing control | Planned |
| VEH-002 | Driving camera | Camera provides a usable view while driving | P0 | Player can see the road and steer accurately | Planned |
| VEH-003 | Vehicle handling | Acceleration, braking, steering and collision feel controllable | P0 | Vehicle can complete a simple test route reliably | Planned |
| VEH-004 | Vehicle classes | Add selected cars, minibuses/taxis and motorcycles | P1 | Each class has distinct, usable handling | Planned |
| VEH-005 | Vehicle damage | Collisions create visible, proportionate damage | P2 | Damage state is readable and does not break the vehicle | Deferred |
| VEH-006 | Vehicle ownership | Player can keep and recover selected personal vehicles | P2 | Owned vehicle state survives save/load | Deferred |
| VEH-007 | Garages and storage | Selected safe locations store vehicles | P2 | Stored vehicle can be retrieved consistently | Deferred |
| VEH-008 | Customisation | Limited visual and performance upgrades | P3 | Chosen upgrades are saved and visible | Deferred |
| VEH-009 | Traffic mix | Streets contain a limited but believable mix of local vehicles | P1 | Multiple vehicle types follow valid road routes, keep safe spacing and avoid obvious gridlock | Prototype (Sprint 43 spacing/turn-speed scaffold) |
| VEH-010 | Public transport presence | Taxis, buses and selected public transport nodes support local identity | P1 | Route-based transport visits the four core areas, stops safely and does not obstruct core play | Prototype |
| VEH-011 | Boats and specialist vehicles | Consider only where the map and story justify them | P3 | A clear gameplay purpose exists before development begins | Deferred |

## 6. NPCs, pedestrians and living-world behaviour

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| NPC-001 | Pedestrian presence | People populate appropriate streets and public areas | P0 | NPCs spawn, move and despawn without severe performance drops | Prototype |
| NPC-002 | Basic pedestrian movement | NPCs use walkable paths and avoid simple obstacles | P0 | NPCs do not routinely walk through walls or remain stuck | Prototype |
| NPC-003 | Reactions | NPCs can notice and react to nearby player actions | P1 | At least a small set of clear, appropriate reactions works | Planned |
| NPC-004 | Daily routines | Selected NPCs follow simple schedules | P2 | NPCs can change location/activity by time or schedule | Deferred |
| NPC-005 | Local variety | NPC appearance, clothing and behaviour vary by place and role without caricature | P1 | Variety feels grounded and respectful | Prototype |
| NPC-006 | Dialogue | Selected characters can speak to the player | P0 | Dialogue starts, advances and ends correctly | Planned |
| NPC-007 | Crowd management | Population density adapts to available hardware and location | P1 | Frame rate remains within the agreed test target | Planned |
| NPC-008 | Social world activity | Selected public spaces show appropriate everyday activity | P2 | Activities add life without overwhelming the player or hardware | Deferred |

## 7. Story, missions and activities

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| MIS-001 | Main story | Original character-led South African story | P0 | Opening chapter can be completed from start to finish | Planned |
| MIS-002 | Mission start and end | Missions have clear start, objectives, completion and exit states | P0 | Mission state changes correctly through the full test | Planned |
| MIS-003 | Objective tracking | Player can understand the current objective | P0 | Objective updates when the player completes a task | Planned |
| MIS-004 | Rewards | Completing a mission grants the intended reward | P0 | Reward is applied once and is retained in save data | Planned |
| MIS-005 | Failure and retry | Failed missions explain what happened and allow a fair retry | P1 | Retry returns the mission to a valid starting state | Planned |
| MIS-006 | Side missions | Optional missions add characters, places and rewards | P1 | At least one optional mission can be started and completed | Planned |
| MIS-007 | Dynamic events | Small events can occur during free roam | P2 | Event starts, resolves and does not repeat uncontrollably | Deferred |
| MIS-008 | Local activities | Selected sport, leisure and community activities | P2 | Each activity has a clear interaction and reason to play | Deferred |
| MIS-009 | Partner missions | Selected missions can involve two protagonists in coordinated roles | P3 | Roles and mission state remain synchronised | Deferred |
| MIS-010 | Choices and consequences | Selected choices affect later dialogue, access or story state | P1 | At least one choice produces a testable later consequence | Planned |

## 8. Police, wanted and consequence systems

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| LAW-001 | Witness/reporting | Certain events can be noticed and reported | P2 | A test event can create a valid report state | Prototype |
| LAW-002 | Wanted levels | Escalating six-level wanted design | P2 | Levels change according to documented game rules | Prototype |
| LAW-003 | Pursuit | Police units can pursue the player using simplified driving AI | P2 | Pursuit starts, follows and ends in a test scenario | Prototype |
| LAW-004 | Search and escape | Losing direct sight does not automatically erase all consequences | P2 | Search/heat state behaves consistently after line of sight is broken | Prototype |
| LAW-005 | Evidence and identification | Selected witnesses, clothing, vehicles or other evidence can affect lingering heat | P2 | Evidence is recorded and can be resolved by defined game rules | Prototype |
| LAW-006 | Arrest outcome | Being caught creates a clear, fair gameplay consequence | P2 | Arrest resolves safely and restores a valid playable state | Prototype |
| LAW-007 | Character-switch restriction | Switching cannot be used to erase an active wanted state | P2 | Switch is denied while the restriction applies | Prototype |
| LAW-008 | Localised response design | Fictional response should feel grounded in South African context, not copied from US policing | P2 | Design review confirms setting fit and avoids claiming fictional procedures are real policy | Research |

See [Character Switching and Wanted System](CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md).

## 9. Economy, phone, inventory and progression

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| ECO-001 | Money | Player has a tracked balance | P0 | Balance changes correctly after reward and purchase | Planned |
| ECO-002 | Mission income | Missions can award money or items | P0 | Reward is granted once and saved | Planned |
| ECO-003 | Purchases | Selected shops/services allow simple purchases | P1 | Purchase checks affordability and updates inventory/balance | Planned |
| ECO-004 | Inventory | Player can view and use selected carried items | P1 | Items are added, removed and saved correctly | Planned |
| ECO-005 | In-game phone | Phone opens a simple menu for key game functions | P1 | Phone opens/closes and each implemented function works | Planned |
| ECO-006 | Contacts and messages | Story characters can send messages or call | P2 | Message appears at the intended story point and persists as needed | Deferred |
| ECO-007 | Fictional apps | Small set of original in-game services/media | P3 | Each app has a gameplay purpose and original design | Deferred |
| ECO-008 | Clothing | Selected outfits can be changed and retained | P2 | Outfit choice appears on the character and survives save/load | Deferred |
| ECO-009 | Skills | Limited character progression if it improves gameplay | P3 | Upgrade produces a clear, balanced gameplay effect | Deferred |
| ECO-010 | Property/business ownership | Possible later system for selected locations | P3 | Added only after a clear gameplay and production case is approved | Deferred |

## 10. World time, weather, sound and presentation

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| ENV-001 | Day/night cycle | Time progresses and lighting changes | P1 | Full cycle completes without major lighting or performance faults | Planned |
| ENV-002 | NPC time response | Selected world activity changes with time | P2 | At least one activity responds to a time condition | Deferred |
| ENV-003 | Durban weather | Sun, cloud and rain suitable to the local setting | P2 | Weather transitions work and do not obscure play unfairly | Deferred |
| ENV-004 | Weather effects | Limited effects on sound, visibility or driving where useful | P3 | Effects are noticeable, stable and not frustrating | Deferred |
| ENV-005 | Ambient sound | Streets, transport and public spaces have appropriate sound | P1 | Sound zones change as the player moves through the world | Planned |
| ENV-006 | Radio | Original or properly licensed music and fictional presenters | P2 | Stations can be selected and audio rights are recorded | Research |
| ENV-007 | Music and sound rights | Every included track and sound has documented permission | P1 | Asset register records source, licence and attribution | Planned |
| ENV-008 | User interface | Clear menus, prompts, map and status information | P0 | Player can understand controls, objectives and basic status | Planned |
| ENV-009 | Feedback | Important actions provide readable visual/audio feedback | P0 | Player receives clear confirmation for interactions and rewards | Planned |
| ENV-010 | Cinematic scenes | Selective short story scenes support the narrative | P2 | Scene can start, finish and return control reliably | Deferred |

## 11. Saving, settings, performance and reliability

| ID | Feature | Required behaviour | Priority | Acceptance check | Initial status |
|---|---|---|---|---|---|
| SYS-001 | Save game | Player can save progress locally | P0 | Save file is created and can be read again | Planned |
| SYS-002 | Load game | Player can resume saved progress | P0 | Player, mission and reward state are restored correctly | Planned |
| SYS-003 | Save integrity | Invalid or missing save data is handled safely | P1 | Game shows a useful message and does not crash | Planned |
| SYS-004 | Settings persistence | Audio, controls and display settings are retained | P1 | Changed settings remain after restart | Planned |
| SYS-005 | Performance target | Game remains playable on the agreed PC | P0 | Measured frame rate and memory use meet targets agreed after baseline testing | Research |
| SYS-006 | Loading and streaming | Areas load without losing state or causing severe stalls | P1 | Transition test completes without broken mission/player state | Planned |
| SYS-007 | Error handling | Common errors fail safely and provide useful information | P1 | Test cases do not cause unrecoverable crashes | Planned |
| SYS-008 | Backup and version control | Project work is committed and independently backed up | P0 | A clean checkout can be restored and opened | Planned |
| SYS-009 | Testing | Each system has repeatable checks | P0 | Test results are recorded before a feature is marked built | Planned |
| SYS-010 | Build/export | A playable Windows build can be produced | P0 | Build launches on the target PC outside the editor | Planned |

## 12. First vertical-slice acceptance checklist

The first vertical slice is not the full game. It is a small proof that the basic experience works.

- [ ] Game launches on the target Windows PC.
- [ ] Player loads into a compact Durban CBD-inspired test area.
- [ ] Player can walk, run and control the camera.
- [ ] Player can approach and interact with a character or object.
- [ ] Player can enter one vehicle.
- [ ] Vehicle can accelerate, steer, brake and stop.
- [ ] Player can exit the vehicle safely.
- [ ] At least one NPC is present and behaves correctly.
- [ ] Opening mission can start and show its objective.
- [ ] Mission can be completed and grant a reward.
- [ ] Money or reward state is displayed correctly.
- [ ] Player can save, close the game and reload.
- [ ] Mission and reward progress remain correct after reload.
- [ ] No known release-blocking bug remains.
- [ ] Product Owner reviews and accepts the slice.

## 13. Product decisions still to be confirmed through tests

These are not reasons to stop planning. They are decisions that should be made from evidence during implementation:
- Exact target frame rate and graphics settings for the development PC.
- Final camera distance and control sensitivity.
- Whether the first environment is fully 3D or uses a hybrid approach for distant scenery.
- Exact first vehicle type and handling model.
- Number of NPCs the PC can support smoothly.
- Save format and backup strategy.
- Which landmarks belong in the first playable slice rather than later Greater Durban stages.

## 14. Change control

- Add a feature here before treating it as an agreed project requirement.
- Give every feature a stable ID.
- Record changes to priority or behaviour in the commit history.
- Do not silently remove an agreed core feature; propose the reason and trade-off to the Product Owner.
- Keep the first vertical slice small even when the long-term register is extensive.
- Do not mark a feature **Built** until it passes its acceptance check.
- Do not add paid tools, services or assets without explicit approval.
