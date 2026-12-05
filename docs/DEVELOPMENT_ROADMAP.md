# Project Mzansi – Development Roadmap

**Document version:** 1.7  
**Status:** Build-ahead approach approved; prototype implementation through Sprint 11 committed; full integration and local testing deferred to Sprint 12  
**Sprint duration:** One week is a planning assumption, not a fixed promise.

## Delivery approach

Work in small, reviewable steps. Product Owner has approved a build-ahead sequence: continue implementing the planned sprints before the first full local play-test. Keep every sprint labelled as implemented-but-unverified until it is run in Godot. After the planned build is assembled, perform a dedicated integration, bug-fix and performance test pass. A milestone is not technically validated merely because files have been created.

The [Master Game Features Register](MASTER_GAME_FEATURES_REGISTER.md) is the product checklist for feature scope, priorities and acceptance checks. Keep it updated as decisions are made. A planned feature is not a completed feature.

## Sprint 0 – Foundation

- Confirm repository privacy and access.
- Establish project documentation and working rules.
- Confirm the development PC specifications and available storage.
- Verify that the proposed free tools can be installed and used.
- Create a prioritised backlog and asset licence register.
- Establish backup and change-control rules.
- Confirm Greater Durban as the first complete world scope: CBD/beachfront, Cato Manor, KwaMashu and Umlazi.
- Establish the geographical master plan and authoritative GIS/planning sources.
- Identify the road, suburb, contour and transport layers needed for detailed mapping.
- Record unverified geography and data-licensing questions.
- Record the long-term three-protagonist, character-switching and wanted-system requirements without beginning implementation.
- Establish the master game features register.

**Exit check:** The project is organised, the toolchain is verified, the four-region Greater Durban scope and long-term character requirements are documented, the feature register is established, and the first technical test can begin. Detailed GIS extraction remains a tracked task until completed.

## Sprint 1 – Game foundation

**Status:** Project scaffold committed to GitHub; local Godot validation is still required.

- [x] Create the Godot project configuration.
- [x] Establish the initial scene and script structure.
- [x] Add basic project settings and keyboard input actions.
- [x] Add a lightweight 3D boot scene and startup confirmation.
- [ ] Install/confirm Godot 4.x on the target PC.
- [ ] Open the project, run the main scene and confirm there are no parse/resource errors.
- [ ] Record the Godot version and test result.

**Exit check:** The project opens and runs on the target PC, displays the Sprint 1 status screen and prints the startup confirmation. See [Sprint 1 – Game Foundation](SPRINT_1_GAME_FOUNDATION.md).

## Sprint 2 – Player

**Status:** Prototype files committed; local testing pending. Sprint 1 local validation remains outstanding.

- [x] Create a temporary capsule player character.
- [x] Implement walking, running, jumping and gravity.
- [x] Add a third-person spring-arm camera.
- [x] Add a simple test arena with floor collision.
- [x] Add mouse-look with pitch limits and mouse capture toggle.
- [ ] Open and run the prototype in Godot on the target PC.
- [ ] Test movement, jumping, mouse-look, camera follow and collision; fix any errors.

See [Sprint 2 – Player Movement](SPRINT_2_PLAYER_MOVEMENT.md).

## Sprint 3 – First Durban environment

- Build a compact fictionalised CBD test area.
- Add a small road, pavements, buildings and street props.
- Add basic lighting and navigation space.
- Check performance.

## Sprint 4 – First vehicle

- Add one original or properly licensed test vehicle.
- Implement entry and exit.
- Implement steering, acceleration and braking.
- Add a basic driving camera.

## Sprint 5 – Living world

- Add a small number of pedestrians.
- Add simple pedestrian movement and reactions.
- Test basic traffic or local transport presence if performance allows.
- Keep activity believable and respectful.

## Sprint 6 – Interaction

- Add interaction prompts.
- Allow the player to speak to a character.
- Add a simple dialogue flow.
- Add interaction with at least one world object.

## Sprint 7 – Mission system

- Add mission start, objective tracking and completion.
- Add failure/retry behaviour.
- Add a basic reward.
- Test mission state changes.

## Sprint 8 – Opening story chapter

- Introduce the main character and opening situation.
- Add the first story characters and clues.
- Add a meaningful player choice.
- Record any consequence needed by later missions.

## Sprint 9 – Economy and saving

- Add basic money and inventory.
- Connect mission rewards to the economy.
- Implement save and load.
- Test progress persistence after closing and reopening the game.

## Sprint 10 – Polish and reliability

- Improve controls, UI, audio and feedback.
- Fix priority bugs.
- Test performance and stability.
- Prepare controller support where practical.

## Sprint 11 – Demo preparation

- Run a full test of the vertical slice.
- Fix release-blocking issues.
- Prepare a build and simple player instructions.
- Review third-party licences and credits.
- Obtain Product Owner approval before any public upload or announcement.

## Sprint 12 – Full integration and acceptance\n\n**Status:** Planned; this is the deferred test and fix sprint approved by the Product Owner.\n\n- [ ] Open the complete project in Godot on the target Dell.\n- [ ] Test every scene, script, resource reference and input action.\n- [ ] Test player, camera, collision, vehicle, pedestrians, interactions, story, mission, economy, save/load and pause.\n- [ ] Fix errors and repeat failed tests.\n- [ ] Check performance and memory use on the actual hardware.\n- [ ] Review asset rights, credits and release safety.\n- [ ] Present the demo candidate for Product Owner acceptance.\n\nSee [Sprint 12 – Integration Test Plan](INTEGRATION_TEST_PLAN.md).\n\n## Long-term systems after the first vertical slice

The following are recorded requirements, not commitments to implement in the initial prototype:
- Complete the three-protagonist cast and regional story arcs.
- Add free, story-locked and story-directed character switching.
- Give inactive protagonists independent routines and current activities.
- Prevent switching away from a protagonist during an unresolved police pursuit/wanted state.
- Build the evidence-aware wanted, heat, search, escape and escalating police-response systems.
- Test how wanted status, money, vehicles, missions and character state are saved.

See [Character Switching and Wanted System](CHARACTER_SWITCHING_AND_WANTED_SYSTEM.md) for the design baseline and the [Master Game Features Register](MASTER_GAME_FEATURES_REGISTER.md) for feature IDs and acceptance checks.

## Greater Durban world expansion after the vertical slice

Once the CBD vertical slice proves the technology, build the wider world in this order:

1. Cato Manor / Umkhumbane and its western connections.
2. KwaMashu and its northern connections.
3. Umlazi and its southern connections.
4. Integrate and test all four regions as one Greater Durban world.

This regional build sequence does not remove any of the four regions from the agreed first-world scope.

## Deferred integration and test pass\n\nAt the Product Owner's direction, continue building through Sprint 11 before the first full local test session. Sprint 12 is reserved for integration, testing, bug fixes and acceptance. Do not describe any unrun feature as working or complete.\n\n## Important planning limits

This roadmap targets a playable starting point and a staged path to a detailed Greater Durban world, not an immediate full-scale commercial production. Sprint duration and feature scope may change after the first hardware and engine tests. Do not commit to a release date until the work has been measured.
