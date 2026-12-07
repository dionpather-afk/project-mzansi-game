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
	_build_corridors()
	_build_region_nodes()
	_build_landmarks()
	_build_daily_life()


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
	_add_waterfront_complex(self, Vector3(155, 0, 75), "uShaka Marine World")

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


func _add_civic_hall(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_CityHall_Main", Vector3(32, 13, 24), origin + Vector3(0, 6.5, 0), Color(0.72, 0.66, 0.54), true, parent)
	_add_box("Landmark_CityHall_Tower", Vector3(8, 28, 8), origin + Vector3(0, 20, -2), Color(0.76, 0.70, 0.58), true, parent)
	_add_box("Landmark_CityHall_Roof", Vector3(11, 2, 11), origin + Vector3(0, 35, -2), Color(0.42, 0.34, 0.26), false, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 39, 0))


func _add_stadium_arch(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_Stadium_Bowl", Vector3(58, 9, 38), origin + Vector3(0, 4.5, 0), Color(0.64, 0.66, 0.65), true, parent)
	# Segmented rising/falling arch gives a lightweight recognisable stadium silhouette.
	for index in range(13):
		var x := -30.0 + float(index) * 5.0
		var height := 12.0 + 24.0 * sin(float(index) / 12.0 * PI)
		_add_box("Landmark_Stadium_Arch_%02d" % index, Vector3(1.4, height, 1.4), origin + Vector3(x, 9.0 + height * 0.5, -2), Color(0.88, 0.88, 0.82), false, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 43, 0))


func _add_waterfront_complex(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_uShaka_Main", Vector3(44, 8, 28), origin + Vector3(0, 4, 0), Color(0.68, 0.73, 0.70), true, parent)
	_add_box("Landmark_uShaka_Tower", Vector3(10, 18, 10), origin + Vector3(-12, 13, -5), Color(0.56, 0.68, 0.69), true, parent)
	_add_box("Landmark_uShaka_Roof", Vector3(50, 2, 32), origin + Vector3(0, 9, 0), Color(0.30, 0.43, 0.48), false, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 22, 0))


func _add_heritage_centre(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_CatoHeritage_Main", Vector3(28, 6, 20), origin + Vector3(0, 3, 0), Color(0.72, 0.62, 0.47), true, parent)
	_add_box("Landmark_CatoHeritage_Entry", Vector3(9, 8, 5), origin + Vector3(0, 4, -12), Color(0.55, 0.48, 0.37), true, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 11, 0))


func _add_transport_retail_node(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_BridgeCity_Retail", Vector3(48, 9, 32), origin + Vector3(0, 4.5, 0), Color(0.65, 0.67, 0.64), true, parent)
	_add_box("Landmark_BridgeCity_TransitCanopy", Vector3(38, 1.2, 9), origin + Vector3(0, 10, 22), Color(0.34, 0.43, 0.47), false, parent)
	_add_landmark_label(parent, title_text, origin + Vector3(0, 13, 0))


func _add_retail_centre(parent: Node3D, origin: Vector3, title_text: String) -> void:
	_add_box("Landmark_UmlaziMegaCity_Main", Vector3(52, 8, 34), origin + Vector3(0, 4, 0), Color(0.70, 0.68, 0.60), true, parent)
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


func _add_box(node_name: String, dimensions: Vector3, centre: Vector3, colour: Color, solid: bool, parent: Node3D = null) -> void:
	var target_parent: Node3D = self if parent == null else parent
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.95
	mesh_instance.material_override = material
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
