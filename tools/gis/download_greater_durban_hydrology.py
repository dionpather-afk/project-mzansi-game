#!/usr/bin/env python3
"""Download selected eThekwini rivers and coastal reference geometry as GeoJSON.

Uses public ArcGIS REST query endpoints and Python's standard library only.
The outputs are source references, not approved game assets or a final coastline.
"""
from __future__ import annotations
import json, time
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import Request, urlopen

SERVICE = "https://gis.durban.gov.za/server/rest/services/WebViewers/Environmental_Services_Publisher/MapServer"
OUT = Path("data/geography/hydrology/source")
LAYERS = {
    "rivers": {"id": 7, "fields": "OBJECTID,RIVER_NAME,MAJ_CAT,TYPE_,STATUS,EDIT_INFO,LENGTH"},
    "coastal_erosion_lines": {"id": 6, "fields": "OBJECTID,LENGTH,DRWGNUM,DRWGSHT,TYPE_"},
    "coastal_zone": {"id": 3, "fields": "*"},
}
PAGE_SIZE = 1000


def fetch_json(url: str) -> dict:
    request = Request(url, headers={"User-Agent": "ProjectMzansi-Hydrology-Research/1.0"})
    with urlopen(request, timeout=90) as response:
        payload = json.loads(response.read().decode("utf-8"))
    if "error" in payload:
        raise RuntimeError(json.dumps(payload["error"], ensure_ascii=False))
    return payload


def download_layer(name: str, config: dict) -> tuple[list[dict], dict]:
    layer_url = f"{SERVICE}/{config['id']}"
    metadata = fetch_json(layer_url + "?f=pjson")
    features, offset = [], 0
    while True:
        params = {
            "where": "1=1", "outFields": config["fields"],
            "returnGeometry": "true", "outSR": "4326", "f": "geojson",
            "orderByFields": "OBJECTID ASC", "resultOffset": str(offset),
            "resultRecordCount": str(PAGE_SIZE),
        }
        page = fetch_json(layer_url + "/query?" + urlencode(params))
        batch = page.get("features", [])
        if not batch:
            break
        features.extend(batch)
        print(f"{name}: {len(features)} features downloaded")
        offset += len(batch)
        if len(batch) < PAGE_SIZE and not page.get("exceededTransferLimit", False):
            break
        time.sleep(0.15)
    return features, {
        "layer_id": config["id"],
        "layer_name": metadata.get("name"),
        "geometry_type": metadata.get("geometryType"),
        "source_spatial_reference": metadata.get("extent", {}).get("spatialReference", {}),
        "output_crs": "EPSG:4326",
        "feature_count": len(features),
        "fields_requested": config["fields"],
        "max_record_count": metadata.get("maxRecordCount"),
    }


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    summary = {
        "source_service": SERVICE,
        "publisher": "eThekwini Municipality GIS",
        "downloaded_at_utc": datetime.now(timezone.utc).isoformat(),
        "outputs": {},
        "warning": "Source geometry requires geographic, attribution and reuse review. Coastal erosion lines are not a surveyed shoreline; coastal zone polygons are not ocean-water polygons."
    }
    for name, config in LAYERS.items():
        features, info = download_layer(name, config)
        output = OUT / f"greater_durban_{name}.geojson"
        output.write_text(json.dumps({"type": "FeatureCollection", "features": features},
                                     ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        info["output_file"] = str(output)
        summary["outputs"][name] = info
    (OUT / "hydrology_source_metadata.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(summary, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
