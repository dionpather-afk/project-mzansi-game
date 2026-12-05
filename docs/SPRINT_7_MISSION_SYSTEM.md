# Project Mzansi – Sprint 7: Mission System

**Status:** First objective flow committed; local gameplay and retry validation pending.

## Mission: A Helpful Delivery

An original, non-violent starter activity for the Durban prototype.

1. The task appears when the game starts.
2. Walk to the pickup marker and press E.
3. Carry the parcel to the drop-off marker and press E.
4. Complete the task before the three-minute timer expires.
5. Receive a prototype R250 reward message.
6. If time expires, press R to retry.

## Files

- `scripts/missions/mission_manager.gd` – mission states, timer, completion, failure and retry.
- `scripts/missions/mission_target.gd` – proximity objective marker.
- `scenes/missions/mission_target.tscn` – reusable marker scene.
- Main scene – pickup/drop-off markers and mission manager.

## Important limitation

The R250 reward is currently displayed as a mission result only. Persistent player money and inventory are planned for Sprint 9; this sprint does not yet deposit or save money.

## Validation pending

- [ ] Reach pickup and press E.
- [ ] Confirm objective changes to delivery.
- [ ] Reach drop-off and press E.
- [ ] Confirm completion and reward message.
- [ ] Allow timer to expire and confirm failure.
- [ ] Press R and confirm retry.
