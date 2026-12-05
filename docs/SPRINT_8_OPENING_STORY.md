# Project Mzansi – Sprint 8: Opening Story Chapter

**Status:** Opening setup and meaningful first choice committed; local story/mission integration pending.

## Opening setup

The Durban protagonist receives a small request to deliver a parcel to a local community centre. This introduces the character to an ordinary community task and the first mission without relying on violence or stereotypes.

## Player choice

At the start, the player chooses one of two approaches:

1. **Help a neighbour first** – a more generous time window, with a smaller delivery reward.
2. **Prioritise the delivery** – a tighter time window, with a higher reward.

The choice is stored in the story manager and changes the first mission's timer and reward. It is a prototype consequence that can be referenced by later story content.

## Files

- `scripts/story/story_manager.gd` – opening setup, choice capture and consequence hand-off.
- `scripts/missions/mission_manager.gd` – applies selected time/reward settings.
- `project.godot` – number-key choice actions.
- Main scene – story manager node.

## Validation pending

- [ ] Confirm opening prompt appears.
- [ ] Press 1 and verify longer time / smaller reward.
- [ ] Restart and press 2; verify shorter time / higher reward.
- [ ] Confirm choice cannot be changed after selection.
- [ ] Complete or fail the delivery mission and review the consequence.
