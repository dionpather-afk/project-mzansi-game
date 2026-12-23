extends Node3D

## First connected Greater Durban layout pass.
## All distances and positions are provisional placeholders until GIS extraction,
## scale calibration and geographic review are completed.

const ASPHALT := Color(0.10, 0.115, 0.13)
const PAVEMENT := Color(0.43, 0.44, 0.42)
const BUILDING_PALETTES := [
	[Color(0.67, 0.58, 0.46), Color(0.73, 0.68, 0.56), Color(0.57, 0.62, 0.61)],
	[Color(0.67, 0.63, 0.53), Color(0.58, 0.61, 0.57), Color(0.72, 0.69, 0.60)],
	[Color(0.62, 0.58, 0.49), Color(0.72, 0.66, 0.55), Color(0.55, 0.60, 0.58)]
]

# Provisional playable-region centres, not surveyed coordinates.
const REGION_DATA := [
	{"id": "cato_manor", "title": "CATO MANOR / UMKHUMBANE", "centre": Vector3(-250, 0, 0), "kind": 0},
	{"id": "kwamashu", "title": "KWAMASHU / BRIDGE CITY", "centre": Vector3(0, 0, -330), "kind": 1},
	{"id": "umlazi", "title": "UMLAZI", "centre": Vector3(0, 0, 330), "kind": 2}
]


func _ready() -> void:
	_build_ground_and_coast()
	_build_city_skyline()
	_build_corridors()
	_build_region_nodes()
	_build_landmarks()
	_build_daily_life()
	StaticSceneryMerger.merge(self, [_taxi_node])


func _build_corridors() -> void:
	# The CBD prototype remains the central starting point. Corridors are continuous
	# placeholder road surfaces to make the intended connected-world structure visible.
	_add_box("North_Corridor", Vector3(12, 0.12, 270), Vector3(0, 0.02, -195), ASPHALT, false)
	_add_box("South_Corridor", Vector3(12, 0.12, 270), Vector3(0, 0.02, 195), ASPHALT, false)
	_add_box("West_Corridor", Vector3(270, 0.12, 12), Vector3(-195, 0.02, 0), ASPHALT, false)
	for z in [-330.0, 330.0]:
		for side in [-1.0, 1.0]:
			_add_box("Corridor_Pavement_%s_%s" % [z, side], Vector3(3, 0.24, 270), Vector3(side * 8.0, 0.12, z * 0.5), PAVEMENT, false)
	for side in [-1.0, 1.0]:
		_add_box("West_Corridor_Pavement_%s" % side, Vector3(270, 0.24, 3), Vector3(-135, 0.12, side * 8.0), PAVEMENT, false)


func _build_region_nodes() -> void:
	for region: Dictionary in REGION_DATA:
		var centre: Vector3 = region["centre"]
		var kind: int = region["kind"]
		var region_root := Node3D.new()
		region_root.name = str(region["id"]).to_pascal_case()
		region_root.position = centre
		add_child(region_root)
		_add_region_sign(region_root, str(region["title"]))
		_build_local_streets(region_root)
		_build_building_clusters(region_root, kind)


func _add_region_sign(parent: Node3D, title_text: String) -> void:
	var sign := Label3D.new()
	sign.name = "RegionName"
	sign.text = title_text
	sign.font_size = 44
	sign.outline_size = 8
	sign.position = Vector3(0, 13, -24)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(sign)


func _build_local_streets(parent: Node3D) -> void:
	_add_box("District_Main_Road", Vector3(10, 0.12, 150), Vector3.ZERO, ASPHALT, true, parent)
	_add_box("District_Cross_Road", Vector3(150, 0.12, 10), Vector3(0, 0.02, 0), ASPHALT, true, parent)
	for side in [-1.0, 1.0]:
		_add_box("District_Pavement_%s" % side, Vector3(3, 0.22, 150), Vector3(side * 6.5, 0.11, 0), PAVEMENT, true, parent)
		_add_box("District_Cross_Pavement_%s" % side, Vector3(150, 0.22, 3), Vector3(0, 0.11, side * 6.5), PAVEMENT, true, parent)
	for offset in [-52.0, 52.0]:
		_add_box("Local_Street_%s" % offset, Vector3(110, 0.12, 7), Vector3(offset, 0.02, 0), ASPHALT, true, parent)


func _build_building_clusters(parent: Node3D, kind: int) -> void:
	# Sprint 46: real township character (small houses on plots) replaces the
	# earlier large placeholder blocks. The old block builder is kept below.
	_build_township_housing(parent, kind)


func _build_placeholder_blocks(parent: Node3D, kind: int) -> void:
	var palette: Array = BUILDING_PALETTES[kind]
	var index := 0
	for x in [-48.0, -25.0, 25.0, 48.0]:
		for z in [-48.0, -22.0, 22.0, 48.0]:
			# Keep a clear space around the central streets.
			if absf(x) < 20.0 or absf(z) < 20.0:
				continue
			var height := 5.0 + float((index * 7 + kind * 3) % 4) * 2.2
			var width := 13.0 if kind == 1 else 15.0
			var depth := 14.0
			var colour: Color = palette[index % palette.size()]
			_add_box("District_Building_%02d" % index, Vector3(width, height, depth), Vector3(x, height * 0.5, z), colour, true, parent)
			index += 1


func _build_landmarks() -> void:
	# Original, low-poly landmark silhouettes. Positions are provisional game-space
	# offsets and must not be treated as surveyed real-world coordinates.
	_add_civic_hall(self, Vector3(78, 0, -55), "Durban City Hall")
	_add_stadium_arch(self, Vector3(105, 0, 30), "Moses Mabhida Stadium")
	_add_waterfront_complex(self, Vector3(150, 0, 175), "uShaka Marine World")

	var cato: Node3D = get_node("CatoManor")
	_add_heritage_centre(cato, Vector3(75, 0, -45), "Cato Manor Heritage Centre")

	var kwamashu: Node3D = get_node("Kwamashu")
	_add_transport_retail_node(kwamashu, Vector3(78, 0, -42), "Bridge City")

	var umlazi: Node3D = get_node("Umlazi")
	_add_retail_centre(umlazi, Vector3(78, 0, -42), "Umlazi Mega City")


var _taxi_node: Node3D
var _taxi_status_label: Label3D
var _taxi_route := PackedVector3Array()
var _taxi_route_index := 0
var _taxi_current_stop := 0
var _taxi_destination_stop := 1
var _taxi_dwell_remaining := 0.0
var _taxi_retry_remaining := 0.0
var _taxi_passengers := 0
var _taxi_route_status := "Starting"
const TAXI_SPEED := 6.5
const TAXI_STOP_RADIUS := 2.5
const TAXI_MAX_PASSENGERS := 8
const TAXI_DWELL_SECONDS := 3.0
const TAXI_ROUTE_SNAP_LIMIT := 65.0
const TAXI_STOPS := [
	{"name": "Durban CBD", "position": Vector3(10, 0.2, 0)},
	{"name": "Cato Manor", "position": Vector3(-240, 0.2, 0)},
	{"name": "Durban CBD", "position": Vector3(10, 0.2, 0)},
	{"name": "KwaMashu / Bridge City", "position": Vector3(10, 0.2, -330)},
	{"name": "Durban CBD", "position": Vector3(10, 0.2, 0)},
	{"name": "Umlazi", "position": Vector3(10, 0.2, 330)}
]
const PEDESTRIAN_SCENE: PackedScene = preload("res://scenes/characters/pedestrian.tscn")
const AMBIENT_TRAFFIC_SCRIPT: Script = preload("res://scripts/vehicles/ambient_traffic_vehicle.gd")
const TRAFFIC_SIGNAL_APPROACH: Script = preload("res://scripts/vehicles/traffic_signal_approach.gd")
var _taxi_current_speed := 0.0


func _process(delta: float) -> void:
	if not is_instance_valid(_taxi_node):
		return

	if _taxi_dwell_remaining > 0.0:
		_taxi_current_speed = 0.0
		_taxi_dwell_remaining = maxf(0.0, _taxi_dwell_remaining - delta)
		if _taxi_dwell_remaining <= 0.0:
			_depart_taxi_stop()
		return

	if _taxi_route.is_empty():
		_taxi_retry_remaining -= delta
		if _taxi_retry_remaining <= 0.0:
			_start_taxi_leg()
		return

	while _taxi_route_index < _taxi_route.size():
		var waypoint := _taxi_route[_taxi_route_index]
		var flat_distance := Vector2(
			waypoint.x - _taxi_node.global_position.x,
			waypoint.z - _taxi_node.global_position.z
		).length()
		if flat_distance <= TAXI_STOP_RADIUS:
			_taxi_route_index += 1
		else:
			break

	if _taxi_route_index >= _taxi_route.size():
		_arrive_at_taxi_stop()
		return

	var target := _taxi_route[_taxi_route_index]
	var offset := target - _taxi_node.global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance <= 0.05:
		return

	var direction := offset / distance
	var desired_speed: float = TRAFFIC_SIGNAL_APPROACH.calculate_safe_speed(get_tree(), _taxi_node.global_position, direction, TAXI_SPEED, _taxi_current_speed, 3.5)
	_taxi_current_speed = move_toward(_taxi_current_speed, desired_speed, 3.5 * delta)
	var movement := minf(_taxi_current_speed * delta, distance)
	_taxi_node.global_position += direction * movement
	if direction.length_squared() > 0.01:
		var desired_yaw := atan2(-direction.x, -direction.z)
		_taxi_node.rotation.y = lerp_angle(_taxi_node.rotation.y, desired_yaw, clampf(5.0 * delta, 0.0, 1.0))


func _start_taxi_leg() -> void:
	if not is_instance_valid(_taxi_node):
		return
	var destination: Dictionary = TAXI_STOPS[_taxi_destination_stop]
	var result: Dictionary = DurbanRoadNetwork.get_route_details(
		_taxi_node.global_position,
		destination["position"],
		TAXI_ROUTE_SNAP_LIMIT
	)
	if not result.get("success", false):
		_taxi_current_speed = 0.0
		_taxi_route_status = "Route unavailable"
		_update_taxi_status()
		_taxi_retry_remaining = 5.0
		return

	_taxi_route = result.get("path", PackedVector3Array())
	_taxi_route_index = 0
	_taxi_route_status = "To " + str(destination["name"])
	_update_taxi_status()
	if _taxi_route.is_empty():
		_arrive_at_taxi_stop()


func _arrive_at_taxi_stop() -> void:
	_taxi_current_speed = 0.0
	_taxi_route = PackedVector3Array()
	_taxi_route_index = 0
	_taxi_current_stop = _taxi_destination_stop

	# Lightweight passenger accounting: passengers leave at each stop and
	# waiting passengers board. No unsupported claim of animated boarding.
	if _taxi_current_stop == 0 or _taxi_current_stop == 2 or _taxi_current_stop == 4:
		_taxi_passengers = 0
	else:
		_taxi_passengers = maxi(0, _taxi_passengers - 2)
		_taxi_passengers = mini(TAXI_MAX_PASSENGERS, _taxi_passengers + 3)

	_taxi_route_status = "At " + str(TAXI_STOPS[_taxi_current_stop]["name"])
	_update_taxi_status()
	_taxi_dwell_remaining = TAXI_DWELL_SECONDS


func _depart_taxi_stop() -> void:
	_taxi_destination_stop = (_taxi_current_stop + 1) % TAXI_STOPS.size()
	_start_taxi_leg()


func _update_taxi_status() -> void:
	if not is_instance_valid(_taxi_status_label):
		return
	_taxi_status_label.text = "MINIBUS TAXI | %s | %d/%d" % [
		_taxi_route_status, _taxi_passengers, TAXI_MAX_PASSENGERS
	]


func _build_daily_life() -> void:
	# Two low-cost pedestrians per outlying region. Their route patterns are
	# deliberately short and local until the walkable road network is validated.
	_spawn_region_pedestrians(get_node("CatoManor"), "Cato Manor")
	_spawn_region_pedestrians(get_node("Kwamashu"), "KwaMashu")
	_spawn_region_pedestrians(get_node("Umlazi"), "Umlazi")
	_build_transport_stops()
	_build_moving_minibus_taxi()
	_build_ambient_traffic()


func _build_ambient_traffic() -> void:
	# One low-cost vehicle per outlying corridor. Each vehicle uses the shared
	# road graph and reverses along its route; no invented off-road fallback.
	var traffic_routes := [
		{
			"name": "CBD_Cato_Traffic",
			"destination": Vector3(-250, 0.2, 0),
			"speed": 6.0,
			"colour": Color(0.68, 0.30, 0.22)
		},
		{
			"name": "CBD_KwaMashu_Traffic",
			"destination": Vector3(0, 0.2, -330),
			"speed": 7.2,
			"colour": Color(0.72, 0.70, 0.60)
		},
		{
			"name": "CBD_Umlazi_Traffic",
			"destination": Vector3(0, 0.2, 330),
			"speed": 6.6,
			"colour": Color(0.26, 0.43, 0.34)
		}
	]
	var traffic_root := Node3D.new()
	traffic_root.name = "Ambient_Road_Traffic"
	add_child(traffic_root)

	for route_definition: Dictionary in traffic_routes:
		var route_result: Dictionary = DurbanRoadNetwork.get_route_details(
			Vector3(0, 0.2, 0),
			route_definition["destination"],
			65.0
		)
		if not route_result.get("success", false):
			continue
		var route: PackedVector3Array = route_result.get("path", PackedVector3Array())
		if route.size() < 2 or float(route_result.get("total_cost", 0.0)) < 20.0:
			continue
		# Two vehicles per corridor create a small, low-cost flow and allow
		# the shared follower to demonstrate same-direction spacing behaviour.
		for vehicle_index in range(2):
			var route_fraction := 0.28 if vehicle_index == 0 else 0.62
			var start_index := clampi(int(float(route.size() - 1) * route_fraction), 1, route.size() - 1)
			var vehicle: Node3D = AMBIENT_TRAFFIC_SCRIPT.new()
			vehicle.call(
				"configure",
				route,
				float(route_definition["speed"]) * (1.08 if vehicle_index == 0 else 0.82),
				route_definition["colour"],
				str(route_definition["name"]) + "_%02d" % (vehicle_index + 1),
				start_index
			)
			traffic_root.add_child(vehicle)


func _spawn_region_pedestrians(region: Node3D, region_title: String) -> void:
	for side in [-1.0, 1.0]:
		var pedestrian: CharacterBody3D = PEDESTRIAN_SCENE.instantiate()
		pedestrian.name = "%s_Pedestrian_%s" % [region.name, "A" if side < 0.0 else "B"]
		pedestrian.position = Vector3(side * 6.5, 0.23, -12.0 if side < 0.0 else 12.0)
		var patrol_route: Array[Vector3] = [Vector3(0, 0, -17), Vector3(0, 0, 17)]
		pedestrian.patrol_points = patrol_route
		pedestrian.walking_speed = 1.15 if side < 0.0 else 1.4
		pedestrian.display_name = "Resident of %s" % region_title
		pedestrian.greeting = "Sawubona. Busy day in the neighbourhood."
		region.add_child(pedestrian)


func _build_transport_stops() -> void:
	var stop_definitions := [
		{"node": ".", "title": "DURBAN CBD"},
		{"node": "CatoManor", "title": "CATO MANOR"},
		{"node": "Kwamashu", "title": "KWAMASHU / BRIDGE CITY"},
		{"node": "Umlazi", "title": "UMLAZI"}
	]
	for definition: Dictionary in stop_definitions:
		var region: Node3D = self if definition["node"] == "." else get_node(str(definition["node"]))
		var stop := Node3D.new()
		stop.name = "LocalTransportStop_" + str(definition["node"]).replace(".", "CBD")
		stop.position = Vector3(10.0, 0.0, 0.0)
		region.add_child(stop)
		_add_box("Stop_Pole", Vector3(0.18, 2.8, 0.18), Vector3(0, 1.4, 0), Color(0.18, 0.22, 0.24), false, stop)
		_add_box("Stop_Sign", Vector3(1.1, 0.75, 0.12), Vector3(0, 2.55, 0), Color(0.82, 0.72, 0.36), false, stop)
		_add_box("Stop_Bench", Vector3(2.2, 0.45, 0.55), Vector3(1.2, 0.25, 1.8), Color(0.38, 0.34, 0.28), false, stop)
		var label := Label3D.new()
		label.text = str(definition["title"]) + " | TAXI / BUS STOP"
		label.font_size = 20
		label.outline_size = 5
		label.position = Vector3(0, 3.2, 0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		stop.add_child(label)


func _build_moving_minibus_taxi() -> void:
	_taxi_node = Node3D.new()
	_taxi_node.name = "Prototype_Minibus_Taxi"
	_taxi_node.position = TAXI_STOPS[0]["position"]
	add_child(_taxi_node)
	_add_box("Taxi_Body", Vector3(2.1, 1.35, 4.6), Vector3(0, 0.7, 0), Color(0.78, 0.78, 0.72), false, _taxi_node)
	_add_box("Taxi_Roof", Vector3(1.85, 0.55, 2.5), Vector3(0, 1.6, -0.15), Color(0.25, 0.42, 0.58), false, _taxi_node)
	for x in [-1.08, 1.08]:
		for z in [-1.45, 1.45]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Taxi_Wheel"
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.38
			mesh.bottom_radius = 0.38
			mesh.height = 0.2
			wheel.mesh = mesh
			wheel.position = Vector3(x, 0.38, z)
			wheel.rotation_degrees.z = 90
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.08, 0.08, 0.08)
			wheel.material_override = material
			_taxi_node.add_child(wheel)
	_add_box("Taxi_Windscreen", Vector3(1.6, 0.65, 0.08), Vector3(0, 1.15, -2.32), Color(0.18, 0.3, 0.38), false, _taxi_node)
	_taxi_status_label = Label3D.new()
	_taxi_status_label.name = "Taxi_Route_Status"
	_taxi_status_label.text = "MINIBUS TAXI | Starting | 0/8"
	_taxi_status_label.font_size = 15
	_taxi_status_label.outline_size = 4
	_taxi_status_label.position = Vector3(0, 2.65, 0)
	_taxi_status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_taxi_node.add_child(_taxi_status_label)
	_start_taxi_leg()


# --- Sprint 46: Durban visual identity ----------------------------------------
# Shapes are original, simplified interpretations built from primitives. They
# aim to be recognisable, not architecturally surveyed. Positions remain
# provisional game-space placements (see the header note above).

const COAST_X := 215.0
const PROMENADE_X := 172.0
const MARINE_PARADE_X := 160.0
const CITY_HALL_STONE := Color(0.88, 0.82, 0.68)
const COPPER_DOME := Color(0.36, 0.58, 0.50)
const STADIUM_WHITE := Color(0.93, 0.93, 0.91)


func _build_ground_and_coast() -> void:
	# Land: one large grass surface the player can stand on everywhere inland.
	var land_west := -2500.0
	var land_east := PROMENADE_X - 6.0
	_add_box("Ground_Land", Vector3(land_east - land_west, 1.0, 5000.0), Vector3((land_west + land_east) * 0.5, -0.5, 0.0), Color.WHITE, true, self, DurbanMaterials.grass())

	# Golden Mile style beachfront: Marine Parade road, promenade, sand, surf, sea.
	_add_box("MarineParade_Road", Vector3(12.0, 0.12, 480.0), Vector3(MARINE_PARADE_X, 0.02, -100.0), ASPHALT, true)
	for side in [-1.0, 1.0]:
		_add_box("MarineParade_Kerb_%s" % side, Vector3(2.5, 0.22, 480.0), Vector3(MARINE_PARADE_X + side * 7.2, 0.11, -100.0), PAVEMENT, true)
	for dash_index in range(59):
		_add_box("MarineParade_Dash_%02d" % dash_index, Vector3(0.18, 0.025, 3.2), Vector3(MARINE_PARADE_X, 0.095, -335.0 + float(dash_index) * 8.0), Color(0.88, 0.88, 0.84), false)
	_add_box("Promenade_Paving", Vector3(10.0, 0.16, 900.0), Vector3(PROMENADE_X, 0.03, 0.0), Color.WHITE, true, self, DurbanMaterials.concrete(Color(0.92, 0.88, 0.80)))
	_add_box("Beach_Sand", Vector3(COAST_X - PROMENADE_X - 5.0, 1.0, 5000.0), Vector3((PROMENADE_X + 5.0 + COAST_X) * 0.5, -0.52, 0.0), Color.WHITE, true, self, DurbanMaterials.sand())
	_add_box("Beach_WetSand", Vector3(12.0, 1.0, 5000.0), Vector3(COAST_X + 4.0, -0.78, 0.0), Color.WHITE, true, self, DurbanMaterials.paint(Color(0.62, 0.55, 0.42), 0.35))

	var sea := MeshInstance3D.new()
	sea.name = "Indian_Ocean"
	var sea_mesh := PlaneMesh.new()
	sea_mesh.size = Vector2(5000.0, 5000.0)
	sea_mesh.subdivide_width = 4
	sea_mesh.subdivide_depth = 4
	sea.mesh = sea_mesh
	sea.material_override = DurbanMaterials.ocean()
	sea.position = Vector3(COAST_X + 2500.0 - 2.0, -0.42, 0.0)
	add_child(sea)
	_add_box("Seabed", Vector3(5000.0, 1.0, 5000.0), Vector3(COAST_X + 2500.0, -2.2, 0.0), Color(0.3, 0.32, 0.25), true)
	for surf_index in range(3):
		_add_box("Surf_Line_%d" % surf_index, Vector3(1.6 - float(surf_index) * 0.4, 0.06, 1400.0), Vector3(COAST_X + 2.0 + float(surf_index) * 9.0, -0.39, 0.0), Color.WHITE, false, self, DurbanMaterials.surf())

	# Piers / groynes reaching into the surf, a familiar beachfront silhouette.
	for pier_z in [-210.0, -95.0, 25.0]:
		_add_box("Beach_Pier_%d" % int(pier_z), Vector3(70.0, 0.6, 4.0), Vector3(COAST_X + 25.0, 0.15, pier_z), Color.WHITE, true, self, DurbanMaterials.concrete(Color(0.85, 0.84, 0.80)))
		for post in range(6):
			_add_box("Beach_Pier_Post_%d_%d" % [int(pier_z), post], Vector3(0.7, 2.6, 0.7), Vector3(COAST_X - 6.0 + float(post) * 12.0, -1.0, pier_z), Color(0.55, 0.55, 0.52), false)

	# Palm-lined promenade.
	var palm_index := 0
	for palm_z in range(-300, 160, 17):
		var side := 1.0 if palm_index % 2 == 0 else -1.0
		_add_palm(self, Vector3(PROMENADE_X + side * 3.6, 0.1, float(palm_z)), 9.5 + float(palm_index % 4) * 1.6, palm_index)
		palm_index += 1
	# A few beach umbrellas and lifeguard tower for everyday beach life.
	for umbrella_index in range(9):
		var uz := -250.0 + float(umbrella_index) * 41.0
		var ux := PROMENADE_X + 16.0 + float(umbrella_index % 3) * 6.0
		_add_cylinder(self, "Umbrella_Pole_%d" % umbrella_index, 0.06, 2.4, Vector3(ux, 1.2, uz), DurbanMaterials.paint(Color(0.85, 0.85, 0.82)))
		var canopy := MeshInstance3D.new()
		canopy.name = "Umbrella_Canopy_%d" % umbrella_index
		var cone := CylinderMesh.new()
		cone.top_radius = 0.05
		cone.bottom_radius = 1.4
		cone.height = 0.5
		canopy.mesh = cone
		canopy.position = Vector3(ux, 2.45, uz)
		canopy.material_override = DurbanMaterials.paint([Color(0.85, 0.22, 0.18), Color(0.95, 0.75, 0.15), Color(0.15, 0.45, 0.75)][umbrella_index % 3], 0.7)
		add_child(canopy)
	var tower := Node3D.new()
	tower.name = "Lifeguard_Tower"
	tower.position = Vector3(PROMENADE_X + 22.0, 0.0, -40.0)
	add_child(tower)
	for leg_x in [-1.0, 1.0]:
		for leg_z in [-1.0, 1.0]:
			_add_box("Leg", Vector3(0.2, 3.0, 0.2), Vector3(leg_x, 1.5, leg_z), Color(0.9, 0.9, 0.88), false, tower)
	_add_box("Cabin", Vector3(2.6, 1.8, 2.6), Vector3(0, 3.9, 0), Color(0.92, 0.35, 0.2), false, tower)
	_add_box("CabinRoof", Vector3(3.0, 0.2, 3.0), Vector3(0, 4.9, 0), Color(0.95, 0.95, 0.92), false, tower)


func _build_city_skyline() -> void:
	# Towers that give Durban its skyline: the CBD core west of the starting
	# block and the hotel row facing the sea along Marine Parade.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4031
	var tints := [Color(0.95, 0.93, 0.88), Color(0.86, 0.88, 0.90), Color(0.92, 0.86, 0.76), Color(0.80, 0.82, 0.80), Color(0.97, 0.97, 0.95)]
	var index := 0
	# CBD core (west and north/south of the playable block, clear of the corridors).
	for x in [-48.0, -78.0, -108.0, -138.0]:
		for z in [-95.0, -62.0, -30.0, 30.0, 62.0, 95.0]:
			var height := rng.randf_range(22.0, 72.0) * (1.0 if absf(x) < 100.0 else 0.75)
			var footprint := Vector3(rng.randf_range(16.0, 22.0), height, rng.randf_range(16.0, 22.0))
			_add_tower("CBD_Tower_%02d" % index, Vector3(x, 0, z), footprint, tints[index % tints.size()], index % 3)
			index += 1
	for z in [-150.0, -120.0, 120.0, 150.0]:
		for x in [-40.0, 40.0]:
			var height := rng.randf_range(18.0, 46.0)
			_add_tower("CBD_Tower_%02d" % index, Vector3(x, 0, z), Vector3(18.0, height, 18.0), tints[index % tints.size()], index % 3)
			index += 1
	# Beachfront hotel row (west side of Marine Parade).
	for z in [-300.0, -268.0, -236.0, -204.0, -172.0, -140.0, -108.0]:
		var height := rng.randf_range(45.0, 95.0)
		_add_tower("Beachfront_Hotel_%02d" % index, Vector3(MARINE_PARADE_X - 26.0, 0, z), Vector3(20.0, height, 26.0), tints[index % tints.size()], 0)
		index += 1


func _add_tower(node_name: String, base: Vector3, size: Vector3, tint: Color, style: int) -> void:
	_add_box(node_name, size, base + Vector3(0, size.y * 0.5, 0), tint, true, self, DurbanMaterials.facade(tint, style))
	# Solid ground floor podium, roof slab and rooftop plant so roofs read as roofs.
	_add_box(node_name + "_Podium", Vector3(size.x + 0.6, 4.2, size.z + 0.6), base + Vector3(0, 2.1, 0), tint, false, self, DurbanMaterials.concrete(tint.darkened(0.15)))
	_add_box(node_name + "_RoofSlab", Vector3(size.x + 0.4, 0.5, size.z + 0.4), base + Vector3(0, size.y + 0.25, 0), Color.WHITE, false, self, DurbanMaterials.concrete())
	_add_box(node_name + "_Plant", Vector3(size.x * 0.35, 2.6, size.z * 0.35), base + Vector3(0, size.y + 1.8, 0), Color.WHITE, false, self, DurbanMaterials.concrete(Color(0.75, 0.75, 0.73)))


func _add_civic_hall(parent: Node3D, origin: Vector3, title_text: String) -> void:
	# Edwardian civic hall: stone block, columned portico facing the CBD (-x),
	# green copper central dome and four corner domes.
	var stone := DurbanMaterials.concrete(CITY_HALL_STONE)
	var copper := DurbanMaterials.paint(COPPER_DOME, 0.45, 0.35)
	_add_box("Landmark_CityHall_Main", Vector3(26, 15, 38), origin + Vector3(0, 7.5, 0), CITY_HALL_STONE, true, parent, stone)
	_add_box("Landmark_CityHall_Cornice", Vector3(27.2, 0.9, 39.2), origin + Vector3(0, 15.3, 0), CITY_HALL_STONE, false, parent, DurbanMaterials.concrete(CITY_HALL_STONE.darkened(0.12)))
	_add_box("Landmark_CityHall_Attic", Vector3(24, 1.8, 36), origin + Vector3(0, 16.6, 0), CITY_HALL_STONE, false, parent, stone)
	_add_box("Landmark_CityHall_Plinth", Vector3(27.5, 1.4, 39.5), origin + Vector3(0, 0.7, 0), CITY_HALL_STONE, false, parent, DurbanMaterials.concrete(CITY_HALL_STONE.darkened(0.2)))
	# Tall arched windows on all four sides.
	for side in [-1.0, 1.0]:
		for row in range(2):
			for k in range(9):
				var wz := -16.0 + float(k) * 4.0
				if side < 0.0 and absf(wz) < 9.0:
					continue
				_add_box("Landmark_CityHall_Window", Vector3(0.12, 3.6, 1.6), origin + Vector3(side * 13.04, 4.2 + float(row) * 6.0, wz), Color.BLACK, false, parent, DurbanMaterials.glass())
			for k in range(6):
				_add_box("Landmark_CityHall_SideWindow", Vector3(1.6, 3.6, 0.12), origin + Vector3(-10.0 + float(k) * 4.0, 4.2 + float(row) * 6.0, side * 19.04), Color.BLACK, false, parent, DurbanMaterials.glass())
	# Portico: steps, columns, entablature and pediment.
	var front_x := origin.x - 13.0
	_add_box("Landmark_CityHall_Steps", Vector3(8, 1.2, 20), Vector3(front_x - 4.0, 0.6, origin.z), CITY_HALL_STONE, true, parent, DurbanMaterials.concrete(CITY_HALL_STONE.darkened(0.1)))
	for c in range(6):
		_add_cylinder(parent, "Landmark_CityHall_Column_%d" % c, 0.65, 11.0, Vector3(front_x - 5.5, 6.7, origin.z - 7.5 + float(c) * 3.0), stone)
	_add_box("Landmark_CityHall_Entablature", Vector3(8, 1.6, 20), Vector3(front_x - 4.0, 13.0, origin.z), CITY_HALL_STONE, false, parent, stone)
	var pediment := MeshInstance3D.new()
	pediment.name = "Landmark_CityHall_Pediment"
	var prism := PrismMesh.new()
	prism.size = Vector3(20.0, 4.0, 8.0)
	pediment.mesh = prism
	pediment.material_override = stone
	pediment.position = Vector3(front_x - 4.0, 15.8, origin.z)
	pediment.rotation_degrees = Vector3(0, 90, 0)
	parent.add_child(pediment)
	# Central drum, copper dome and lantern.
	_add_cylinder(parent, "Landmark_CityHall_Drum", 6.0, 7.0, origin + Vector3(0, 21.0, 0), stone)
	_add_cylinder(parent, "Landmark_CityHall_DrumRing", 6.5, 0.8, origin + Vector3(0, 24.6, 0), DurbanMaterials.concrete(CITY_HALL_STONE.darkened(0.12)))
	_add_dome(parent, "Landmark_CityHall_Dome", 6.6, origin + Vector3(0, 24.8, 0), 1.25, copper)
	_add_cylinder(parent, "Landmark_CityHall_Lantern", 1.1, 3.2, origin + Vector3(0, 34.6, 0), stone)
	_add_dome(parent, "Landmark_CityHall_LanternCap", 1.3, origin + Vector3(0, 36.2, 0), 1.4, copper)
	_add_cylinder(parent, "Landmark_CityHall_Finial", 0.12, 2.4, origin + Vector3(0, 39.0, 0), DurbanMaterials.paint(Color(0.75, 0.62, 0.30), 0.3, 0.8))
	for corner_x in [-1.0, 1.0]:
		for corner_z in [-1.0, 1.0]:
			var corner := origin + Vector3(corner_x * 10.0, 0, corner_z * 15.5)
			_add_cylinder(parent, "Landmark_CityHall_Turret", 2.3, 4.0, corner + Vector3(0, 19.4, 0), stone)
			_add_dome(parent, "Landmark_CityHall_TurretDome", 2.5, corner + Vector3(0, 21.4, 0), 1.3, copper)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 44, 0))


func _add_stadium_arch(parent: Node3D, origin: Vector3, title_text: String) -> void:
	# Oval white bowl, open to the sky, with the signature arch running along
	# the long (north-south) axis and splitting into two legs at the south end.
	var white := DurbanMaterials.paint(STADIUM_WHITE, 0.35)
	var white_two_sided := StandardMaterial3D.new()
	white_two_sided.albedo_color = STADIUM_WHITE
	white_two_sided.roughness = 0.4
	white_two_sided.cull_mode = BaseMaterial3D.CULL_DISABLED
	var seats := StandardMaterial3D.new()
	seats.albedo_color = Color(0.42, 0.46, 0.52)
	seats.roughness = 0.8
	seats.cull_mode = BaseMaterial3D.CULL_DISABLED

	var bowl_root := Node3D.new()
	bowl_root.name = "Landmark_Stadium_Bowl"
	bowl_root.position = origin
	bowl_root.scale = Vector3(1.0, 1.0, 1.35)
	parent.add_child(bowl_root)
	var outer := MeshInstance3D.new()
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 33.0
	outer_mesh.bottom_radius = 30.0
	outer_mesh.height = 17.0
	outer_mesh.radial_segments = 64
	outer_mesh.cap_top = false
	outer.mesh = outer_mesh
	outer.material_override = white_two_sided
	outer.position = Vector3(0, 8.5, 0)
	bowl_root.add_child(outer)
	var stands := MeshInstance3D.new()
	var stands_mesh := CylinderMesh.new()
	stands_mesh.top_radius = 31.5
	stands_mesh.bottom_radius = 19.0
	stands_mesh.height = 15.0
	stands_mesh.radial_segments = 64
	stands_mesh.cap_top = false
	stands_mesh.cap_bottom = false
	stands.mesh = stands_mesh
	stands.material_override = seats
	stands.position = Vector3(0, 8.7, 0)
	bowl_root.add_child(stands)
	var roof := MeshInstance3D.new()
	var roof_mesh := TorusMesh.new()
	roof_mesh.inner_radius = 24.0
	roof_mesh.outer_radius = 34.5
	roof_mesh.rings = 64
	roof.mesh = roof_mesh
	roof.material_override = white_two_sided
	roof.position = Vector3(0, 17.2, 0)
	roof.scale = Vector3(1.0, 0.16, 1.0)
	bowl_root.add_child(roof)
	_add_box("Landmark_Stadium_Pitch", Vector3(30, 0.3, 42), origin + Vector3(0, 1.3, 0), Color.WHITE, false, parent, DurbanMaterials.grass())
	for line_z in [-20.5, 0.0, 20.5]:
		_add_box("Landmark_Stadium_PitchLine", Vector3(30, 0.05, 0.25), origin + Vector3(0, 1.48, line_z), Color.WHITE, false, parent, DurbanMaterials.paint(Color(0.95, 0.95, 0.95)))
	_add_box("Landmark_Stadium_Collision", Vector3(66, 17, 89), origin + Vector3(0, 8.5, 0), STADIUM_WHITE, true, parent, white)
	(parent.get_node("Landmark_Stadium_Collision") as MeshInstance3D).visible = false

	# Arch: parabola along z. Main span from the north foot to a split point,
	# then two legs to the south feet.
	var half_span := 66.0
	var peak := 72.0
	var split_z := -40.0
	var segments := 30
	var points: Array[Vector3] = []
	for i in range(segments + 1):
		var z := lerpf(half_span, split_z, float(i) / float(segments))
		points.append(origin + Vector3(0, peak * (1.0 - pow(z / half_span, 2.0)), z))
	_add_tube_path(parent, "Landmark_Stadium_Arch", points, 1.3, white)
	for leg_side in [-1.0, 1.0]:
		var leg: Array[Vector3] = []
		for i in range(9):
			var t := float(i) / 8.0
			var z := lerpf(split_z, -half_span, t)
			leg.append(origin + Vector3(leg_side * 7.0 * t, peak * (1.0 - pow(z / half_span, 2.0)), z))
		_add_tube_path(parent, "Landmark_Stadium_ArchLeg", leg, 1.1, white)
	# Cable-car style car at the top of the arch.
	_add_box("Landmark_Stadium_SkyCar", Vector3(3.0, 2.0, 3.5), origin + Vector3(0, peak + 1.4, 0), Color(0.2, 0.25, 0.3), false, parent, DurbanMaterials.glass())
	_add_landmark_label(parent, title_text, origin + Vector3(0, peak + 9.0, 0))


func _add_waterfront_complex(parent: Node3D, origin: Vector3, title_text: String) -> void:
	# Marine theme park beside the sea: a large stranded cargo-ship hull
	# (original design) beside blue pools and water-slide towers.
	var ship := Node3D.new()
	ship.name = "Landmark_uShaka_Ship"
	ship.position = origin + Vector3(8, 0, 0)
	ship.rotation_degrees = Vector3(0, 8, 3.5)
	parent.add_child(ship)
	var rust := DurbanMaterials.roof_metal(Color(0.55, 0.26, 0.17))
	var black := DurbanMaterials.paint(Color(0.08, 0.08, 0.09), 0.55)
	var white := DurbanMaterials.paint(Color(0.9, 0.9, 0.86), 0.6)
	_add_box("Hull", Vector3(14, 8, 46), Vector3(0, 4, 0), Color.WHITE, true, ship, rust)
	_add_box("HullTopBand", Vector3(14.3, 2.2, 46.3), Vector3(0, 8.6, 0), Color.WHITE, false, ship, black)
	var bow := MeshInstance3D.new()
	var bow_mesh := PrismMesh.new()
	bow_mesh.size = Vector3(14.0, 9.0, 10.8)
	bow.mesh = bow_mesh
	bow.material_override = rust
	bow.position = Vector3(0, 4.85, 27.9)
	bow.rotation_degrees = Vector3(90, 0, 0)
	ship.add_child(bow)
	_add_box("Deck", Vector3(13.6, 0.3, 45.5), Vector3(0, 9.75, 0), Color.WHITE, false, ship, DurbanMaterials.paint(Color(0.42, 0.33, 0.25), 0.9))
	_add_box("Bridge", Vector3(11, 6, 10), Vector3(0, 12.9, -14), Color.WHITE, false, ship, white)
	_add_box("BridgeWindows", Vector3(11.1, 1.2, 10.1), Vector3(0, 14.6, -14), Color.WHITE, false, ship, DurbanMaterials.glass())
	for funnel_z in [-3.0, 5.0]:
		_add_cylinder(ship, "Funnel", 1.6, 8.0, Vector3(0, 14.0, funnel_z), DurbanMaterials.paint(Color(0.85, 0.45, 0.12), 0.5))
		_add_cylinder(ship, "FunnelTop", 1.65, 1.4, Vector3(0, 18.6, funnel_z), black)
	for mast_z in [-20.0, 16.0]:
		_add_cylinder(ship, "Mast", 0.25, 16.0, Vector3(0, 17.5, mast_z), white)
	# Pools and slide towers on the landward side.
	var pool_water := DurbanMaterials.paint(Color(0.12, 0.62, 0.72), 0.05, 0.1)
	for pool_index in range(3):
		var pz := origin.z - 22.0 + float(pool_index) * 18.0
		_add_box("Landmark_uShaka_PoolEdge_%d" % pool_index, Vector3(16, 0.5, 13), Vector3(origin.x - 16.0, 0.25, pz), Color.WHITE, true, parent, DurbanMaterials.concrete(Color(0.95, 0.93, 0.88)))
		_add_box("Landmark_uShaka_Pool_%d" % pool_index, Vector3(14, 0.1, 11), Vector3(origin.x - 16.0, 0.52, pz), Color.WHITE, false, parent, pool_water)
	for slide_index in range(2):
		var sx := origin.x - 32.0
		var sz := origin.z - 10.0 + float(slide_index) * 22.0
		_add_box("Landmark_uShaka_SlideTower_%d" % slide_index, Vector3(3, 14, 3), Vector3(sx, 7, sz), Color.WHITE, true, parent, DurbanMaterials.paint(Color(0.95, 0.75, 0.2), 0.5))
		var slide_points: Array[Vector3] = []
		for i in range(10):
			var t := float(i) / 9.0
			slide_points.append(Vector3(sx + 12.0 * t, 13.5 * (1.0 - t) + 0.8, sz + 6.0 * sin(t * PI)))
		_add_tube_path(parent, "Landmark_uShaka_Slide_%d" % slide_index, slide_points, 0.9, DurbanMaterials.paint([Color(0.15, 0.45, 0.85), Color(0.9, 0.25, 0.3)][slide_index], 0.3))
	_add_landmark_label(parent, title_text, origin + Vector3(0, 28, 0))


func _build_township_housing(parent: Node3D, kind: int) -> void:
	# Small family homes on plots, facing the main road through each area.
	# kind 0 = Cato Manor (mix of formal homes and corrugated-iron dwellings),
	# kind 1 = KwaMashu (rows of four-room houses), kind 2 = Umlazi (larger mixed homes).
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + kind * 17
	var walls := [
		Color(0.93, 0.89, 0.78), Color(0.80, 0.86, 0.80), Color(0.86, 0.78, 0.70),
		Color(0.76, 0.82, 0.88), Color(0.94, 0.84, 0.62), Color(0.88, 0.72, 0.70),
		Color(0.90, 0.90, 0.88)
	]
	var roofs := [Color(0.62, 0.64, 0.66), Color(0.55, 0.22, 0.18), Color(0.22, 0.40, 0.32), Color(0.45, 0.46, 0.48)]
	var shop_names := ["SPAZA SHOP", "TUCK SHOP", "HAIR SALON", "SHISANYAMA", "PHONE REPAIRS", "TAILOR"]
	var house_index := 0
	for side_x in [-1.0, 1.0]:
		for column in range(4):
			var x: float = side_x * (15.0 + float(column) * 11.0)
			for side_z in [-1.0, 1.0]:
				for row in range(6):
					var z: float = side_z * (14.0 + float(row) * 11.0)
					# Keep the regional landmark site clear.
					if side_x > 0.0 and side_z < 0.0 and column >= 3 and row <= 4:
						continue
					var jitter := Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-1.0, 1.0))
					var informal := kind == 0 and rng.randf() < 0.35
					var size := Vector3(
						rng.randf_range(5.5, 7.0) if kind != 2 else rng.randf_range(6.5, 9.0),
						rng.randf_range(2.6, 3.0),
						rng.randf_range(6.0, 7.5) if kind != 1 else 7.0
					)
					if informal:
						size = Vector3(rng.randf_range(3.5, 4.8), 2.4, rng.randf_range(4.0, 5.5))
					var shop: String = "" if rng.randf() > 0.07 else shop_names[house_index % shop_names.size()]
					_add_house(parent, Vector3(x, 0, z) + jitter, size, walls[rng.randi() % walls.size()], roofs[rng.randi() % roofs.size()], informal, shop, house_index)
					if rng.randf() < 0.3:
						_add_tree(parent, Vector3(x + side_x * 4.5, 0, z + rng.randf_range(-3.0, 3.0)), rng.randf_range(4.5, 7.0), house_index)
					house_index += 1


func _add_house(parent: Node3D, base: Vector3, size: Vector3, wall: Color, roof_colour: Color, informal: bool, shop_name: String, index: int) -> void:
	var house := Node3D.new()
	house.name = "House_%03d" % index
	house.position = base
	# Front faces the main road at x = 0.
	var facing := -signf(base.x)
	parent.add_child(house)
	var wall_material := DurbanMaterials.roof_metal(roof_colour.lightened(0.2)) if informal else DurbanMaterials.plaster(wall)
	_add_box("Walls", size, Vector3(0, size.y * 0.5, 0), wall, true, house, wall_material)
	var roof_material := DurbanMaterials.roof_metal(roof_colour)
	if informal:
		var roof_sheet := MeshInstance3D.new()
		var sheet := BoxMesh.new()
		sheet.size = Vector3(size.x + 0.5, 0.06, size.z + 0.5)
		roof_sheet.mesh = sheet
		roof_sheet.material_override = roof_material
		roof_sheet.position = Vector3(0, size.y + 0.2, 0)
		roof_sheet.rotation_degrees = Vector3(0, 0, 5.0 * facing)
		house.add_child(roof_sheet)
		for tyre_index in range(2):
			_add_box("RoofWeight", Vector3(0.5, 0.18, 0.5), Vector3(-0.8 + float(tyre_index) * 1.6, size.y + 0.35, 0.6 - float(tyre_index)), Color(0.08, 0.08, 0.08), false, house)
	else:
		var roof := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(size.x + 0.7, 1.3, size.z + 0.7)
		roof.mesh = prism
		roof.material_override = roof_material
		roof.position = Vector3(0, size.y + 0.65, 0)
		house.add_child(roof)
		var gable_wall := DurbanMaterials.plaster(wall)
		_add_box("Fascia", Vector3(size.x + 0.72, 0.18, size.z + 0.72), Vector3(0, size.y + 0.05, 0), Color.WHITE, false, house, gable_wall)
	var front_x := facing * (size.x * 0.5 + 0.03)
	var frame := DurbanMaterials.paint(Color(0.92, 0.92, 0.9), 0.5)
	_add_box("Door", Vector3(0.08, 2.05, 0.9), Vector3(front_x, 1.03, -size.z * 0.18), Color.WHITE, false, house, DurbanMaterials.paint([Color(0.35, 0.22, 0.14), Color(0.15, 0.3, 0.45), Color(0.5, 0.12, 0.1)][index % 3], 0.6))
	for wz in [size.z * 0.22, -size.z * 0.42 if size.z > 6.2 else size.z * 0.22]:
		_add_box("WindowFrame", Vector3(0.07, 1.25, 1.25), Vector3(front_x, 1.55, wz), Color.WHITE, false, house, frame)
		_add_box("Window", Vector3(0.09, 1.05, 1.05), Vector3(front_x, 1.55, wz), Color.WHITE, false, house, DurbanMaterials.glass())
	if not informal and index % 3 != 1:
		# Low boundary wall with a gate gap, common on suburban plots.
		var wall_x := facing * (size.x * 0.5 + 2.6)
		var boundary := DurbanMaterials.plaster(wall.darkened(0.08))
		for seg_side in [-1.0, 1.0]:
			_add_box("BoundaryWall", Vector3(0.22, 1.1, size.z * 0.38), Vector3(wall_x, 0.55, seg_side * size.z * 0.31 + 0.5), wall, true, house, boundary)
	if shop_name != "":
		_add_box("ShopBoard", Vector3(0.12, 0.8, size.z * 0.7), Vector3(facing * (size.x * 0.5 + 0.1), size.y - 0.35, 0), Color.WHITE, false, house, DurbanMaterials.paint([Color(0.85, 0.15, 0.12), Color(0.1, 0.35, 0.65), Color(0.95, 0.75, 0.1)][index % 3], 0.5))
		_add_board_text(house, "ShopText", shop_name, Vector3(facing * (size.x * 0.5 + 0.1), size.y - 0.35, 0), Vector3(facing, 0, 0), 0.07, 40, 0.01, 5)


func _add_tree(parent: Node3D, base: Vector3, height: float, index: int) -> void:
	_add_cylinder(parent, "TreeTrunk_%03d" % index, 0.22, height * 0.55, base + Vector3(0, height * 0.275, 0), DurbanMaterials.paint(Color(0.30, 0.22, 0.15), 0.95))
	var greens := [Color(0.22, 0.38, 0.16), Color(0.28, 0.42, 0.18), Color(0.18, 0.32, 0.15)]
	for blob in range(3):
		var canopy := MeshInstance3D.new()
		canopy.name = "TreeCanopy_%03d_%d" % [index, blob]
		var sphere := SphereMesh.new()
		sphere.radius = height * (0.28 - float(blob) * 0.04)
		sphere.height = sphere.radius * 1.6
		canopy.mesh = sphere
		canopy.material_override = DurbanMaterials.foliage(greens[(index + blob) % greens.size()])
		canopy.position = base + Vector3([0.0, 0.9, -0.8][blob], height * (0.68 + float(blob) * 0.06), [0.0, 0.6, -0.5][blob])
		parent.add_child(canopy)


func _add_palm(parent: Node3D, base: Vector3, height: float, index: int) -> void:
	var trunk_material := DurbanMaterials.concrete(Color(0.62, 0.55, 0.45))
	var lean := Vector3(cos(float(index) * 1.7), 0, sin(float(index) * 1.7))
	var points: Array[Vector3] = []
	for i in range(6):
		var t := float(i) / 5.0
		points.append(base + Vector3(lean.x * t * t * height * 0.12, t * height, lean.z * t * t * height * 0.12))
	_add_tube_path(parent, "PalmTrunk_%03d" % index, points, 0.24, trunk_material)
	var top: Vector3 = points[points.size() - 1]
	var frond_material := DurbanMaterials.foliage(Color(0.26, 0.44, 0.18))
	for frond in range(9):
		var pivot := Node3D.new()
		pivot.name = "PalmFrond_%03d_%d" % [index, frond]
		pivot.position = top
		pivot.rotation = Vector3(deg_to_rad(-28.0 - float(frond % 3) * 9.0), float(frond) * TAU / 9.0 + float(index), 0)
		parent.add_child(pivot)
		var leaf := MeshInstance3D.new()
		var leaf_mesh := BoxMesh.new()
		leaf_mesh.size = Vector3(0.9, 0.04, 4.4)
		leaf.mesh = leaf_mesh
		leaf.material_override = frond_material
		leaf.position = Vector3(0, 0, -2.1)
		leaf.rotation_degrees = Vector3(-12, 0, 0)
		pivot.add_child(leaf)
	for nut in range(3):
		var coconut := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.2
		sphere.height = 0.4
		coconut.mesh = sphere
		coconut.material_override = DurbanMaterials.paint(Color(0.35, 0.28, 0.12), 0.8)
		coconut.position = top + Vector3(cos(float(nut) * 2.1) * 0.3, -0.35, sin(float(nut) * 2.1) * 0.3)
		parent.add_child(coconut)


func _add_tube_path(parent: Node3D, node_name: String, points: Array[Vector3], radius: float, material: Material) -> void:
	# Chains cylinders between consecutive points (arches, palm trunks, slides).
	for i in range(points.size() - 1):
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var length := a.distance_to(b)
		if length < 0.001:
			continue
		var segment := MeshInstance3D.new()
		segment.name = "%s_%02d" % [node_name, i]
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = length + radius * 0.6
		mesh.radial_segments = 16
		segment.mesh = mesh
		segment.material_override = material
		var up := (b - a) / length
		var basis := Basis(Quaternion(Vector3.UP, up))
		segment.transform = Transform3D(basis, (a + b) * 0.5)
		parent.add_child(segment)


func _add_cylinder(parent: Node3D, node_name: String, radius: float, height: float, centre: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = centre
	parent.add_child(mesh_instance)


func _add_dome(parent: Node3D, node_name: String, radius: float, base_centre: Vector3, height_ratio: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius
	mesh.is_hemisphere = true
	mesh.radial_segments = 32
	mesh.rings = 16
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = base_centre
	mesh_instance.scale = Vector3(1.0, height_ratio, 1.0)
	parent.add_child(mesh_instance)


func _add_board_text(parent: Node3D, node_name: String, wording: String, board_centre: Vector3, normal: Vector3, offset: float, font_size: int, pixel_size: float, outline: int) -> void:
	# One-sided labels on each face so lettering never appears mirrored.
	for face in [1.0, -1.0]:
		var direction: Vector3 = normal * face
		var label := Label3D.new()
		label.name = node_name + ("_Front" if face > 0.0 else "_Back")
		label.text = wording
		label.font_size = font_size
		label.pixel_size = pixel_size
		label.outline_size = outline
		label.double_sided = false
		label.position = board_centre + direction * offset
		label.rotation.y = atan2(direction.x, direction.z)
		parent.add_child(label)


func _material_for(colour: Color) -> Material:
	if colour == ASPHALT:
		return DurbanMaterials.asphalt()
	if colour == PAVEMENT:
		return DurbanMaterials.pavement()
	for palette: Array in BUILDING_PALETTES:
		if palette.has(colour):
			return DurbanMaterials.plaster(colour)
	return DurbanMaterials.paint(colour, 0.8)

func _add_heritage_centre(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_CatoHeritage_Main", Vector3(28, 6, 20), origin + Vector3(0, 3, 0), Color(0.72, 0.62, 0.47), true, parent, DurbanMaterials.facade(Color(0.86, 0.76, 0.60), 2))
	_add_box("Landmark_CatoHeritage_Entry", Vector3(9, 8, 5), origin + Vector3(0, 4, -12), Color(0.55, 0.48, 0.37), true, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 11, 0))


func _add_transport_retail_node(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_BridgeCity_Retail", Vector3(48, 9, 32), origin + Vector3(0, 4.5, 0), Color(0.65, 0.67, 0.64), true, parent, DurbanMaterials.facade(Color(0.90, 0.92, 0.94), 1))
	_add_box("Landmark_BridgeCity_TransitCanopy", Vector3(38, 1.2, 9), origin + Vector3(0, 10, 22), Color(0.34, 0.43, 0.47), false, parent)
	_add_retail_parking(parent, origin + Vector3(-38, 0, 0))
	_add_landmark_label(parent, title_text, origin + Vector3(0, 13, 0))


func _add_retail_parking(parent: Node3D, centre: Vector3) -> void:
	# Open-air parking with bay lines and parked cars, typical of township malls.
	_add_box("RetailParking", Vector3(22, 0.1, 40), centre + Vector3(0, 0.03, 0), ASPHALT, false, parent)
	var car_colours := [Color(0.85, 0.85, 0.83), Color(0.12, 0.13, 0.15), Color(0.55, 0.08, 0.08), Color(0.6, 0.62, 0.65), Color(0.15, 0.25, 0.45)]
	for row in [-1.0, 1.0]:
		for bay in range(12):
			var z := -16.5 + float(bay) * 3.0
			_add_box("ParkingLine", Vector3(5.0, 0.02, 0.12), centre + Vector3(row * 6.5, 0.09, z - 1.5), Color(0.9, 0.9, 0.88), false, parent)
			if (bay * 7 + int(row + 1.0) * 3) % 5 < 3:
				var car_centre := centre + Vector3(row * 6.5, 0, z)
				var paint := DurbanMaterials.paint(car_colours[(bay + int(row + 1.0)) % car_colours.size()], 0.25, 0.4)
				_add_box("ParkedCar", Vector3(4.2, 0.75, 1.8), car_centre + Vector3(0, 0.6, 0), Color.WHITE, true, parent, paint)
				_add_box("ParkedCarCabin", Vector3(2.2, 0.6, 1.6), car_centre + Vector3(-0.2, 1.25, 0), Color.WHITE, false, parent, DurbanMaterials.glass())


func _add_retail_centre(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_UmlaziMegaCity_Main", Vector3(52, 8, 34), origin + Vector3(0, 4, 0), Color(0.70, 0.68, 0.60), true, parent, DurbanMaterials.facade(Color(0.95, 0.90, 0.82), 1))
	_add_retail_parking(parent, origin + Vector3(-38, 0, 0))
	_add_box("Landmark_UmlaziMegaCity_Entry", Vector3(18, 10, 5), origin + Vector3(0, 5, -19), Color(0.54, 0.59, 0.57), true, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 14, 0))


func _add_landmark_label(parent: Node3D, title_text: String, position: Vector3) -> void:
	var label := Label3D.new()
	label.name = "LandmarkLabel"
	label.text = title_text
	label.font_size = 30
	label.outline_size = 7
	label.position = position
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)


func _add_box(node_name: String, dimensions: Vector3, centre: Vector3, colour: Color, solid: bool, parent: Node3D = null, material: Material = null) -> void:
	var target_parent: Node3D = self if parent == null else parent
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material if material != null else _material_for(colour)
	mesh_instance.position = centre
	target_parent.add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.name = node_name + "_Collision"
		body.position = centre
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		target_parent.add_child(body)
