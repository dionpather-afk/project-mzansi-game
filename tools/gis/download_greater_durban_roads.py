#!/usr/bin/env python3
"""Download the selected Greater Durban road areas from the public eThekwini ArcGIS REST layer.

Uses only Python's standard library. Run manually when an internet-connected Python
environment is available. Output is GeoJSON in WGS84 longitude/latitude.
"""
from __future__ import annotations

import json
import time
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import Request, urlopen

LAYER_URL = (
    "https://gis.durban.gov.za/server/rest/services/"
    "WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3/query"
)
PAGE_SIZE = 1000
OUT_DIR = Path("data/geography/source")

AREAS = {
    "durban_cbd_point": (
        "SUBURB IN ('CBD','NORTH BEACH','SOUTH BEACH','POINT',"
        "'DURBAN BEACH FRONT','WARWICK')"
    ),
    "cato_manor": (
        "SUBURB IN ('CATO MANOR','BONELA','WIGGINS','CHESTERVILLE','MAYVILLE')"
    ),
    "kwamashu_bridge_city": "DISTRICT = 'KWAMASHU'",
    "umlazi": "DISTRICT = 'UMLAZI'",
}

OUT_FIELDS = (
    "OBJECTID,ROAD_ID,ROAD_NAME,ROAD_TYPE,ROAD_LABEL,ALT_NAME,"
    "SUBURB,DISTRICT,PLAN_UNIT,PU_CLUSTER,ROAD_STAT,LENGTH_M"
)


def fetch_page(where: str, offset: int) -> dict:
    params = {
        "where": where,
        "outFields": OUT_FIELDS,
        "returnGeometry": "true",
        "outSR": "4326",
        "f": "geojson",
        "orderByFields": "OBJECTID ASC",
        "resultOffset": str(offset),
        "resultRecordCount": str(PAGE_SIZE),
    }
    url = LAYER_URL + "?" + urlencode(params)
    request = Request(url, headers={"User-Agent": "ProjectMzansi-GIS-Research/1.0"})
    with urlopen(request, timeout=90) as response:
        payload = json.loads(response.read().decode("utf-8"))
    if "error" in payload:
        raise RuntimeError(json.dumps(payload["error"], ensure_ascii=False))
    return payload


def download_area(name: str, where: str) -> list[dict]:
    features: list[dict] = []
    offset = 0
    while True:
        page = fetch_page(where, offset)
        batch = page.get("features", [])
        if not batch:
            break
        features.extend(batch)
        print(f"{name}: received {len(features)} road features")
        offset += len(batch)
        if len(batch) < PAGE_SIZE and not page.get("exceededTransferLimit", False):
            break
        time.sleep(0.15)
    return features


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    all_features: dict[int, dict] = {}
    area_counts: dict[str, int] = {}

    for name, where in AREAS.items():
        features = download_area(name, where)
        area_counts[name] = len(features)
        path = OUT_DIR / f"{name}.geojson"
        path.write_text(
            json.dumps(
                {"type": "FeatureCollection", "features": features},
                ensure_ascii=False,
                separators=(",", ":"),
            ),
            encoding="utf-8",
        )
        for feature in features:
            properties = feature.get("properties", {})
            object_id = properties.get("OBJECTID", feature.get("id"))
            if object_id is not None:
                all_features[int(object_id)] = feature

    merged = sorted(
        all_features.values(),
        key=lambda item: int(item.get("properties", {}).get("OBJECTID", item.get("id", 0))),
    )
    (OUT_DIR / "greater_durban_roads.geojson").write_text(
        json.dumps(
            {"type": "FeatureCollection", "features": merged},
            ensure_ascii=False,
            separators=(",", ":"),
        ),
        encoding="utf-8",
    )

    metadata = {
        "source": LAYER_URL.rsplit("/query", 1)[0],
        "source_layer": "Roads (MapServer layer 3)",
        "source_publisher": "eThekwini Municipality GIS",
        "extracted_at_utc": datetime.now(timezone.utc).isoformat(),
        "output_coordinate_system": "WGS 84 (EPSG:4326), longitude/latitude",
        "areas_and_counts": area_counts,
        "unique_merged_feature_count": len(merged),
        "fields": OUT_FIELDS,
        "filters": AREAS,
        "notes": [
            "This is source road geometry, not yet simplified or converted to game-space coordinates.",
            "Review geometry, duplicates, connectivity, road naming and local alignment before game import.",
            "The area filters are explicit selections; confirm boundaries and add any missing adjacent suburbs during map QA.",
        ],
    }
    (OUT_DIR / "greater_durban_roads_metadata.json").write_text(
        json.dumps(metadata, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(json.dumps(metadata, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
