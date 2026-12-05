extends Node3D

## Lightweight fictional police-response visuals and pursuit prototype.
## Movement is direct game-space steering, not road navigation or real police procedure.

@export var player_path: NodePath = ^"../Player"

const OFFICER_SPEED := 3.2
const VEHICLE_SPEED := 7.5
const VEHICLE_ACCELERATION := 5.0
const VEHICLE_BRAKING := 9.0
const VEHICLE_WAYPOINT_RADIUS := 2.8
const VEHICLE_ROUTE_SNAP_LIMIT := 65.0
const SEARCH_REACQUIRE_RADIUS := 18.0
const OFFICER_WARNING_RANGE := 6.5
const CAPTURE_DISTANCE := 1.8
const CAPTURE_HOLD_SECONDS := 1.2
const COMPLY_WINDOW_SECONDS := 3.5
const OBSTACLE_CHECK_DISTANCE := 5.0
const ARREST_FINE := 200

var player: CharacterBody3D
var officers: Array[CharacterBody3D] = []
var patrol_vehicle: Node3D
var search_centre := Vector3.ZERO
var search_grace := 0.0
var active_phase := "Clear"
var warning_active := false
var capture_hold := 0.0
var comply_window := 0.0
var arrest_prompt_sent := false
var road_route := PackedVector3Array()
var road_route_index := 0
var road_recalculation_timer := 0.0
var road_route_status := "Awaiting route"
var patrol_vehicle_speed := 0.0

var uniform_material: StandardMaterial3D
var trouser_material: StandardMaterial3D
var skin_material: StandardMaterial3D
var vehicle_material: StandardMaterial3D
var glass_material: StandardMaterial3D
var tyre_material: StandardMaterial3D


func _ready() -> void:
	player = get_node_or_null(player_path) as CharacterBody3D
	_create_materials()
	WantedSystem.wanted_state_changed.connect(_on_wanted_state_changed)
	_on_wanted_state_changed(WantedSystem.wanted_stars, WantedSystem.get_phase_name())


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return

	if active_phase == "Pursuit":
		_move_officers_towards_player(delta)
		_move_vehicle_towards_player(delta)
		_update_player_detection(delta)
	elif active_phase == "Search":
		search_grace = maxf(0.0, search_grace - delta)
		if search_grace <= 0.0 and player.global_position.distance_to(search_centre) <= SEARCH_REACQUIRE_RADIUS:
			WantedSystem.renew_pursuit()


func _on_wanted_state_changed(stars: int, phase_name: String) -> void:
	active_phase = phase_name
	if stars <= 0 or phase_name == "Clear":
		_hide_response()
		road_route = PackedVector3Array()
		road_route_index = 0
		road_recalculation_timer = 0.0
		road_route_status = "Inactive"
		patrol_vehicle_speed = 0.0
		warning_active = false
		capture_hold = 0.0
		comply_window = 0.0
		arrest_prompt_sent = false
		return

	_spawn_response(stars)

	if phase_name == "Reported":
		WantedSystem.start_pursuit()
	elif phase_name == "Search":
		search_centre = player.global_position if is_instance_valid(player) else global_position
		search_grace = 3.0


func _spawn_response(stars: int) -> void:
	if not is_instance_valid(player):
		return

	var officer_count := mini(3, maxi(1, stars))
	while officers.size() < officer_count:
		var index := officers.size()
		var officer := _create_officer()
		officer.name = "Response_Officer_%02d" % (index + 1)
		officer.global_position = player.global_position + Vector3(-8.0 + float(index) * 5.0, 0.0, -18.0 - float(index) * 3.0)
		add_child(officer)
		officers.append(officer)

	if stars >= 2 and not is_instance_valid(patrol_vehicle):
		patrol_vehicle = _create_patrol_vehicle()
		patrol_vehicle.name = "Police_Patrol_Vehicle"
		patrol_vehicle.global_position = player.global_position + Vector3(0.0, 0.0, -30.0)
		add_child(patrol_vehicle)


func _create_officer() -> CharacterBody3D:
	var officer := CharacterBody3D.new()
	officer.collision_layer = 0
	officer.collision_mask = 1

	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = 0.88
	officer.add_child(collision)

	_add_mesh(officer, CapsuleMesh.new(), Vector3(0, 1.0, 0), uniform_material)
	_add_mesh(officer, SphereMesh.new(), Vector3(0, 1.83, 0), skin_material, Vector3(0.22, 0.22, 0.22))
	_add_mesh(officer, BoxMesh.new(), Vector3(0, 1.08, -0.20), uniform_material, Vector3(0.34, 0.25, 0.12))
	_add_mesh(officer, BoxMesh.new(), Vector3(0, 0.43, 0), trouser_material, Vector3(0.45, 0.76, 0.34))
	_add_mesh(officer, BoxMesh.new(), Vector3(0, 1.98, 0), uniform_material, Vector3(0.42, 0.12, 0.42))
	return officer


func _create_patrol_vehicle() -> Node3D:
	var vehicle := Node3D.new()
	_add_mesh(vehicle, BoxMesh.new(), Vector3(0, 0.62, 0), vehicle_material, Vector3(2.0, 0.72, 4.3))
	_add_mesh(vehicle, BoxMesh.new(), Vector3(0, 1.22, -0.12), vehicle_material, Vector3(1.72, 0.62, 2.15))
	_add_mesh(vehicle, BoxMesh.new(), Vector3(0, 1.24, -1.22), glass_material, Vector3(1.55, 0.42, 0.06))
	_add_mesh(vehicle, BoxMesh.new(), Vector3(0, 1.24, 0.98), glass_material, Vector3(1.55, 0.42, 0.06))
	_add_mesh(vehicle, BoxMesh.new(), Vector3(0, 1.61, -0.10), _material(Color(0.12, 0.25, 0.75)), Vector3(0.72, 0.12, 0.28))

	for side in [-1.0, 1.0]:
		for front_back in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.36
			wheel_mesh.bottom_radius = 0.36
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side * 1.02, 0.36, front_back * 1.35)
			wheel.rotation_degrees.z = 90
			wheel.material_override = tyre_material
			vehicle.add_child(wheel)
	return vehicle


func _move_officers_towards_player(delta: float) -> void:
	for index in range(officers.size()):
		var officer := officers[index]
		if not is_instance_valid(officer):
			continue
		var target := player.global_position + Vector3(float(index - 1) * 1.8, 0.0, 0.0)
		var direction := target - officer.global_position
		direction.y = 0.0
		if direction.length() > 1.3:
			var safe_direction := _steer_around_obstacles(officer.global_position + Vector3.UP * 0.8, direction.normalized(), OBSTACLE_CHECK_DISTANCE, officer)
			officer.velocity = safe_direction * OFFICER_SPEED
			officer.move_and_slide()
			officer.look_at(Vector3(target.x, officer.global_position.y, target.z), Vector3.UP)


func _move_vehicle_towards_player(delta: float) -> void:
	if not is_instance_valid(patrol_vehicle):
		return

	road_recalculation_timer -= delta
	if road_recalculation_timer <= 0.0 or road_route.is_empty():
		var route_result: Dictionary = DurbanRoadNetwork.get_route_details(
			patrol_vehicle.global_position,
			player.global_position,
			VEHICLE_ROUTE_SNAP_LIMIT
		)
		road_route = route_result.get("path", PackedVector3Array())
		road_route_index = 0
		road_recalculation_timer = 1.25
		road_route_status = "Route found" if route_result.get("success", false) else str(route_result.get("reason", "No connected route"))
		if road_route.is_empty():
			patrol_vehicle_speed = move_toward(patrol_vehicle_speed, 0.0, VEHICLE_BRAKING * delta)
			return

	# Skip waypoints already reached. Use ground-plane distance so small height
	# differences do not prevent the vehicle from advancing.
	while road_route_index < road_route.size():
		var waypoint := road_route[road_route_index]
		var flat_offset := Vector2(waypoint.x - patrol_vehicle.global_position.x, waypoint.z - patrol_vehicle.global_position.z)
		if flat_offset.length() <= VEHICLE_WAYPOINT_RADIUS:
			road_route_index += 1
		else:
			break

	if road_route_index >= road_route.size():
		patrol_vehicle_speed = move_toward(patrol_vehicle_speed, 0.0, VEHICLE_BRAKING * delta)
		return

	var next_waypoint := road_route[road_route_index]
	var offset := next_waypoint - patrol_vehicle.global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance <= 0.05:
		return

	var direction := offset / distance
	var current_forward := -patrol_vehicle.global_basis.z
	current_forward.y = 0.0
	current_forward = current_forward.normalized()
	var turn_angle := absf(current_forward.signed_angle_to(direction, Vector3.UP)) if current_forward.length_squared() > 0.01 else 0.0

	# Slow down for tight corners and when approaching a waypoint.
	var corner_factor := clampf(1.0 - turn_angle / PI, 0.35, 1.0)
	var approach_factor := clampf(distance / 9.0, 0.25, 1.0)
	var target_speed := VEHICLE_SPEED * minf(corner_factor, approach_factor)
	var acceleration := VEHICLE_BRAKING if target_speed < patrol_vehicle_speed else VEHICLE_ACCELERATION
	patrol_vehicle_speed = move_toward(patrol_vehicle_speed, target_speed, acceleration * delta)

	var safe_direction := _steer_around_obstacles(
		patrol_vehicle.global_position + Vector3.UP * 0.8,
		direction,
		OBSTACLE_CHECK_DISTANCE,
		patrol_vehicle
	)
	var movement_distance := minf(patrol_vehicle_speed * delta, distance)
	patrol_vehicle.global_position += safe_direction * movement_distance

	if safe_direction.length_squared() > 0.01:
		var desired_yaw := atan2(-safe_direction.x, -safe_direction.z)
		patrol_vehicle.rotation.y = lerp_angle(patrol_vehicle.rotation.y, desired_yaw, clampf(5.0 * delta, 0.0, 1.0))


func _steer_around_obstacles(origin: Vector3, direction: Vector3, distance: float, moving_body: Node3D) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * distance)
	if moving_body is CollisionObject3D:
		query.exclude = [(moving_body as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return direction
	var normal: Vector3 = hit.get("normal", Vector3.ZERO)
	normal.y = 0.0
	var adjusted := direction + normal.normalized() * 1.8
	return adjusted.normalized() if adjusted.length_squared() > 0.01 else direction


func _update_player_detection(delta: float) -> void:
	var closest_distance := INF
	var has_line_of_sight := false
	for officer in officers:
		if not is_instance_valid(officer):
			continue
		var distance := officer.global_position.distance_to(player.global_position)
		if distance < closest_distance:
			closest_distance = distance
			has_line_of_sight = _has_line_of_sight(officer)
	if closest_distance <= OFFICER_WARNING_RANGE and has_line_of_sight and not warning_active:
		warning_active = true
		WantedSystem.wanted_message.emit("Police warning: stop and press G to comply.")
	elif closest_distance > OFFICER_WARNING_RANGE * 1.8:
		warning_active = false
	if closest_distance <= CAPTURE_DISTANCE and has_line_of_sight:
		capture_hold += delta
		if capture_hold >= CAPTURE_HOLD_SECONDS and comply_window <= 0.0:
			comply_window = COMPLY_WINDOW_SECONDS
			arrest_prompt_sent = true
			WantedSystem.wanted_message.emit("Police have caught up. Press G to comply now.")
	else:
		capture_hold = 0.0
	if comply_window > 0.0:
		comply_window = maxf(0.0, comply_window - delta)
		if comply_window <= 0.0 and arrest_prompt_sent:
			WantedSystem.resolve_arrest(ARREST_FINE)
			arrest_prompt_sent = false
			warning_active = false


func _has_line_of_sight(officer: CharacterBody3D) -> bool:
	var origin := officer.global_position + Vector3.UP * 1.4
	var target := player.global_position + Vector3.UP * 1.0
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [officer.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == player


func try_comply() -> bool:
	if not warning_active or not is_instance_valid(player):
		return false
	var closest_distance := INF
	for officer in officers:
		if is_instance_valid(officer):
			closest_distance = minf(closest_distance, officer.global_position.distance_to(player.global_position))
	if closest_distance > OFFICER_WARNING_RANGE:
		return false
	WantedSystem.resolve_arrest(ARREST_FINE)
	warning_active = false
	comply_window = 0.0
	arrest_prompt_sent = false
	return true


func _hide_response() -> void:
	for officer in officers:
		if is_instance_valid(officer):
			officer.queue_free()
	officers.clear()
	if is_instance_valid(patrol_vehicle):
		patrol_vehicle.queue_free()
	patrol_vehicle = null


func _create_materials() -> void:
	uniform_material = _material(Color(0.08, 0.14, 0.27))
	trouser_material = _material(Color(0.045, 0.07, 0.13))
	skin_material = _material(Color(0.24, 0.14, 0.09))
	vehicle_material = _material(Color(0.84, 0.86, 0.87))
	glass_material = _material(Color(0.10, 0.20, 0.27))
	tyre_material = _material(Color(0.035, 0.035, 0.04))


func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.88
	return material


func _add_mesh(parent: Node3D, mesh_resource: PrimitiveMesh, mesh_position: Vector3, material: Material, mesh_scale: Vector3 = Vector3.ONE) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh_resource
	mesh_instance.position = mesh_position
	mesh_instance.scale = mesh_scale
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

