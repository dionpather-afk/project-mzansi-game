extends Node3D

## Reusable low-poly straight bridge blockout.
## This component is intentionally NOT attached to the live world.
## Set every dimension from a reviewed bridge record before calling build_bridge().
## Local bridge direction is +X; rotate the parent to match a validated road bearing.

@export var build_on_ready: bool = false
@export var deck_length_m: float = 0.0
@export var deck_width_m: float = 0.0
@export var deck_thickness_m: float = 0.0
@export var support_depth_m: float = 0.0
@export_range(2, 12, 1) var support_count: int = 2
@export var railing_height_m: float = 0.0
@export var railing_thickness_m: float = 0.0
@export var create_collision: bool = true

@export var deck_colour := Color(0.38, 0.40, 0.42)
@export var support_colour := Color(0.48, 0.47, 0.43)
@export var railing_colour := Color(0.24, 0.27, 0.29)

var _generated_body: StaticBody3D
var _materials: Dictionary = {}


func _ready() -> void:
	if build_on_ready:
		build_bridge()


func build_bridge() -> bool:
	if not _dimensions_are_valid():
		push_warning("Bridge blockout skipped: provide positive reviewed dimensions first.")
		return false

	_clear_generated_parts()
	_create_materials()

	_generated_body = StaticBody3D.new()
	_generated_body.name = "GeneratedBridgeCollision"
	add_child(_generated_body)

	var deck_bottom := -deck_thickness_m * 0.5
	_add_box_part(
		"BridgeDeck",
		Vector3(deck_length_m, deck_thickness_m, deck_width_m),
		Vector3(0.0, 0.0, 0.0),
		_materials["deck"]
	)

	# Supports are evenly spaced under the deck. Their depth is an explicit
	# blockout input, not an inferred river depth or engineering foundation.
	for index in range(support_count):
		var fraction := 0.0 if support_count == 1 else float(index) / float(support_count - 1)
		var x_position: float = lerpf(-deck_length_m * 0.5, deck_length_m * 0.5, fraction)
		_add_box_part(
			"BridgeSupport_%02d" % index,
			Vector3(maxf(0.35, deck_length_m * 0.025), support_depth_m, maxf(0.35, deck_width_m * 0.12)),
			Vector3(x_position, deck_bottom - support_depth_m * 0.5, 0.0),
			_materials["support"]
		)

	if railing_height_m > 0.0 and railing_thickness_m > 0.0:
		var rail_y := deck_thickness_m * 0.5 + railing_height_m * 0.5
		for side in [-1.0, 1.0]:
			_add_box_part(
				"BridgeRailing_%s" % ("Left" if side < 0.0 else "Right"),
				Vector3(deck_length_m, railing_height_m, railing_thickness_m),
				Vector3(0.0, rail_y, side * (deck_width_m * 0.5 - railing_thickness_m * 0.5)),
				_materials["railing"]
			)

	print("Bridge blockout generated. Dimensions are supplied placeholders until verified.")
	return true


func _dimensions_are_valid() -> bool:
	return (
		is_finite(deck_length_m) and deck_length_m > 0.0
		and is_finite(deck_width_m) and deck_width_m > 0.0
		and is_finite(deck_thickness_m) and deck_thickness_m > 0.0
		and is_finite(support_depth_m) and support_depth_m > 0.0
		and support_count >= 2
		and is_finite(railing_height_m) and railing_height_m >= 0.0
		and is_finite(railing_thickness_m) and railing_thickness_m >= 0.0
		and ((railing_height_m == 0.0 and railing_thickness_m == 0.0)
			or (railing_height_m > 0.0 and railing_thickness_m > 0.0))
	)


func _create_materials() -> void:
	_materials.clear()
	for entry in [
		{"key": "deck", "colour": deck_colour},
		{"key": "support", "colour": support_colour},
		{"key": "railing", "colour": railing_colour}
	]:
		var material := StandardMaterial3D.new()
		material.albedo_color = entry["colour"]
		material.roughness = 0.92
		_materials[entry["key"]] = material


func _add_box_part(part_name: String, dimensions: Vector3, local_position: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var visual := MeshInstance3D.new()
	visual.name = part_name
	visual.mesh = mesh
	visual.material_override = material
	visual.position = local_position
	add_child(visual)

	if create_collision and _generated_body != null:
		var shape := BoxShape3D.new()
		shape.size = dimensions
		var collision := CollisionShape3D.new()
		collision.name = part_name + "_Collision"
		collision.shape = shape
		collision.position = local_position
		_generated_body.add_child(collision)


func _clear_generated_parts() -> void:
	for child in get_children():
		if child.name.begins_with("GeneratedBridge") or child.name.begins_with("Bridge"):
			remove_child(child)
			child.queue_free()
	_generated_body = null
