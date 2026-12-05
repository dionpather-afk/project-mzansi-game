# Project Mzansi – Greater Durban Landmark Map and Priority Road Corridors

**Version:** 0.1  
**Status:** First anchor register created; road geometry export still pending  
**Scope:** Durban CBD/beachfront, Cato Manor/Umkhumbane, KwaMashu/Bridge City and Umlazi  
**Purpose:** Give the world-building team a practical set of real destinations and key roads to place first.

## 1. Mapping rule

We are not reproducing every street or every building. We are mapping the roads and destinations that make the city recognisable and that connect the four agreed regions into one believable driving world.

- Use real names and real locations when supported by reliable public sources.
- Prioritise the main road corridors, major intersections and local access streets around important places.
- Keep the correct relative geography and route continuity.
- Fill less important areas with simplified but believable street networks and original building assets.
- Do not draw a route as confirmed until its road geometry and junctions have been checked.
- Keep a confidence label for each item: **verified name/address**, **route to validate**, **approximate**, or **unresolved**.

## 2. First map anchors

The following addresses are suitable as first-pass map search anchors. They are not yet survey-grade game coordinates. The game map team must geocode each address against the municipal GIS and check the entrance/footprint before final placement.

| Region | Landmark / place | Map search address | Priority | Evidence / status |
|---|---|---|---|---|
| CBD | Durban City Hall | Durban City Hall, Dr Pixley ka Isaka Seme Street, Durban Central, Durban, South Africa | P1 | Real landmark; exact entrance/footprint to confirm in GIS |
| CBD / beachfront | Moses Mabhida Stadium | 44 Isaiah Ntshangase Road, Stamford Hill, Durban, South Africa | P1 | Business/place listing gives street address; map point to verify |
| Point | uShaka Marine World | 1 King Shaka Avenue, Point, Durban, South Africa | P1 | Place listing gives street address; map point to verify |
| Cato Manor | Cato Manor Heritage Centre / Intuthuko Junction | 750 Francois Road, Cato Manor, Durban, South Africa | P1 | Official Local History Museums page gives address |
| KwaMashu | Bridge City Shopping Centre | Station Road, KwaMashu, Durban, South Africa | P1 | Retailer store locator identifies Bridge City Shopping Centre on Station Road; exact centre entrance to verify |
| Umlazi | Umlazi Mega City | 50 Griffiths Mxenge Highway, Umlazi V, Durban, South Africa | P1 | Centre website and Durban Tourism give address |
| Umlazi | KwaMnyandu Shopping Centre / KwaMnyandu Station | 341 Griffiths Mxenge Highway, Umlazi D, Durban, South Africa | P1 | Municipal listing gives address; centre website confirms adjacent rail, bus and taxi node |

### Map pin status

- These seven anchors cover all four agreed regions.
- The addresses are location search references, not coordinates copied from a map provider.
- Before production placement, record WGS84 latitude/longitude or the approved municipal coordinate reference, source layer/object ID, and capture date.
- Use the centre entrance or the relevant landmark footprint as the pin location, not a nearby road midpoint.
- Add hotels, fuel stations, supermarkets, hospitals, schools, sports grounds and local businesses in later passes after the main anchor map is reviewed.

## 3. Priority road corridors

The following is the first road-corridor worklist. A road name may be known while its full geometry and exact connection remain unverified. The next GIS pass must capture the actual line features and junctions.

### 3.1 CBD, beachfront and Point

**Priority movement:** CBD grid ↔ beachfront ↔ Moses Mabhida / sports precinct ↔ Point / uShaka.

First roads and features to verify:
- N2 and N3 approaches to the central city.
- M4 coastal corridor.
- Umgeni Road and the approach towards the stadium precinct.
- Sandile Thusi Road (alternate name Argyle in the municipal road sample).
- Sylvester Ntuli (alternate name Brickhill S in the municipal road sample).
- Lower Marine, Molyneux Road, John McIntyre Road and Playfair Road.
- Timeball Boulevard, Quayside Road, Canal Quay Road, South Beach Avenue and Signal Road.
- Dr Pixley ka Isaka Seme Street and the main CBD grid streets.
- Warwick Junction and Durban Station as transport nodes.

The road atlas contains the initial municipal road-name records. Confirm the current names, geometry and connection sequence before using them as a final driving route.

### 3.2 Cato Manor / Umkhumbane

**Priority movement:** CBD/Berea and Mayville approaches ↔ Cato Manor Road ↔ Francois Road / Intuthuko Junction ↔ Cato Manor neighbourhood streets.

Source-backed route clue:
- The Cato Manor Heritage Centre's official directions describe approaching from the city centre via the freeway towards Pietermaritzburg, taking the Mayville turnoff, following signs to Cato Manor, then using Cato Manor Road and Francois Road to reach Intuthuko Junction.
- This is a useful real-world route reference, but the exact current junction sequence and road geometry must be checked in municipal GIS.

First local streets from the municipal sample:
- Fisabar, Mambambo, Phumula, Zama Zama and Nubian – Wiggins.
- Carnforth, Carlow, Neptune and Raymond – Bonela.

### 3.3 KwaMashu / Bridge City

**Priority movement:** CBD ↔ northern rail/public transport corridor ↔ KwaMashu ↔ Bridge City, with regional links towards Inanda, Ntuzuma and Phoenix where the road geometry supports them.

First road/place records:
- Queen Nandi Road – municipal suburb field KwaMashu-B.
- Mangosuthu Road – municipal suburb field KwaMashu-F.
- Bridge City Shopping Centre – retailer store locator identifies its location as Station Road, KwaMashu.
- Bridge City and KwaMashu rail/public transport nodes.

Do not assume a direct road between every northern neighbourhood. Extract the connected street network and junctions first.

### 3.4 Umlazi

**Priority movement:** CBD / N2 southern approach ↔ Umlazi ↔ M30 / Griffiths Mxenge Highway ↔ Mega City and KwaMnyandu nodes.

Confirmed road reference:
- The KwaMnyandu Shopping Centre's official website places it on the M30 (Griffiths Mxenge Highway), next to the train line and KwaMnyandu Station. It describes the M30 as an east-west route through Umlazi and says it connects with higher-mobility routes including the N2 and M4.
- eThekwini municipal records place KwaMnyandu and Mega City Sizakala facilities on Griffiths Mxenge Highway.

First municipal road records:
- Griffiths Mxenge.
- Griffiths Mxenge E.
- Griffiths Mxenge W.

Map the section roads and junctions around both shopping/transport nodes, not just the highway itself.

## 4. Municipal GIS source and extraction status

### Primary road feature layer

eThekwini Roads MapServer layer 0:
https://gis.durban.gov.za/server/rest/services/MapServices/Roads/MapServer/0

External Cadastral Services Publisher – Roads layer 3:
https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3

The published layer is a polyline feature layer and supports JSON, GeoJSON and PBF query formats. The published schema includes:
- ROAD_NAME
- ROAD_TYPE
- ROAD_LABEL
- ALT_NAME
- SUBURB
- DISTRICT
- PLAN_UNIT
- PU_CLUSTER
- ROAD_STAT
- LENGTH_M
- Shape / geometry

The service advertises a maximum record count of 1,000 per response and supports pagination and advanced queries. Use pagination or region-sized queries; do not assume one request returns the whole municipality.

### Extraction attempt in this pass

The layer metadata and schema were successfully checked. A direct query for the selected named road geometries did not return data through the available extraction route in this pass. Therefore:
- No new road-line geometry is claimed as extracted here.
- The first map anchors remain address-based search points.
- The road geometry export is still an open task.
- Do not create invented road polylines or call a road route verified until the feature geometry has been obtained.

### Required GIS export

For each of the four regions, export the selected road features with:
- Municipal road name and alternate name.
- Road type and status.
- Suburb and district.
- Road length.
- Original feature ID / GlobalID.
- Full line geometry.
- Source layer URL and extraction date.
- Original coordinate reference system and converted WGS84 geometry if needed.

Then validate:
1. Every selected road reaches the expected junctions.
2. Roads are connected across region boundaries.
3. Bridges, rail crossings, freeway interchanges and restricted access are represented correctly.
4. Road names agree with the current municipal data and public street signs where possible.
5. The simplified game road network preserves the real route order and general shape.

## 5. Source register

1. **eThekwini Roads MapServer layer 0** – road names, attributes and line geometry schema.  
   https://gis.durban.gov.za/server/rest/services/MapServices/Roads/MapServer/0

2. **eThekwini External Cadastral Services Publisher – Roads layer 3** – municipal road line feature layer.  
   https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer/3

3. **Cato Manor Heritage Centre – official directions and address** – Intuthuko Junction, 750 Francois Road; driving directions mention the Mayville turnoff, Cato Manor Road and Francois Road.  
   https://durbanhistorymuseums.org.za/cato-manor

4. **Cato Manor Development Association** – Intuthuko Junction address and local development context.  
   https://www.cmda.org.za/

5. **KwaMnyandu Shopping Centre – official site** – confirms M30 / Griffiths Mxenge Highway, adjacent train station, bus and taxi node, and links towards N2 and M4.  
   https://kwamnyandushoppingcentre.co.za/

6. **eThekwini municipal public facilities address list** – confirms KwaMnyandu Sizakala Centre at 341 Griffiths Mxenge Highway and Mega City Sizakala Centre at 50 Griffiths Mxenge Highway.  
   https://www.durban.gov.za/uploads/0000/13/2026/03/02/drop-off-adresses.pdf

7. **Umlazi Mega City – official site** – confirms its address as 50 Griffiths Mxenge Highway, Umlazi, Durban.  
   https://www.umlazimegacity.co.za/

8. **Durban Tourism – Umlazi Mega City** – confirms the centre address and identifies it as a major shopping node.  
   https://visitdurban.travel/space/umlazi-mega-city-mall

9. **Ackermans store locator** – identifies an Ackermans store at Bridge City Shopping Centre, Station Road, KwaMashu.  
   https://www.ackermans.co.za/pages/connect-stores

10. **Moses Mabhida Stadium place listing** – 44 Isaiah Ntshangase Road, Stamford Hill, Durban. Confirm the exact point against municipal GIS before production use.

11. **uShaka Marine World place listing** – 1 King Shaka Avenue, Point, Durban. Confirm the exact point against municipal GIS before production use.

## 6. Immediate next tasks

1. Obtain a usable GeoJSON export of the municipal road layer, starting with the CBD/Point and Cato Manor.
2. Create one connected overview map with the seven first anchor places.
3. Add the main road lines and important junctions as verified GIS features.
4. Add the next road extracts for KwaMashu and Umlazi.
5. Add further landmarks and familiar business names by neighbourhood.
6. Produce four region-level reference maps and one connected Greater Durban overview.
7. Review the map against public satellite/aerial references for visual orientation, while keeping third-party imagery out of the shipped game unless separately licensed.

## 7. Completion test

The first map pass is accepted when:
- Every one of the four regions has at least one correctly placed P1 anchor.
- The central CBD/beachfront, Cato Manor, KwaMashu and Umlazi anchors are visible on one map.
- The main connecting road corridors have source-backed names.
- No unverified road geometry is presented as fact.
- Each road and landmark has a source, date and confidence status.
- The map preserves Greater Durban as one connected world.
