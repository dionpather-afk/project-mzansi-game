extends Node3D

## Builds two low-poly wedge approaches that meet a configured bridge deck.
## Local bridge axis is +X and bridge deck top is at +deck_thickness_m / 2.
## Road elevations are explicit offsets relative to this node's origin.
## This component is not attached to the live world.

@export var build_on_ready: bool = false
@export var deck_length_m: float = 0.0
@export var deck_width_m: float = 0.0
@export var deck_thickness_m: float = 0.0
@export var approach_length_m: float = 0.0
@export var approach_road_width_m: float = 0.0
@export var left_road_surface_y_m: float = 0.0
@export var right_road_surface_y_m: float = 0.0
@export_range(0.01, 1.0, 0.01) var maximum_grade_ratio: float = 0.18
@export var create_collision: bool = true
@export var approach_colour := Color(0.34, 0.36, 0.38)

var _material: StandardMaterial3D


func _ready() -> void:
	if build_on_ready:
		build_approaches()


func build_approaches() -> bool:
	if not _inputs_are_valid():
		push_warning("Bridge approaches skipped: explicit positive dimensions and valid elevations are required.")
		return false

	var deck_top := deck_thickness_m * 0.5
	var left_grade := absf(deck_top - left_road_surface_y_m) / approach_length_m
	var right_grade := absf(deck_top - right_road_surface_y_m) / approach_length_m
	if left_grade > maximum_grade_ratio or right_grade > maximum_grade_ratio:
		push_warning("Bridge approach grade exceeds configured blockout limit. Review elevations or approach lengths.")
		return false

	_clear_generated_parts()
	_material = StandardMaterial3D.new()
	_material.albedo_color = approach_colour
	_material.roughness = 0.92

	_build_one_approach(
		"LeftRoadApproach",
		-deck_length_m * 0.5,
		-deck_length_m * 0.5 - approach_length_m,
		deck_top,
		left_road_surface_y_m
	)
	_build_one_approach(
		"RightRoadApproach",
		deck_length_m * 0.5,
		deck_length_m * 0.5 + approach_length_m,
		deck_top,
		right_road_surface_y_m
	)
	return true


func _inputs_are_valid() -> bool:
	return (
		is_finite(deck_length_m) and deck_length_m > 0.0
		and is_finite(deck_width_m) and deck_width_m > 0.0
		and is_finite(deck_thickness_m) and deck_thickness_m > 0.0
		and is_finite(approach_length_m) and approach_length_m > 0.0
		and is_finite(approach_road_width_m) and approach_road_width_m > 0.0
		and is_finite(left_road_surface_y_m)
		and is_finite(right_road_surface_y_m)
		and is_finite(maximum_grade_ratio) and maximum_grade_ratio > 0.0
	)


func _build_one_approach(
	part_name: String,
	inner_x: float,
	outer_x: float,
	inner_y: float,
	outer_y: float
) -> void:
	var mesh := _make_wedge_mesh(inner_x, outer_x, inner_y, outer_y)
	if mesh == null:
		return
	var visual := MeshInstance3D.new()
	visual.name = part_name
	visual.mesh = mesh
	visual.material_override = _material
	add_child(visual)

	if create_collision:
		var body := StaticBody3D.new()
		body.name = part_name + "Collision"
		var collision := CollisionShape3D.new()
		collision.shape = mesh.create_trimesh_shape()
		body.add_child(collision)
		add_child(body)


func _make_wedge_mesh(inner_x: float, outer_x: float, inner_y: float, outer_y: float) -> ArrayMesh:
	var half_width := approach_road_width_m * 0.5
	var inner_left := Vector3(inner_x, inner_y, -half_width)
	var inner_right := Vector3(inner_x, inner_y, half_width)
	var outer_left := Vector3(outer_x, outer_y, -half_width)
	var outer_right := Vector3(outer_x, outer_y, half_width)
	var bottom_inner_left := Vector3(inner_x, inner_y - 0.25, -half_width)
	var bottom_inner_right := Vector3(inner_x, inner_y - 0.25, half_width)
	var bottom_outer_left := Vector3(outer_x, outer_y - 0.25, -half_width)
	var bottom_outer_right := Vector3(outer_x, outer_y - 0.25, half_width)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_quad(surface, inner_left, outer_left, outer_right, inner_right)
	_add_quad(surface, bottom_inner_right, bottom_outer_right, bottom_outer_left, bottom_inner_left)
	_add_quad(surface, inner_left, inner_right, bottom_inner_right, bottom_inner_left)
	_add_quad(surface, outer_right, outer_left, bottom_outer_left, bottom_outer_right)
	_add_quad(surface, outer_left, inner_left, bottom_inner_left, bottom_outer_left)
	_add_quad(surface, inner_right, outer_right, bottom_outer_right, bottom_inner_right)
	surface.generate_normals()
	return surface.commit()


func _add_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)
	surface.add_vertex(a)
	surface.add_vertex(c)
	surface.add_vertex(d)


func _clear_generated_parts() -> void:
	for child in get_children():
		if child.name.begins_with("LeftRoadApproach") or child.name.begins_with("RightRoadApproach"):
			remove_child(child)
			child.queue_free()
