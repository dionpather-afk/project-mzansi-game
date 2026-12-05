# Project Mzansi – Sprint 10: Polish and Reliability

**Status:** Basic pause overlay and input handling committed; full usability/performance checks pending.

## Current polish work

- Pause/resume with Escape.
- Pause overlay with control reminders.
- Mouse cursor is released while paused and captured again on resume.
- Pause overlay remains responsive while the game is paused.
- Save/load shortcuts remain available when unpaused; the pause screen reminds the player of them.

## Files

- `scripts/ui/pause_menu.gd`
- `scenes/ui/pause_menu.tscn`
- Main scene integration.
- Player controller no longer consumes Escape for mouse capture; Escape is reserved for pause.

## Further polish still required

- Animation blending and character animation.
- Better vehicle feel, wheel visuals and audio.
- Sound effects and original/licensed music.
- Improved HUD, prompts and accessibility settings.
- Controller support and remappable controls.
- Performance profiling and bug fixes on the target Dell.

## Validation pending

- [ ] Press Escape and confirm the game pauses.
- [ ] Press Escape again and confirm gameplay resumes.
- [ ] Confirm the mouse is visible while paused and captured after resume.
- [ ] Confirm player, NPCs and vehicle stop while paused.
- [ ] Check no input or UI errors occur.
