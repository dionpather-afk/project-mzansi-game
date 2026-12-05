# Sprint 13 – Greater Durban Connected World Framework

**Status:** Framework committed; local Godot validation and geographic validation pending.  
**Build approach:** Continue implementation before the deferred integration/test sprint.

## Goal

Move beyond a single CBD prototype block and establish the first connected Greater Durban world framework. The initial regional structure contains:

- Durban CBD / beachfront as the central starting area.
- Cato Manor / Umkhumbane to the west.
- KwaMashu / Bridge City to the north.
- Umlazi to the south.

## Implemented in this sprint

- Added `scripts/world/durban/greater_durban_world.gd`.
- Added `scenes/cities/durban/greater_durban_world.tscn`.
- Integrated the new world scene into `scenes/core/main.tscn`.
- Added provisional north, south and west arterial road surfaces.
- Added a lightweight local street layout and low-poly building clusters for Cato Manor, KwaMashu and Umlazi.
- Added visible region name markers.
- Kept geometry procedural and low-detail to suit the target 8 GB RAM / Intel Iris Xe development machine.

## Important geographic limitation

This is a **connected layout prototype**, not an accurate Durban map. Region centres, road lengths, road widths and building placements are provisional game-space values. They are not surveyed coordinates, real road geometry or verified travel distances.

The municipal GIS extraction, road-name/geometry review, coordinate reference system, map scale, coastline/terrain alignment and data licensing review remain outstanding. Do not describe the current prototype as a faithful geographic replica.

## Next build priorities

1. Establish a consistent world scale and coordinate reference workflow.
2. Replace provisional corridor lines with GIS-reviewed road centre-lines and intersections.
3. Improve each of the four regions with distinct neighbourhood patterns, landmarks, public transport and everyday places.
4. Add a world navigation/map data layer so missions and NPC routes can refer to named locations.
5. Keep streaming/region loading lightweight and suitable for the target PC.

## Not included yet

- Accurate municipal road geometry or terrain.
- Real building footprints or verified business placement.
- Traffic, taxis, buses, trains or pedestrians across the full region.
- Region streaming or loading boundaries.
- Final art, signage, audio or landmark models.
- Local play-test, performance profiling or release export.

## Acceptance status

The source files are committed. This sprint has **not** been opened or run in Godot. All scene/script compatibility and performance remain unverified until the deferred testing stage.
