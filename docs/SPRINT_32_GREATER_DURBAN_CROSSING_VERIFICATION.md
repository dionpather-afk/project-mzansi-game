# Sprint 32 – Greater Durban Crossing Verification System

**Status:** Human-review workflow, controlled classification, validation and verified-only GeoJSON export committed. No candidate has been reviewed or approved in this sprint.

## Objective

Turn Sprint 31's geometric road/river intersections into a controlled review process. The tool must never assume a bridge exists merely because two GIS lines cross.

## Delivered

- `tools/gis/verify_greater_durban_crossings.py`
  - Python standard library only.
  - Reads Sprint 31's candidate CSV.
  - Creates a review CSV without overwriting an existing review file.
  - Requires the reviewer to preserve source IDs, road/river names and candidate coordinates.
  - Supports controlled classifications: bridge, culvert, ford, tunnel, causeway, other crossing, or not a crossing.
  - Supports review states: verified, rejected, needs_review.
  - Requires evidence method, evidence URL, evidence access date and reviewer for verified records.
  - Requires a reason and reviewer for rejected records.
  - Checks dates, URL format, WGS84 coordinates and optional non-negative measurements.
  - Prevents bridge-specific measurements being entered for non-bridge crossing types.
  - Exports only valid, explicitly verified records to `greater_durban_verified_crossings.geojson`.
  - Writes a QA report showing verified, rejected, pending and invalid records.
- The verified GeoJSON is a point registry, not bridge geometry. It does not create bridge decks, meshes, road links or water collision.

## Run instructions

First complete Sprint 31 source extraction and candidate generation. Then run:

```bash
python tools/gis/verify_greater_durban_crossings.py
```

On the first run it creates:

`data/geography/bridges/greater_durban_crossing_review.csv`

Open that CSV in a spreadsheet editor. Review each candidate against suitable evidence and fill only the review columns. Keep the source identity and coordinate columns unchanged. Save the CSV, then run the command again.

Outputs:
- `data/geography/bridges/greater_durban_verified_crossings.geojson`
- `data/geography/bridges/greater_durban_crossing_verification_qa.json`

## Review rules

- A candidate is not verified just because it appears on a map.
- Prefer authoritative municipal records, engineering/survey documents, reliable dated imagery or field evidence.
- A single ambiguous image is not enough to confirm bridge type or dimensions.
- Do not guess span, deck elevation, clearance or width. Leave unknown measurements blank.
- Do not mark a candidate verified if its source geometry, location or structure type is uncertain.
- A rejected candidate must be explained; it is not silently deleted.
- The output includes only records marked verified that pass all validation checks.

## Limitations

- This is a review and data-quality workflow, not automated visual recognition or a substitute for engineering inspection.
- Evidence URLs and reviewer declarations are recorded, not independently authenticated by the script.
- It does not infer bridge dimensions, load limits, structural condition, flood resilience, water depth, navigation clearance or road restrictions.
- Candidate coordinates inherit the accuracy limits of Sprint 31's 2D intersection screening.
- The verified output is not yet connected to Godot and must not be treated as surveyed construction geometry.
- No actual candidates were reviewed in this sprint because the complete road/river downloads and screening run remain pending.

## Acceptance criteria

- [x] Generate a non-destructive review template from Sprint 31 candidates.
- [x] Validate reviewer status and crossing classifications.
- [x] Require traceable evidence and reviewer details for verified records.
- [x] Protect source identity and candidate coordinates from accidental edits.
- [x] Export only valid verified crossings to GeoJSON.
- [x] Report rejected, pending and invalid records separately.
- [ ] Run against real Greater Durban candidate data.
- [ ] Complete human verification for priority crossings in all four regions.
- [ ] Approve verified structures for future bridge/crossing construction.

## Next

Sprint 33 should establish bridge and crossing game-geometry preparation: convert only approved registry points into surveyed/verified road-connection work items, while leaving deck dimensions and elevations blank unless sourced.
