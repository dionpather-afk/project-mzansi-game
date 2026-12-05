# Project Mzansi – Sprint 5: Living World Foundations

**Status:** Lightweight pedestrian prototype committed; local movement and collision validation pending.

## Goal

Introduce a small number of pedestrians who move through the first CBD block, making the environment feel less empty without expensive crowd simulation.

## Files

- `scenes/characters/pedestrian.tscn` – simple capsule pedestrian placeholder.
- `scripts/characters/pedestrian.gd` – low-cost waypoint walking behaviour.
- Main scene – three pedestrian instances placed on the pavements.

## Current behaviour

- Each pedestrian follows a short loop of fixed local waypoints.
- Movement uses basic CharacterBody3D collision and gravity.
- Pedestrian count is deliberately small for the 8 GB target PC.
- Models are placeholders; no real person is depicted.

## Not included

Animations, dialogue, complex schedules, traffic simulation, crowd avoidance, police reactions and detailed pedestrian routines.

## Validation pending

- [ ] Confirm pedestrians stay on the pavements.
- [ ] Confirm routes loop without stopping or falling through.
- [ ] Check pedestrian/player collision behaviour.
- [ ] Measure performance with player and vehicle active.
