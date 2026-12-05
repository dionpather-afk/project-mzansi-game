# Project Mzansi – Playable Characters, Character Switching and Wanted System

**Document version:** 1.0  
**Status:** Approved design direction – implementation deferred  
**Priority:** Core game design requirement  
**Implementation:** Not part of Sprint 0 or the first technical build unless separately prioritised by the Product Owner

## 1. Purpose

Define the long-term three-protagonist structure and the character-switching and police-response systems. The design takes broad lessons from modern open-world games. Project Mzansi must create its own original characters, stories, interface, rules, animations and implementation.

## 2. Three-protagonist identity and regional roots

The intended main playable cast is:

| Character | Regional identity | Cultural identity |
|---|---|---|
| Durban protagonist | Durban and KwaZulu-Natal | Black South African Zulu man |
| Cape Town protagonist | Cape Town and Western Cape | Coloured South African man |
| Gauteng protagonist | Gauteng | White South African man |

These are deliberate character identities and regional roots, not permission to reduce people to stereotypes. Each protagonist must be written as an individual with a name, family, history, personality, strengths, flaws, relationships, ambitions and personal story. Their language, accent, clothing, social circles and everyday experiences must be researched and portrayed with care and variety.

The Durban protagonist is the first character to be developed because Greater Durban is the first game world. The Cape Town and Gauteng protagonists and their regions belong to the longer-term game vision; they must not delay the establishment of a convincing, connected Greater Durban.

The three protagonists should eventually have intersecting stories and reasons to work together. Their connections must be established through original writing rather than copied character relationships from another game.

## 3. Character switching

The player should be able to switch between the three protagonists in suitable free-roam situations once each character has been introduced and unlocked.

The system should support three types of switching:

1. **Free switching:** The player chooses an available protagonist during normal free roam.
2. **Story-locked switching:** A mission or story scene temporarily requires one specific protagonist so the player experiences the intended point of view.
3. **Story-directed switching:** A mission automatically changes the controlled protagonist at a planned moment, or asks the player to switch to another protagonist to continue.

Switching should be meaningful, not just a menu trick:
- Each protagonist has a current location and an independent routine when not controlled.
- The inactive protagonists should continue believable activities where practical.
- Switching should show what the selected character is doing, rather than making every character wait motionless.
- Missions may make another protagonist available, place them in danger, or require a coordinated change of control.
- The game should communicate clearly when switching is unavailable and why.

### Police pursuit restriction

**Project Mzansi rule:** The player cannot switch away from a protagonist who is actively being pursued by police. For the initial design, switching is also locked while that protagonist has an unresolved active wanted state, including the search/evade phase. The player must deal with the incident and clear the pursuit first.

This is a deliberate game rule.

A future design review may consider tightly authored exceptions for story missions, but these must never become an easy way to erase a police pursuit.

## 4. Wanted, heat and police response

Project Mzansi should have a visible wanted-star indicator and a layered police-response system. The final number of levels and exact thresholds must be balanced through playtesting. A six-level structure is a useful benchmark to investigate, not a locked implementation decision.

The system should distinguish between:
- **No active attention:** No one has reported or identified the incident.
- **Heat / being noticed:** A witness, alarm, camera or other evidence source may have reported something, but a full pursuit has not necessarily started.
- **Wanted / active response:** Police have enough information to respond and search for the suspect.
- **Active pursuit:** Police have identified or located the protagonist and are chasing or confronting them.
- **Search / evasion:** Police have temporarily lost sight but are still looking for the suspect.
- **Cleared:** The search has ended and the wanted state is removed.

### Evidence and identification

Police response should be based on what the world can reasonably know, not magical knowledge of the player's exact location.

Potential sources of information include:
- Witnesses reporting what they actually saw.
- Shop, building and traffic/security cameras where appropriate.
- Alarms and emergency calls.
- Descriptions of clothing, masks, physical appearance and companions.
- Vehicle make, colour, registration or other identifying features where the game supports them.
- Whether the suspect is seen again during the search.

The player should have fair, understandable ways to reduce identification, such as leaving the area, changing clothing, changing vehicles, separating from companions or avoiding further witnesses. These are fictional game mechanics, not real-world evasion instructions.

## 5. Wanted-level consequences

As the wanted level rises, police response should become more organised and difficult to escape. Possible stages for balancing:

| Level | Intended gameplay pressure |
|---|---|
| 1 | Local report or minor police attention; a chance to stop, explain or escape |
| 2 | Active local pursuit; more officers respond and search |
| 3 | Coordinated pursuit; roadblocks or additional patrol support may appear |
| 4 | Wider area response; specialist police support and stronger search pressure |
| 5 | Major incident response; multiple units, wider road controls and sustained search |
| 6 | Highest escalation; exceptional law-enforcement response and very difficult escape |

This table is a starting design proposal only. Police units, equipment, tactics, response times and legal consequences must be researched and fictionalised appropriately for the South African setting. Do not copy American police agencies or assume US procedures apply in South Africa.

Possible consequences of being caught include arrest, mission failure or interruption, loss of carried cash, vehicle impoundment, fines or other story/gameplay consequences. The exact rules must be fair, communicated to the player and tested. Do not punish the player arbitrarily.

## 6. South African setting and authenticity

The police and wanted system must feel grounded in the South African world being portrayed. Research the relevant local context before designing police vehicles, uniforms, terminology, emergency services, dispatch behaviour or legal consequences. Use fictional agencies or clearly fictionalised representations where needed.

The system must work across the planned regions without assuming that Durban, Cape Town and Gauteng are identical. Local geography, roads, population density, transport, camera coverage and community context should affect how a pursuit plays.

## 7. Design principles

- Player freedom balanced with clear story restrictions.
- No switching to erase an active police consequence.
- Inactive protagonists continue to feel like people with their own lives.
- Police should react to evidence and information, not omniscience.
- Escalation should be understandable and proportionate.
- Players should have more than one fair way to resolve a pursuit.
- Character identities must be respectful, specific and fully developed.
- All characters, missions, dialogue, UI, art and systems must be original.

## 8. Implementation status

**Not built. Not scheduled for the first vertical slice.**

This document records the approved long-term direction so it is not lost while Sprint 0 and the first Durban prototype focus on foundations. Before implementation, create detailed character biographies, unlock progression, switching UI/flow, wanted-state logic, police AI states, save data, mission exceptions and test cases.

## 9. Benchmark research

- Switching between protagonists is not unrestricted in every story situation; some sections lock the player to a character, some missions allow switching, and some direct a switch.
- The inactive protagonist has their own routine rather than simply waiting.
- The wanted system considers witnesses and reports, and the police can use descriptions such as clothing and vehicles when searching.
- Players have options to reduce recognition and escape; the wanted system is more evidence- and context-aware than a simple automatic response to every crime.


References:

