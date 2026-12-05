# Project Mzansi – Sprint 28: Greater Durban Landmark Control Points

**Status:** Landmark control-point register and validator committed. No landmark coordinates have been guessed or approved in this sprint.

## Objective

Create a reliable bridge between the real-world landmark atlas and the game map. Before placing signature buildings in the world, each landmark needs a reviewed WGS84 map point, a source URL and a clear verification status.

## P1 control points

The register starts with seven agreed anchors:

| Region | Landmark |
|---|---|
| CBD | Durban City Hall |
| CBD / beachfront | Moses Mabhida Stadium |
| Point | uShaka Marine World |
| Cato Manor | Cato Manor Heritage Centre / Intuthuko Junction |
| KwaMashu | Bridge City Shopping Centre |
| Umlazi | Umlazi Mega City |
| Umlazi | KwaMnyandu Shopping Centre / KwaMnyandu Station |

The addresses are copied from the existing landmark map reference. They are address references, not confirmed coordinate pins.

## Added files

- `data/geography/landmarks/greater_durban_landmark_control_points.csv` – editable source register with blank latitude/longitude fields.
- `tools/gis/validate_greater_durban_landmarks.py` – standard-library validation and GeoJSON exporter.
- `data/geography/qa/greater_durban_landmark_qa.json` – generated report location.
- `data/geography/game/greater_durban_landmarks.geojson` – verified points only; pending rows are excluded.

## Validation rules

- All seven required P1 anchors must be present exactly once.
- Region assignment must match the agreed control-point register.
- Latitude and longitude must be valid WGS84 values.
- Coordinates must fall within a broad Durban-area sanity envelope.
- Identical coordinate pins are flagged for review.
- A coordinate is exported only when its row has a source URL and is explicitly marked `verified`, `gis_verified` or `field_verified`.
- The report records pending pins, region counts, errors and straight-line distance from Durban City Hall when that point is verified.

The sanity envelope is not an official boundary. Straight-line distances are not driving distances. The tool does not geocode addresses, search the internet, infer coordinates or move any existing game assets.

## How to use it after GIS review

1. Open the CSV in a spreadsheet.
2. Use the official map/GIS source to establish each landmark's agreed map pin (prefer a representative entrance or public access point).
3. Enter latitude and longitude as WGS84 decimal degrees.
4. Record the source URL and the date/evidence in notes.
5. Set verification status to `gis_verified` only after checking the point against the source map.
6. Run:

```bash
python tools/gis/validate_greater_durban_landmarks.py
```

7. Review `data/geography/qa/greater_durban_landmark_qa.json`. Only accepted, verified points are written to the GeoJSON output.

## Acceptance

The tool is ready when the register can be validated and produces a clean GeoJSON containing only reviewed points. The geographical task itself remains pending until all seven points are genuinely verified and the four-region map is reviewed.

## Limitations

- Street addresses can cover a large property; they are not precise coordinates.
- The KwaMnyandu shopping-centre pin and railway-station pin should eventually be separate features.
- This control-point set is a small P1 anchor sample, not a complete landmark inventory.
- No exact building footprint, road route or municipal boundary is asserted.
- No Godot scene placement or engine test is included in Sprint 28.
