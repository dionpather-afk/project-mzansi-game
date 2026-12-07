extends Node3D
class_name AmbientTrafficVehicle

## Lightweight ambient vehicle that follows a supplied road-graph route.
## Traffic awareness is limited to nearby vehicles on the same corridor.

static var active_vehicles: Array = []

const TRAFFIC_SIGNAL_APPROACH: Script = preload("res://scripts/vehicles/traffic_signal_approach.gd")

var route_points := PackedVector3Array()
var route_index := 0
var travel_speed := 7.0
var current_speed := 0.0
var acceleration_rate := 3.5
var moving_forward := true
var vehicle_colour := Color(0.55, 0.58, 0.62)
var vehicle_label := "Traffic_Car"


func configure(route: PackedVector3Array, speed: float, colour: Color, display_name: String, start_index: int) -> void:
	route_points = route
	travel_speed = maxf(1.0, speed)
	current_speed = travel_speed
	vehicle_colour = colour
	vehicle_label = display_name
	route_index = clampi(start_index, 0, maxi(0, route_points.size() - 1))
	if not route_points.is_empty():
		position = route_points[route_index]


func _ready() -> void:
	name = vehicle_label
	active_vehicles.append(self)
	_build_vehicle()


func _exit_tree() -> void:
	active_vehicles.erase(self)


func _process(delta: float) -> void:
	if route_points.size() < 2:
		return

	var target := route_points[route_index]
	var offset := target - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance <= 1.6:
		_advance_waypoint()
		return

	var direction := offset / distance
	var desired_speed := _calculate_turn_speed(direction)
	desired_speed = _apply_vehicle_spacing(direction, desired_speed)
	desired_speed = _apply_pedestrian_safety(direction, desired_speed)
	desired_speed = TRAFFIC_SIGNAL_APPROACH.calculate_safe_speed(get_tree(), global_position, direction, desired_speed, current_speed, acceleration_rate)
	current_speed = move_toward(current_speed, desired_speed, acceleration_rate * delta)

	var movement := minf(current_speed * delta, distance)
	if movement > 0.0:
		global_position += direction * movement
	var desired_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, desired_yaw, clampf(4.0 * delta, 0.0, 1.0))


func _calculate_turn_speed(direction: Vector3) -> float:
	var next_index := route_index + (1 if moving_forward else -1)
	if next_index < 0 or next_index >= route_points.size():
		return travel_speed

	var next_direction := route_points[next_index] - route_points[route_index]
	next_direction.y = 0.0
	if next_direction.length_squared() < 0.01:
		return travel_speed

	next_direction = next_direction.normalized()
	var alignment := clampf(direction.dot(next_direction), -1.0, 1.0)
	# Reduce speed for sharper upcoming turns; this is visual guidance, not
	# a substitute for lane geometry or a real vehicle steering model.
	var turn_factor := lerpf(0.55, 1.0, clampf((alignment + 1.0) * 0.5, 0.0, 1.0))
	return travel_speed * turn_factor


func _apply_vehicle_spacing(direction: Vector3, desired_speed: float) -> float:
	var safe_gap := 4.0
	var detection_distance := 16.0
	var speed_limit := desired_speed

	for other in active_vehicles:
		if not is_instance_valid(other) or other == self:
			continue

		var offset: Vector3 = other.global_position - global_position
		offset.y = 0.0
		var ahead_distance := offset.dot(direction)
		if ahead_distance <= 0.0 or ahead_distance >= detection_distance:
			continue

		var lateral_offset := offset - direction * ahead_distance
		if lateral_offset.length() > 3.5:
			continue

		# Only react to a vehicle travelling in broadly the same direction.
		var other_forward: Vector3 = -other.global_transform.basis.z
		other_forward.y = 0.0
		if other_forward.length_squared() > 0.01 and direction.dot(other_forward.normalized()) < 0.55:
			continue

		var gap_factor := clampf((ahead_distance - safe_gap) / (detection_distance - safe_gap), 0.0, 1.0)
		speed_limit = minf(speed_limit, travel_speed * gap_factor)

	return speed_limit


func _apply_pedestrian_safety(direction: Vector3, desired_speed: float) -> float:
	# Pedestrians are treated as vulnerable road users. This is a simple
	# visual-prototype slowdown, not a full collision or traffic-law system.
	var safe_speed := desired_speed
	var detection_distance := 9.0
	var stopping_distance := 1.8

	for pedestrian in get_tree().get_nodes_in_group("pedestrians"):
		if not is_instance_valid(pedestrian) or not pedestrian is Node3D:
			continue

		var offset: Vector3 = pedestrian.global_position - global_position
		offset.y = 0.0
		var ahead_distance := offset.dot(direction)
		if ahead_distance <= 0.0 or ahead_distance >= detection_distance:
			continue

		var lateral_offset := offset - direction * ahead_distance
		if lateral_offset.length() > 2.2:
			continue

		var clearance := clampf(
			(ahead_distance - stopping_distance) / (detection_distance - stopping_distance),
			0.0,
			1.0
		)
		safe_speed = minf(safe_speed, travel_speed * clearance)

	return safe_speed


func _advance_waypoint() -> void:
	if moving_forward:
		if route_index >= route_points.size() - 1:
			moving_forward = false
			route_index -= 1
		else:
			route_index += 1
	else:
		if route_index <= 0:
			moving_forward = true
			route_index += 1
		else:
			route_index -= 1


func _build_vehicle() -> void:
	var body := MeshInstance3D.new()
	body.name = "Vehicle_Body"
	var body_shape := BoxMesh.new()
	body_shape.size = Vector3(1.9, 1.0, 3.8)
	body.mesh = body_shape
	body.position.y = 0.65
	var paint := StandardMaterial3D.new()
	paint.albedo_color = vehicle_colour
	paint.roughness = 0.72
	body.material_override = paint
	add_child(body)

	var cabin := MeshInstance3D.new()
	cabin.name = "Vehicle_Cabin"
	var cabin_shape := BoxMesh.new()
	cabin_shape.size = Vector3(1.55, 0.72, 1.9)
	cabin.mesh = cabin_shape
	cabin.position = Vector3(0, 1.42, -0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.16, 0.23, 0.28)
	cabin.material_override = glass
	add_child(cabin)

	var tyre_material := StandardMaterial3D.new()
	tyre_material.albedo_color = Color(0.07, 0.07, 0.075)
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.32
			wheel_mesh.bottom_radius = 0.32
			wheel_mesh.height = 0.18
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side * 0.98, 0.34, axle * 1.25)
			wheel.rotation_degrees.z = 90
			wheel.material_override = tyre_material
			add_child(wheel)
