# Project Mzansi – Greater Durban Road Reference Atlas

**Version:** 0.1  
**Status:** Initial verified sample – not a complete road inventory  
**Reference source:** eThekwini Municipality public GIS road feature layer  
**Purpose:** Preserve real road names and local geography for the first Greater Durban game world.

## 1. Important accuracy rule

The road names below are examples returned by queries to the municipal GIS road layer. They are not a complete list, and this document does not yet prove every road's exact route, connection, direction or current condition. The municipal metadata itself warns that data accuracy is not guaranteed. We must check geometry, junctions and current street signage before treating any route as final.

The municipal GIS service is a reference source, not permission to redistribute its data in a commercial game. Confirm applicable terms with the municipality before shipping any copied or derived dataset. Rebuilding the road network as original game geometry is the intended approach.

## 2. First road records checked

### 2.1 Durban CBD, beachfront and Point

The municipal road query returned the following named records in the Durban district:

| Road name returned by GIS | Locality / suburb field | Notes |
|---|---|---|
| Lower Marine | North Beach | Municipal label returned as LOWER MARINE PRDE |
| Molyneux Road | North Beach | Municipal road record |
| John McIntyre Road | North Beach | Municipal road record |
| Playfair Road | North Beach | Municipal road record |
| Sandile Thusi Road | North Beach | Alternate name recorded as Argyle |
| Nathaniel Isaacs Crescent | North Beach | Municipal road record |
| Sol Harris Crescent | North Beach | Municipal road record |
| Sylvester Ntuli | North Beach | Alternate name recorded as Brickhill S |
| Timeball Boulevard | Point | Municipal road record |
| Quayside Road | Point | Municipal road record |
| Canal Quay Road | Point | Municipal road record |
| South Beach Avenue | Point | Municipal road record |
| Shepstone Street | Point | Municipal road record |
| Browns Road | Point | Municipal road record |
| Signal Road | Point | Municipal road record |
| Prince Street | Point | Municipal road record |

These are confirmed as named records in the queried layer, not a complete CBD street map. Continue extracting the CBD grid, including the central business district, Warwick and transport interchange.

### 2.2 Cato Manor / Umkhumbane

The municipal query returned local road records in Wiggins and Bonela, including:

- Fisabar – Wiggins
- Mambambo – Wiggins
- Phumula – Wiggins
- Zama Zama – Wiggins
- Nubian – Wiggins
- Carnforth – Bonela
- Carlow – Bonela
- Neptune – Bonela
- Raymond – Bonela

Some municipal road records in this area use numeric identifiers rather than familiar street names. Do not invent replacement names. Preserve official names where present and use a neutral road identifier in the development dataset where the municipal record is numeric.

The exact Cato Manor neighbourhood boundary and the major connecting routes still require a dedicated GIS extraction and map review.

### 2.3 KwaMashu and Bridge City

The municipal road query returned these named records in the KwaMashu district:

- Queen Nandi Road – suburb field KwaMashu-B
- Mangosuthu Road – suburb field KwaMashu-F
- Bridge City – recorded as a road feature in the Bridge City suburb

The municipal spatial framework identifies Bridge City and KwaMashu as key northern urban nodes. The next extraction must map the full section street network and the real road connections between KwaMashu, Bridge City, Inanda, Ntuzuma, Phoenix and the CBD. Do not assume a direct route unless the geometry confirms it.

### 2.4 Umlazi

The municipal road query returned:

- Griffiths Mxenge – suburb field Umlazi-V
- Griffiths Mxenge E – suburb field Umlazi-V
- Griffiths Mxenge W – suburb field Umlazi-V

The next extraction must map the wider road network across Umlazi's named sections, local nodes and links towards Isipingo and the CBD. Do not treat Griffiths Mxenge as the only road in the area.

## 3. Major routes and places to map next

These are priority search targets for the next GIS extraction and verification pass, not all yet confirmed by the road query in this atlas:

- N2 and N3
- M4 coastal route
- M7 / Edwin Swales Drive
- M10 / Harry Gwala Road
- R102
- Umgeni Road
- Berea Road
- Dr Pixley ka Isaka Seme Street
- West Street / current official street name
- Warwick Junction and Durban Station
- Durban Port / Point
- Moses Mabhida Stadium and beachfront
- Bridge City and KwaMashu rail stations
- Umlazi Mega City, KwaMnyandu and Umlazi rail stations
- Mangosuthu University of Technology
- Cato Manor community and transport nodes

For every target, record the exact municipal name, alternate name (if present), road type, suburb, district, geometry and source date. Where names have changed, keep both the current official name and commonly used historic name as separate fields.

## 4. Required map layers

The Greater Durban road atlas should ultimately contain:

1. Road centre-lines with municipal road names and road types.
2. Suburb and township section boundaries.
3. Major route classifications and road ownership.
4. Rail lines, stations and public transport nodes.
5. Rivers, coastline, bridges, steep slopes and other physical barriers.
6. Civic, cultural, sports, education, health and community landmarks.
7. A separate confidence field: verified, cross-checked, approximate or unresolved.

## 5. Source services

- eThekwini Roads MapServer: https://gis.durban.gov.za/server/rest/services/MapServices/Roads/MapServer
- eThekwini external cadastral service: https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer
- Roads feature layer: https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3
- Suburbs feature layer: https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/19
- eThekwini 2026–2027 Spatial Development Framework: https://economic.durban.gov.za/uploads/0000/14/2026/06/18/final-sdf-2026-2027.pdf

## 6. Next GIS work

- Extract the full CBD, beachfront, Point and Warwick road network.
- Extract the complete road network for Cato Manor and its neighbouring connectors.
- Extract the complete KwaMashu section and Bridge City road network.
- Extract the complete Umlazi section road network.
- Query road geometry in a consistent coordinate system and preserve source attributes.
- Build a single connected Greater Durban overview and separate regional detail maps.
- Check key junctions and routes against a second mapping source and municipal planning maps.
- Record licence terms and the date of each data extraction.

## 7. Acceptance rule

A road is not marked geographically verified merely because its name appears in a table. It must have a valid mapped geometry, correct locality, checked connections and a recorded source. All approximations must remain visibly labelled as approximations until checked.


## 8. Priority corridor follow-up

The address anchors and region-by-region road-corridor worklist are now in [Greater Durban Landmark Map and Priority Road Corridors](DURBAN_LANDMARK_MAP_AND_PRIORITY_CORRIDORS.md). Key additions include the Cato Manor Heritage Centre's official approach directions via the Mayville turnoff, Cato Manor Road and Francois Road, and the KwaMnyandu Shopping Centre's confirmation that the M30 / Griffiths Mxenge Highway runs through Umlazi and links to higher-mobility routes including the N2 and M4.

The actual road-line geometries remain pending export. These road names and route clues must not be treated as a completed connected road graph until the municipal geometry has been extracted and checked.

## Official eThekwini GIS road geometry source (Sprint 22 research)

- Roads layer: https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3
- Geometry: polyline; query supports JSON and GeoJSON; service-wide count observed: 31,273 features.
- Useful fields include ROAD_NAME, ROAD_TYPE, ROAD_LABEL, ALT_NAME, SUBURB, DISTRICT, PLAN_UNIT, PU_CLUSTER, ROAD_STAT and LENGTH_M.
- Sprint 22 initial extraction counts: CBD/Point 227; Cato Manor/Bonela/Wiggins/Chesterville/Mayville 279; KwaMashu district 782; Umlazi district 2,136; total 3,424 features.
- A sample query returned named CBD line geometry including Jonsson Lane and Cross Street. The extraction tool requests WGS 84 / EPSG:4326 output.
- Extraction script: `tools/gis/download_greater_durban_roads.py`.
- The complete selected-area GeoJSON has not yet been downloaded or validated. Do not treat the provisional Sprint 21 graph as real Durban road geometry.
