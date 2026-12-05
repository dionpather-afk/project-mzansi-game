# Project Mzansi – Greater Durban Geographical Master Plan

**Document version:** 0.1  
**Status:** Working planning baseline – boundaries and street-level routes still require GIS validation  
**Project phase:** Sprint 0 – Foundation  
**Geographical rule:** Complete and validate Greater Durban before planning another city.

## 1. Purpose

This document establishes the geographical scope for the first game world. The aim is a connected, believable and respectful fictionalised Greater Durban, informed by real geography, transport links, neighbourhood patterns, landmarks and everyday activity.

The game must not feel like four disconnected maps. Durban CBD, Cato Manor, KwaMashu and Umlazi are parts of one wider urban region, connected by roads, public transport and daily movement.

## 2. Agreed world scope

The initial Greater Durban world includes all four areas below:

1. **Durban CBD and beachfront** – the central city, harbour edge, beachfront and major civic/commercial spaces.
2. **Cato Manor / Umkhumbane** – the western city-transition area, with its own neighbourhoods, community facilities and road connections.
3. **KwaMashu** – the northern township region, including its relationship to Bridge City and surrounding northern communities.
4. **Umlazi** – the southern township region, including its sections, local nodes, transport links and relationship to the wider southern urban area.

These are all part of the intended world. Development may be staged, but none is being dropped from the geographical plan.

## 3. Proposed build sequence

The proposed production sequence is:

1. **CBD and beachfront foundation:** establish the central road and street scale, city blocks, key landmarks and the first playable area.
2. **Cato Manor / Umkhumbane:** build the western transition and connect it to the central city.
3. **KwaMashu:** build the northern region and its connection to the CBD and northern transport corridor.
4. **Umlazi:** build the southern region and its connection to the CBD and southern transport corridor.
5. **Greater Durban integration:** validate continuous journeys, travel times, road hierarchy, public transport links, transitions and world performance.

This is a development order, not a statement that the later regions are optional.

## 4. Geographic planning principles

- Use real-world geography as the reference for relative position, road direction, terrain, coastline, rivers and settlement patterns.
- Preserve recognisable road connections and important public places where feasible.
- Represent local areas with variety: residential streets, business nodes, schools, clinics, sports grounds, taxi ranks, rail stations, shops, community facilities, industrial edges, green spaces and ordinary homes.
- Show everyday life and community identity. Do not reduce any township or neighbourhood to crime, poverty or a single stereotype.
- Use fictional businesses, characters, signs and story events unless permission or an appropriate licence exists.
- Design a coherent, playable interpretation rather than promising a centimetre-perfect replica of every building.
- Keep the world modular so regions can be built, tested and loaded in manageable sections.

## 5. Region planning checklist

### 5.1 Durban CBD and beachfront

Map and verify:
- CBD street grid and major roads
- City Hall and surrounding civic area
- Warwick Junction and transport interchange
- Durban Station and rail connections
- Victoria Street Market area
- Point / harbour edge and port-facing roads
- North Beach, South Beach and beachfront promenade
- Moses Mabhida Stadium and nearby sports precinct
- Berea, Greyville, Musgrave, Morningside, Glenwood and Umbilo as adjoining urban areas where they help connect the playable map

The exact playable boundary is to be defined using the municipal GIS and a scale/performance test.

### 5.2 Cato Manor / Umkhumbane

Treat Cato Manor as a diverse, connected urban area rather than a single uniform settlement. Confirm the actual suburb and neighbourhood extents from municipal GIS before drawing game boundaries.

Investigate:
- Cato Manor and Umkhumbane identity and history
- Cato Crest, Wiggins, Bonela, Chesterville, Mayville and nearby neighbourhoods as candidate sub-areas; confirm official layer names and boundaries
- Main connecting roads and links to Berea, Sherwood, Westville and the CBD
- Community facilities, schools, clinics, libraries, sports grounds and local commercial nodes
- Terrain, slopes, drainage and green/open-space areas

### 5.3 KwaMashu

Map the township together with its wider northern connections. Do not treat Bridge City as an isolated point; understand its relationship to KwaMashu and neighbouring communities.

Investigate:
- KwaMashu sections and their street network
- Bridge City as a major mixed-use and transport node
- KwaMashu rail stations and public transport connections
- Links towards Inanda, Ntuzuma and Phoenix where they help explain the regional edge
- Local shopping areas, schools, clinics, sports grounds, community facilities and open spaces
- Main routes linking the northern area to Durban CBD

### 5.4 Umlazi

Umlazi must be represented as a large area with distinct sections and local nodes, not one generic township environment.

Investigate:
- Umlazi sections and their official names/boundaries
- Umlazi Mega City / Glebe node
- Umlazi-V and other established local nodes
- KwaMnyandu and Mangosuthu University of Technology surroundings
- Umlazi rail stations and public transport routes
- Griffiths Mxenge Highway and other major connecting roads
- Links to Isipingo, Mobeni and the wider southern urban area
- Community facilities, schools, clinics, sports grounds, businesses and open spaces

## 6. Connecting transport structure

The regional plan must account for three broad movement directions:

- **Central-west:** CBD and Berea towards Cato Manor and adjoining western areas.
- **Central-north:** CBD towards KwaMashu and Bridge City.
- **Central-south:** CBD towards Umlazi and the southern urban area.

The eThekwini Comprehensive Integrated Transport Plan identifies the KwaMashu–Durban–Umlazi corridor as a major public transport connection. The municipal spatial framework also identifies key urban investment nodes and transport corridors. These are useful planning references; detailed road geometry and route continuity must still be extracted and checked in GIS.

Road hierarchy to capture:
- National routes
- Metropolitan routes
- Provincial routes
- Local distributor roads
- Neighbourhood streets and access roads
- Rail corridors and stations
- Bus/IRPTN corridors and taxi/public transport nodes
- Pedestrian links, bridges and crossings where relevant

Do not invent road names, junctions or direct connections. Confirm them against the municipal road layer and other reliable map data before implementation.

## 7. GIS and reference data

### Primary municipal sources

1. **eThekwini external cadastral and planning GIS service**  
   https://gis.durban.gov.za/server/rest/services/WebViewers/External_Cadastral_Services_Publisher/MapServer  
   This current public-facing service lists Addressing layers (including RIFSA road classification, roads and road ownership), cadastral layers (including 2-metre contours and suburb polygons), planning layers, and a 2026 ward layer. Its road feature layer exposes fields such as road name, road type, alternate name, suburb, district, road status and length. The suburb layer exposes suburb and district names. These are promising source layers for the master map.

2. **eThekwini Roads map service**  
   https://gis.durban.gov.za/server/rest/services/MapServices/Roads/MapServer  
   Municipal road feature layer. The published schema includes road name, road type, road label, alternate name, suburb, district, road status and length. Use it to validate road geometry and connections.

3. **eThekwini 2026–2027 Spatial Development Framework and transport map**  
   https://gallery.durban.gov.za/uploads/0000/13/2026/06/03/ethekwini-2026-27-idp-may-2026.pdf  
   Use for regional structure, transport hierarchy, urban nodes, land-use context and broad corridors. Council approved the draft 2026/27 framework for public consultation; treat it as a planning reference, not a final surveyed boundary or proof that every proposal has been adopted.

4. **eThekwini Comprehensive Integrated Transport Plan 2024–2029**  
   https://economic.durban.gov.za/uploads/0000/6/2025/08/07/comprehensive-integrated-transport-plan-2024-2029.pdf  
   Use for public transport corridors, rail and transport network context.

5. **eThekwini planning document centre**  
   https://planning.durban.gov.za/pages/government/documents?d=2026-2027+Annexure+15  
   Includes current municipal map annexures such as environment, floodlines/rivers, existing land use, transport, densification corridors and the spatial development framework.

### Supplementary sources

OpenStreetMap may help with road and place-name cross-checking, subject to its Open Database Licence (ODbL), attribution and share-alike requirements. Record the source and licence before incorporating any data into the game.

Google Maps or satellite imagery may be used for visual research and orientation only. Do not copy Google map tiles, imagery, labels or proprietary assets into the game.

## 8. Required GIS validation work

Before creating detailed game roads or neighbourhood boundaries:

1. Use the external cadastral service's road layer and suburb polygon layer as the first extraction targets; inspect the 2026 ward layer only as supporting administrative context.
2. Confirm the coordinate reference system, layer freshness, query limits and data export options.
3. Obtain or inspect the relevant Greater Durban road and suburb features for the four agreed regions.
4. Check road continuity, junctions, bridges, rail crossings and major barriers.
5. Cross-check suburb and township names against municipal planning documents.
6. Create a simplified, game-ready road network while retaining recognisable geography.
7. Confirm permitted use with the data owner before redistributing derived municipal GIS data in a commercial game. A publicly viewable GIS service is not, by itself, proof of a licence for commercial reuse.
8. Record the source, date accessed, licence/usage conditions and any modifications.
9. Have the Product Owner review the geographical layout before detailed environment production.

## 9. First road data findings

A first query of the municipal road feature layer has returned named road records for the CBD/Point, local roads in Wiggins and Bonela, Queen Nandi and Mangosuthu in KwaMashu, and Griffiths Mxenge in Umlazi. These are initial samples only; see [the Greater Durban Road Reference Atlas](DURBAN_ROAD_REFERENCE_ATLAS.md). A road name appearing in the layer does not by itself confirm the complete route or its current condition.

## 10. Map and data deliverables

Sprint 0 geographical outputs:

- Greater Durban overview map showing all four regions
- Separate region maps for CBD/beachfront, Cato Manor, KwaMashu and Umlazi
- Road hierarchy and key corridor map
- Rail and public transport reference map
- Neighbourhood/suburb boundary reference
- Landmark and community-facility shortlist
- GIS source and licence register
- Open questions and unverified geography list

A map is not approved as geographically accurate until its important roads, boundaries and connections have been checked against source data.

## 11. Known limitations and decisions still required

- Exact game-world outer boundary is not yet approved.
- Exact neighbourhood boundaries and street-level road geometry have not yet been extracted and validated.
- The full building footprint and terrain workflow is not yet selected.
- Final map scale and playable driving distances must be tested against the development PC's performance limits.
- The game will be a carefully constructed fictionalised interpretation, not a claim of a perfect one-to-one replica.

## 12. Sprint 0 acceptance criteria

The geographical foundation is ready for implementation planning when:

- All four agreed regions appear on one Greater Durban overview.
- A first municipal road-name sample has been recorded for all four regions.
- The major road and transport corridors connecting them are mapped.
- Important suburb boundaries and local nodes have been checked against municipal sources.
- Every source dataset has a recorded licence/usage assessment.
- Unverified items are clearly labelled rather than guessed.
- The Product Owner has reviewed and approved the master layout.

## 13. Reference notes

- eThekwini Municipality, Spatial Development Framework 2026–2027.
- eThekwini Municipality, Comprehensive Integrated Transport Plan 2024–2029.
- eThekwini Municipality, External Cadastral Services Publisher GIS MapServer (including Roads, Suburbs and Wards 2026 layers).
- eThekwini Municipality, Roads GIS MapServer.
- eThekwini Municipality, 2026–2027 planning map annexures.

This document is a working planning baseline. It is not a substitute for municipal survey data, legal boundary information or a final approved game map.


## 14. Real landmarks, businesses and visual identity

The project will use real public place names and real company/business names as the default reference wherever reliably identified. Do not replace recognisable Durban hotels, shopping centres, public facilities or businesses with fictional names by default.

The initial shortlist is recorded in the [Greater Durban Landmarks, Businesses and Visual Reference Atlas](DURBAN_LANDMARKS_AND_BUSINESS_ATLAS.md). It includes priority landmarks and public places in the CBD/beachfront, Cato Manor, KwaMashu and Umlazi, together with real shopping-centre and tenant names and a residential streetscape research checklist.

Use public information broadly, but record source, date, confidence and reuse conditions. A public-facing business name or factual location is not blanket permission to copy a logo, photograph, map tile, building artwork or database. Prefer original game models, textures and signage artwork; check specific rights before copying protected material or implying endorsement.


## 15. Landmark map anchors and priority road corridors

The first address-based landmark anchors and priority road-corridor worklist are recorded in [Greater Durban Landmark Map and Priority Road Corridors](DURBAN_LANDMARK_MAP_AND_PRIORITY_CORRIDORS.md). This document covers CBD/Point, Cato Manor, KwaMashu/Bridge City and Umlazi, and distinguishes verified place/address references from road geometry that still needs extraction.

The municipal road layer schema and query capabilities have been checked, but the selected line geometries were not successfully retrieved in this pass. No road geometry is being invented or marked verified. The next technical step is a usable municipal GeoJSON export and a connected map built from those features.


## 16. Terrain and elevation reference

Sprint 29 establishes a terrain pipeline for the four-region Greater Durban world. The initial free global baseline candidate is USGS/NASA SRTM 1 Arc-Second Global (approximately 30 m). The source uses WGS84 horizontal datum and EGM96 vertical datum, with elevations in metres. It is a broad terrain reference, not a survey-grade bare-earth model. The planned processing path is QGIS reprojection to EPSG:32736 (WGS 84 / UTM zone 36S), clipping to a reviewed study boundary and export to ESRI ASCII Grid. The repository converter then creates heightfield tiles for Godot.

No real terrain raster, verified UTM origin or final study boundary has yet been committed. Do not treat the current flat/provisional world blockout as geographically accurate. See [Sprint 29 – Greater Durban Terrain and Elevation](SPRINT_29_GREATER_DURBAN_TERRAIN_AND_ELEVATION.md).


## 17. Rivers, coast and water references

Sprint 30 records the eThekwini Environmental Services Publisher layers for Rivers (layer 7), Coastal Zone (layer 3), Coastal Erosion Line (layer 6) and Contours 2m (layer 2). The river layer is polyline geometry. Coastal erosion lines are not a surveyed shoreline, and coastal-zone polygons are not ocean-water polygons. The first game pipeline converts river centre-lines only; final water boundaries, banks, bridge crossings and coastline geometry require GIS review and alignment with the shared road/terrain coordinate origin. See [Sprint 30 – Greater Durban Water and Coast](SPRINT_30_GREATER_DURBAN_WATER_AND_COAST.md).


## 18. River crossings and bridge verification foundation

Sprint 31 adds a standard-library GIS screening workflow that compares road line segments from the Sprint 22 GeoJSON with river line segments from the Sprint 30 GeoJSON. It writes a review queue containing source identifiers, names and candidate coordinates, plus a separate blank bridge registry for verified structures. The screening uses a local city-scale projection and is not a survey-grade coordinate transform.

A geometric line crossing is not proof of a bridge. It may represent a bridge, culvert, ford, tunnel, grade-separated crossing, or source-data alignment error. No bridge locations, types, dimensions, deck elevations or clearances are assumed. The full road/river datasets must be downloaded, audited and screened using a reviewed origin; each candidate must then be checked against reliable imagery, elevation and other authoritative references before it is approved for the game. See [Sprint 31 – Greater Durban River Crossings and Bridge Foundation](SPRINT_31_GREATER_DURBAN_RIVER_CROSSINGS_AND_BRIDGES.md).


## 19. Crossing evidence and verified structure register

Sprint 32 adds a human-review process for the road/river intersection candidates. Reviewers classify each candidate as a bridge, culvert, ford, tunnel, causeway, another crossing type, or not a crossing. A verified record must include an evidence method, evidence URL, access date and reviewer. Source road/river identifiers and candidate coordinates are protected against accidental edits.

Only valid records explicitly marked verified are exported to a GeoJSON point register. Rejected, pending and invalid records are excluded. The script records evidence references but does not independently authenticate them, inspect structure condition, infer dimensions or establish engineering suitability. No crossing has been verified yet, and the point register is not bridge-deck geometry. See [Sprint 32 – Greater Durban Crossing Verification](SPRINT_32_GREATER_DURBAN_CROSSING_VERIFICATION.md).


## 20. Crossing placement preparation for the game world

Sprint 33 adds a data-only conversion step from the Sprint 32 verified crossing point register into local game-space X/Z anchor coordinates. The tool requires an explicitly reviewed WGS84 origin and an explicit game-units-per-metre scale; both must match the final road and terrain calibration. It carries evidence and source identity forward and preserves missing bridge measurements as null. The result is a placement manifest, not a surveyed footprint or a ready-to-build bridge. No meshes, collision, road snapping or live-world changes are produced. Actual processing and calibration remain outstanding. See [Sprint 33 – Greater Durban Crossing Game-Geometry Preparation](SPRINT_33_GREATER_DURBAN_CROSSING_GAME_GEOMETRY_PREPARATION.md).


## 21. Procedural bridge blockout framework

Sprint 34 adds a reusable Godot component for a simple straight bridge deck, configurable supports and optional side railings, with optional box collision. It is intentionally isolated from the live world. Dimensions default to zero, so no structure is generated until explicit values are provided. The component does not infer orientation, elevation, foundations, river width or engineering dimensions. It is a low-poly blockout tool, not a surveyed or engineering-accurate bridge model. Godot testing and real crossing data remain outstanding. See [Sprint 34 – Greater Durban Bridge Structure Generation](SPRINT_34_GREATER_DURBAN_BRIDGE_STRUCTURE_GENERATION.md).


## 22. Bridge approaches and road transitions

Sprint 35 adds an isolated Godot component that generates two straight wedge-shaped road approaches from explicit outer road elevations to a configured bridge deck top. Approach length and width are explicit inputs; optional collision is generated from the mesh. A configurable grade ratio rejects steep blockouts but is not an engineering standard. The component does not snap to the road graph or conform to terrain and is not connected to the live world. Actual road bearings and elevations require verified GIS data and engine testing. See [Sprint 35 – Greater Durban Bridge Approaches and Road Integration](SPRINT_35_GREATER_DURBAN_BRIDGE_APPROACHES_AND_ROAD_INTEGRATION.md).


## 23. Bridge-to-terrain alignment checks

Sprint 36 adds a read-only Godot QA component that probes terrain collision at manually supplied approach/road points and compares hit elevations with expected surface heights. It reports gaps or height differences but never changes terrain or road geometry. Its collision layer, probe locations and expected heights require careful setup. No real Greater Durban terrain has been processed or tested in Godot. See [Sprint 36 – Greater Durban Bridge Terrain Alignment QA](SPRINT_36_GREATER_DURBAN_BRIDGE_TERRAIN_ALIGNMENT.md).


## 24. Road and bridge integration control

Sprint 37 aligns the crossing placement projection with the road graph projection and adds a read-only QA tool that checks common origin/scale metadata and reports nearby road graph node candidates for verified crossing anchors. It does not create graph connections, snap geometry or generate structures. Candidate proximity is not proof of a real connection. The full source datasets, calibration and map review remain outstanding. See [Sprint 37 – Greater Durban Road and Bridge Integration](SPRINT_37_GREATER_DURBAN_ROAD_BRIDGE_INTEGRATION.md).


## 25. Explicit road and bridge connection registry

Sprint 38 adds an empty registry and read-only validator for future approved road-to-bridge-to-road links. Each record must reference an existing verified crossing, existing road graph nodes, common coordinate calibration, measured bridge and approach geometry, evidence and a passing terrain-alignment review. The registry contains no pre-approved Durban crossings and does not create graph edges or scene geometry. Populate only after source GIS data and crossing evidence are reviewed. See [Sprint 38 – Greater Durban Explicit Road and Bridge Connection Registry](SPRINT_38_GREATER_DURBAN_CONNECTION_REGISTRY.md).


## 26. Road-network route planning

Sprint 39 improves the runtime road graph route search with binary-heap Dijkstra and adds exact-node and bounded position-to-position route APIs. Results include path node IDs, world-space path, graph cost and failure reasons. This is a navigation framework, not yet a geographically accurate Durban routing service: the provisional graph is illustrative, the GIS graph is not yet generated and reviewed, and one-way streets, turn restrictions, traffic and travel-time modelling remain future work. See [Sprint 39 – Greater Durban Road Network Route Planning](SPRINT_39_GREATER_DURBAN_ROAD_ROUTE_PLANNING.md).
