# Project Mzansi – Playable Characters, Character Switching and Wanted System

**Document version:** 1.1  
**Status:** Approved long-term design requirement; initial roster/switching-gate prototype committed in Sprint 17 and six-level wanted/evidence framework committed in Sprint 18  
**Priority:** Core game design  
**Benchmark research checked:** 5 December 2026  
**Implementation:** Not part of Sprint 0 or the first vertical slice

## 1. Purpose

This document records the three-protagonist vision, character-switching rules and wanted/police-response system. Project Mzansi must create its own characters, story, interface, rules, police logic, animations and presentation.

These requirements inform architecture and story planning. Sprint 17 has now added a technical roster, Durban identity profile, story-unlock foundation and switching restriction checks. This is an initial framework only: full multi-character control, separate playable scenes, independent world states and the wanted/police systems remain future work.

## 2. The three protagonists

| Region / future setting | Required protagonist identity | Development order |
|---|---|---|
| Durban, KwaZulu-Natal | A black South African Zulu man | First |
| Cape Town, Western Cape | A Coloured South African man | Later |
| Gauteng | A white South African man | Later |

The Durban protagonist is developed first because Greater Durban is the first game world. Cape Town and Gauteng are future expansion scope and must not delay a convincing, connected Greater Durban.

These are the identities of the three lead characters, not a claim that everyone in those regions belongs to one group. Each lead must be an individual with an original name, family, history, personality, voice, ambitions, strengths, flaws, relationships and personal story.

**Representation rules**
- Do not use race, culture, language or place of origin as a shortcut for personality, intelligence, morality or criminality.
- Research local language, accent, clothing, music, family life, work, neighbourhoods and everyday experiences with care.
- Give all three protagonists equal narrative respect and meaningful personal arcs.
- Show the full diversity of South African communities; do not reduce any region or community to a stereotype.
- Use original dialogue and obtain appropriate rights for voice performances.

## 4. Project Mzansi switching rules

### 4.1 Unlocking
- The opening story introduces the Durban protagonist first.
- Switching is unlocked through story progress, not from the first minute.
- The Cape Town and Gauteng leads become selectable only after they have been introduced and their story arcs have been unlocked.
- The future regional expansions must not be started just to demonstrate a switching menu.

### 4.2 When switching is allowed
Switching is allowed during suitable free roam when:
- The selected protagonist has been unlocked and is available.
- No active mission or story scene requires the current protagonist.
- The current protagonist has no active pursuit or unresolved wanted state.
- The target protagonist is not unavailable because of a story-critical event.

### 4.3 When switching is blocked
Switching is blocked when:
- Police are actively pursuing the current protagonist.
- The current protagonist has an unresolved wanted state, including the active search/evasion phase.
- A mission locks control to one protagonist.
- A story sequence is controlling the character.
- The selected protagonist is unavailable for a clear story reason.

The game must explain why switching is unavailable. Do not make the player think the control is broken.

**Core rule:** The player cannot escape police consequences simply by switching to another protagonist. A character switch must never erase wanted status, evidence or an investigation.

### 4.4 Inactive protagonist behaviour
When another protagonist is selected:
- The inactive character retains their location, health, money, clothing, possessions, vehicles, progression and current activity.
- They should continue suitable independent routines where practical.
- They must not magically teleport out of danger or clear a police investigation.
- A short transition should communicate where the selected character is and what they are doing.
- The system must be designed around the performance limits of the target PC.

### 4.5 Missions and teamwork
The eventual game may include:
- Missions requiring one specific protagonist.
- Missions where the player chooses which protagonist leads.
- Missions where two or three protagonists work together when the story supports it.
- Different dialogue, approaches or outcomes based on who is present.
- Contextual partner commands such as follow, wait, drive or separate, if practical.

Do not assume all three characters will always be physically together. Their meetings must make sense in the story and world.

## 5. Wanted stars and police attention

Project Mzansi should use a visible wanted indicator with up to six levels, represented by stars. The stars communicate the seriousness of the incident and the intensity of the response.

The six levels are a design framework. They do not fix exact crime thresholds, agencies, equipment or response patterns.

| Level | Project Mzansi response concept |
|---|---|
| 0 stars | No active wanted status |
| 1 star | A minor incident is reported; nearby officers may investigate, warn or attempt a stop |
| 2 stars | Local pursuit; additional patrol vehicles respond |
| 3 stars | Wider coordinated response; additional patrols, search activity and possible road controls |
| 4 stars | Serious incident response; specialist police resources may be deployed |
| 5 stars | Major coordinated response across a wider area; high-risk pursuit |
| 6 stars | Exceptional, severe incident; very difficult escape and serious consequences |

The exact South African agencies, terminology, vehicles, procedures and legal consequences must be researched before implementation. Do not transplant US SWAT or military behaviour into Durban. Build a believable, fictionalised South African response model and do not present invented procedures as real SAPS policy.

## 5A. Sprint 18 technical prototype status

Sprint 18 has added a six-level wanted-state service with Reported, Pursuit and Search phases, an immediate search timer, per-character evidence records and lingering heat. The player HUD can display the wanted stars, current phase, search countdown and remaining heat.

The current framework exposes methods for future gameplay events to report an incident, begin pursuit, lose direct contact, renew pursuit and check a previously recorded evidence match. These are callable system hooks; automatic witness, CCTV, clothing or vehicle recognition is not connected yet.

The prototype deliberately blocks character switching during any unresolved wanted state, including the search phase. When the immediate search ends, wanted stars clear but recorded evidence and heat remain.

No police officer models, patrol vehicles, driving AI, arrest interactions or real-world police procedures are implemented by this sprint. The six response counts and search durations are temporary game-balancing values only.

## 6. Separate wanted level from lingering heat

The game must distinguish between an immediate pursuit and the information police retain afterwards.

**Wanted level**
- Measures how actively law enforcement is pursuing the protagonist now.
- Drives immediate response and pursuit intensity.
- Falls only when the incident has genuinely been escaped or resolved.

**Heat / identification**
- Measures what police or investigators know about the people involved.
- Can remain after the immediate chase ends.
- May include a description of face, clothing, vehicle, weapon, accomplice or recorded evidence.
- Can lead to a later stop, search or renewed pursuit if the protagonist is recognised.

A character switch must not clear evidence or heat from a shared incident. If more than one protagonist was involved, evidence may remain linked to each person.

## 7. Six-level escalation and consequences

The response should become more organised and difficult as the wanted level rises:

- **Lower levels:** investigation, warnings, stops and local patrol response.
- **Middle levels:** active foot and vehicle pursuits, coordinated units and wider searches.
- **Higher levels:** specialist response, road controls and more persistent pursuit pressure.
- **Maximum level:** an exceptional event with serious risk, difficult escape conditions and meaningful consequences.

The player should understand why the level rises. Consider the seriousness of the incident, witnesses, evidence, repeated offences, danger to the public and resistance to intervention. Do not make every minor mistake trigger an extreme response. Where appropriate, an officer may investigate, warn, issue a penalty or attempt an arrest before a full pursuit begins.

Possible consequences of being caught include arrest, mission interruption or failure, loss of selected carried cash/items, vehicle impoundment, fines or story consequences. The exact rules must be fair, clearly communicated and tested.

## 8. Escape, arrest and recovery

The future system should support:
- Breaking direct line of sight.
- Leaving the immediate search area.
- Police search activity after losing sight of the protagonist.
- Lingering heat and identification evidence.
- Clothing and vehicle recognition states.
- Arrest and escape outcomes.
- Loss, confiscation or recovery of selected money, items and vehicles.
- Impound or recovery costs where appropriate.
- Mission and relationship consequences when a protagonist is arrested or injured.

These are fictional game mechanics only. Mission design must not become real-world instructions for evading law enforcement.

## 9. Save data and technical requirements

The save system must eventually retain, separately for each protagonist:
- Unlock status and story progress.
- Current and last safe location.
- Health, skills and progression.
- Clothing and appearance.
- Money, inventory and owned items.
- Vehicles and ownership.
- Current activity and availability.
- Wanted level and heat/identification state.
- Relationships and important story consequences.

The shared world must also retain mission state, incidents involving multiple protagonists, evidence, police search state and important NPC/faction reactions.

The technical design should use:
- A protagonist registry.
- Separate per-character state records.
- A switching-eligibility service.
- A wanted/evidence service.
- Mission rules that can lock, permit or direct switching.

The UI must not be the only place where switching restrictions are enforced.

## 10. Future acceptance tests

The system is not complete until tests demonstrate that:
1. The player can unlock and switch between all three protagonists after the relevant story introductions.
2. Each protagonist retains a separate location, profile and progression.
3. Story missions can lock or direct switching correctly.
4. Switching is blocked during an active wanted pursuit or unresolved wanted state.
5. The game explains why switching is unavailable.
6. Switching never clears wanted status or evidence from an incident.
7. Police attention can remain after the immediate pursuit ends.
8. Wanted levels produce visibly different and tested response intensities.
9. Arrest, escape and recovery outcomes save correctly.
10. The system runs acceptably on the target development PC.

## 11. Delivery priority

This design is approved as a long-term requirement, but it is **not** part of Sprint 0 or the first vertical slice.

Implementation order:
1. Build and prove the Durban protagonist and core player systems.
2. Complete the first Durban CBD vertical slice.
3. Establish the wider Greater Durban world and story.
4. Design and implement the wanted/evidence foundation when the core world supports it.
5. Introduce the Cape Town and Gauteng protagonists with their future regional story arcs.
6. Implement and test the complete multi-protagonist switching system.

Plan for three protagonists in the architecture early. Keep the first playable experience focused on Durban.

## 12. Originality rule

Project Mzansi may learn from broad open-world design patterns, but must create its own character designs, biographies, dialogue, story progression, switching interface, wanted-star artwork, police logic, missions, audio, animation and visual effects.

Do not copy other games' assets, code, maps, character likenesses, dialogue, mission sequences, interface artwork or other protected expression.
