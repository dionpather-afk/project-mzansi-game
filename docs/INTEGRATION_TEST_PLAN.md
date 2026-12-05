# Project Mzansi – Sprint 12: Full Integration and Acceptance Test Plan

**Status:** Planned test pass. No test is marked passed until executed in Godot on the target PC.

## Test order

### 1. Project foundation
- [ ] Open the project in the pinned Godot 4.7 stable editor.
- [ ] Confirm the main scene imports and starts.
- [ ] Check the Output and Debugger panels for errors.

### 2. Player
- [ ] Walk, run and jump in all directions.
- [ ] Test mouse-look and camera pitch limits.
- [ ] Check floor, pavement and building collisions.
- [ ] Check player movement around NPCs and the vehicle.

### 3. Durban prototype block
- [ ] Check roads, pavements, buildings and props render.
- [ ] Confirm the player and vehicle remain grounded.
- [ ] Check camera clipping around buildings.
- [ ] Record frame rate and memory behaviour.

### 4. Vehicle
- [ ] Enter only when close enough.
- [ ] Accelerate, reverse, steer and brake.
- [ ] Check collisions against buildings and pavement edges.
- [ ] Exit only when stopped.
- [ ] Confirm player and camera restore correctly.

### 5. Pedestrians and interaction
- [ ] Confirm pedestrians follow their routes.
- [ ] Confirm they remain on the walkable pavement.
- [ ] Speak to each nearby pedestrian.
- [ ] Confirm interaction ends outside range.

### 6. Story and mission
- [ ] Test both opening choices in separate fresh runs.
- [ ] Confirm each choice changes the time limit and reward.
- [ ] Complete the delivery.
- [ ] Allow the timer to expire and retry.
- [ ] Confirm mission status is displayed correctly.

### 7. Economy and persistence
- [ ] Confirm parcel inventory changes at pickup and delivery.
- [ ] Confirm reward money is added.
- [ ] Save with F5 and load with F9.
- [ ] Close and reopen the game, then load the saved state.
- [ ] Test missing or invalid save file behaviour.

### 8. Pause and usability
- [ ] Pause and resume with Escape.
- [ ] Confirm world simulation stops while paused.
- [ ] Confirm mouse capture changes correctly.
- [ ] Confirm save/load controls work.

### 9. Final review
- [ ] Fix all release-blocking issues.
- [ ] Record known non-blocking issues.
- [ ] Review licences and credits.
- [ ] Review performance on the target Dell.
- [ ] Product Owner accepts or rejects the demo candidate.

## Test result record

Record Godot version, PC configuration, date, test result, issues found, fixes committed and final acceptance decision. A failed check must remain visible until fixed and retested.
