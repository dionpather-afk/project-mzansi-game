#!/usr/bin/env python3
"""Convert a projected ESRI ASCII elevation grid into small Godot terrain tiles.

Input must already be reprojected to EPSG:32736 (WGS 84 / UTM zone 36S).
Uses Python's standard library only. Does not download, reproject, smooth,
invent or repair elevation data.
"""
from __future__ import annotations
import argparse, json, math
from pathlib import Path


def read_ascii_grid(path: Path):
    with path.open("r", encoding="utf-8-sig") as handle:
        header = {}
        for _ in range(6):
            line = handle.readline()
            if not line:
                raise ValueError("ASCII grid ended before its six-line header.")
            parts = line.strip().split()
            if len(parts) != 2:
                raise ValueError(f"Invalid ASCII grid header line: {line.strip()}")
            header[parts[0].lower()] = parts[1]
        ncols, nrows = int(header["ncols"]), int(header["nrows"])
        cell = float(header["cellsize"])
        if ncols < 2 or nrows < 2 or not math.isfinite(cell) or cell <= 0:
            raise ValueError("Grid dimensions and cellsize must be positive; at least 2x2.")
        xll = float(header["xllcorner"]) if "xllcorner" in header else float(header["xllcenter"]) - cell / 2
        yll = float(header["yllcorner"]) if "yllcorner" in header else float(header["yllcenter"]) - cell / 2
        nodata = float(header.get("nodata_value", "-9999"))
        rows = []
        for row_index in range(nrows):
            line = handle.readline()
            if not line:
                raise ValueError(f"Grid is missing row {row_index + 1} of {nrows}.")
            values = [float(value) for value in line.split()]
            if len(values) != ncols or any(not math.isfinite(v) for v in values):
                raise ValueError(f"Grid row {row_index + 1} has invalid cell count or values.")
            rows.append(values)
        if any(line.strip() for line in handle):
            raise ValueError("Unexpected extra data after the declared grid rows.")
    return ncols, nrows, cell, xll, yll, nodata, rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="ESRI ASCII grid (.asc)")
    parser.add_argument("--output-dir", type=Path, default=Path("data/geography/terrain"))
    parser.add_argument("--crs", required=True, choices=["EPSG:32736"])
    parser.add_argument("--origin-easting", type=float, required=True)
    parser.add_argument("--origin-northing", type=float, required=True)
    parser.add_argument("--tile-samples", type=int, default=65)
    parser.add_argument("--vertical-scale", type=float, default=1.0)
    parser.add_argument("--nodata-fill", type=float, default=None)
    args = parser.parse_args()
    if not 3 <= args.tile_samples <= 257:
        parser.error("--tile-samples must be between 3 and 257.")
    if not all(math.isfinite(v) for v in (args.origin_easting, args.origin_northing, args.vertical_scale)) or args.vertical_scale <= 0:
        parser.error("Origin values must be finite and vertical scale must be positive.")
    if args.nodata_fill is not None and not math.isfinite(args.nodata_fill):
        parser.error("--nodata-fill must be finite.")

    ncols, nrows, cell, xll, yll, nodata, grid = read_ascii_grid(args.input)
    output_dir = args.output_dir
    output_dir.mkdir(parents=True, exist_ok=True)
    elevations = [v for row in grid for v in row if v != nodata]
    if not elevations:
        parser.error("Input grid contains no valid elevation samples.")

    step = args.tile_samples - 1
    tiles, skipped, max_slope = [], [], 0.0
    for row_start in range(0, nrows - 1, step):
        row_end = min(row_start + args.tile_samples, nrows)
        for col_start in range(0, ncols - 1, step):
            col_end = min(col_start + args.tile_samples, ncols)
            raw = [row[col_start:col_end] for row in grid[row_start:row_end]]
            has_nodata = any(v == nodata for row in raw for v in row)
            if has_nodata and args.nodata_fill is None:
                skipped.append({"row_start": row_start, "col_start": col_start, "reason": "NODATA present"})
                continue
            samples = [[args.nodata_fill if v == nodata else v for v in row] for row in raw]
            tile_min = min(v for row in samples for v in row)
            tile_max = max(v for row in samples for v in row)
            for r, row in enumerate(samples):
                for c, value in enumerate(row):
                    if c + 1 < len(row):
                        max_slope = max(max_slope, abs(samples[r][c + 1] - value) / cell)
                    if r + 1 < len(samples):
                        max_slope = max(max_slope, abs(samples[r + 1][c] - value) / cell)
            top_northing = yll + (nrows - row_start - 0.5) * cell
            tile_x = xll + (col_start + 0.5) * cell - args.origin_easting
            tile_z = -(top_northing - args.origin_northing)
            name = f"terrain_r{row_start:06d}_c{col_start:06d}.json"
            payload = {
                "format": "project-mzansi-heightfield-tile-v1",
                "source_file": args.input.name, "source_crs": args.crs,
                "horizontal_cell_size_metres": cell, "vertical_scale": args.vertical_scale,
                "tile_origin_game_x": tile_x, "tile_origin_game_z": tile_z,
                "width": len(samples[0]), "height": len(samples),
                "elevation_min_metres": tile_min, "elevation_max_metres": tile_max,
                "nodata_filled": has_nodata, "samples_metres_north_to_south": samples,
            }
            (output_dir / name).write_text(json.dumps(payload, separators=(",", ":"), allow_nan=False), encoding="utf-8")
            tiles.append({"file": name, "row_start": row_start, "col_start": col_start,
                          "width": len(samples[0]), "height": len(samples),
                          "game_x": tile_x, "game_z": tile_z,
                          "elevation_min_metres": tile_min, "elevation_max_metres": tile_max,
                          "nodata_filled": has_nodata})
    manifest = {
        "format": "project-mzansi-terrain-manifest-v1", "source_file": args.input.name,
        "source_crs": args.crs, "source_cell_size_metres": cell,
        "source_grid_width": ncols, "source_grid_height": nrows,
        "source_elevation_min_metres": min(elevations), "source_elevation_max_metres": max(elevations),
        "source_nodata_value": nodata, "game_origin_easting": args.origin_easting,
        "game_origin_northing": args.origin_northing, "vertical_scale": args.vertical_scale,
        "tile_samples": args.tile_samples, "generated_tile_count": len(tiles),
        "skipped_tile_count": len(skipped), "maximum_adjacent_slope_ratio": max_slope,
        "tiles": tiles, "skipped_tiles": skipped,
        "warning": "Geographic acceptance requires independent CRS, origin, vertical datum, coverage and map-alignment review."
    }
    (output_dir / "terrain_manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2, allow_nan=False), encoding="utf-8")
    print(json.dumps({"generated_tile_count": len(tiles), "skipped_tile_count": len(skipped),
                      "elevation_min_metres": min(elevations), "elevation_max_metres": max(elevations),
                      "maximum_adjacent_slope_ratio": max_slope,
                      "manifest": str(output_dir / "terrain_manifest.json")}, indent=2))


if __name__ == "__main__":
    main()
