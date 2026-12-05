extends Node3D
class_name AmbientTrafficVehicle

## Lightweight ambient vehicle that follows a supplied road-graph route.
## This is a visual prototype: it has no rigid-body physics or collision avoidance.

var route_points := PackedVector3Array()
var route_index := 0
var travel_speed := 7.0
var moving_forward := true
var vehicle_colour := Color(0.55, 0.58, 0.62)
var vehicle_label := "Traffic_Car"
var body_mesh: MeshInstance3D


func configure(route: PackedVector3Array, speed: float, colour: Color, display_name: String, start_index: int) -> void:
	route_points = route
	travel_speed = maxf(1.0, speed)
	vehicle_colour = colour
	vehicle_label = display_name
	route_index = clampi(start_index, 0, maxi(0, route_points.size() - 1))
	if not route_points.is_empty():
		position = route_points[route_index]


func _ready() -> void:
	name = vehicle_label
	_build_vehicle()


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
	global_position += direction * minf(travel_speed * delta, distance)
	var desired_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, desired_yaw, clampf(4.0 * delta, 0.0, 1.0))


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
