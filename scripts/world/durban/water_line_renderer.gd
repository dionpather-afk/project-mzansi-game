extends Node3D

## Renders imported river centre-lines as lightweight low-poly water ribbons.
## The line width is a visual placeholder, not a surveyed river-bank width.
## Assign a generated project-mzansi-water-lines-v1 JSON file in a test scene.

@export_file("*.json") var water_data_path: String = ""
@export var water_height: float = 0.08
@export var water_colour := Color(0.08, 0.36, 0.52, 0.88)
@export var create_collision: bool = false

var _material: StandardMaterial3D


func _ready() -> void:
	if water_data_path.is_empty():
		push_warning("Water line data path is empty; no water generated.")
		return
	_load_water_lines()


func _load_water_lines() -> void:
	if not FileAccess.file_exists(water_data_path):
		push_warning("Water line data file not found: " + water_data_path)
		return
	var file := FileAccess.open(water_data_path, FileAccess.READ)
	if file == null:
		push_warning("Could not open water line data.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Water line JSON is invalid.")
		return
	var data: Dictionary = parsed
	if str(data.get("format", "")) != "project-mzansi-water-lines-v1":
		push_warning("Unsupported water line format.")
		return
	var lines: Variant = data.get("lines", [])
	if not lines is Array:
		push_warning("Water line collection is invalid.")
		return

	_material = StandardMaterial3D.new()
	_material.albedo_color = water_colour
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_material.roughness = 0.24
	for line_data in lines:
		if not line_data is Dictionary:
			continue
		var points: Variant = line_data.get("points_xz", [])
		var width := float(line_data.get("visual_width_game_units", 1.2))
		if not points is Array or points.size() < 2 or width <= 0.0:
			continue
		var mesh := _build_ribbon(points, width)
		if mesh == null:
			continue
		var instance := MeshInstance3D.new()
		instance.name = "River_" + str(line_data.get("name", "Unnamed")).validate_node_name()
		instance.mesh = mesh
		instance.material_override = _material
		add_child(instance)
		if create_collision:
			var body := StaticBody3D.new()
			var shape := mesh.create_trimesh_shape()
			if shape != null:
				var collision := CollisionShape3D.new()
				collision.shape = shape
				body.add_child(collision)
				add_child(body)


func _build_ribbon(points: Array, width: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_width := width * 0.5
	var valid_segments := 0
	for index in range(points.size() - 1):
		var a_data: Variant = points[index]
		var b_data: Variant = points[index + 1]
		if not a_data is Array or not b_data is Array or a_data.size() < 2 or b_data.size() < 2:
			continue
		var a := Vector3(float(a_data[0]), water_height, float(a_data[1]))
		var b := Vector3(float(b_data[0]), water_height, float(b_data[1]))
		var direction := Vector2(b.x - a.x, b.z - a.z)
		if direction.length_squared() < 0.0001:
			continue
		var perpendicular := Vector2(-direction.y, direction.x).normalized() * half_width
		var left_a := Vector3(a.x + perpendicular.x, water_height, a.z + perpendicular.y)
		var right_a := Vector3(a.x - perpendicular.x, water_height, a.z - perpendicular.y)
		var left_b := Vector3(b.x + perpendicular.x, water_height, b.z + perpendicular.y)
		var right_b := Vector3(b.x - perpendicular.x, water_height, b.z - perpendicular.y)
		surface.add_vertex(left_a)
		surface.add_vertex(right_a)
		surface.add_vertex(left_b)
		surface.add_vertex(right_a)
		surface.add_vertex(right_b)
		surface.add_vertex(left_b)
		valid_segments += 1
	if valid_segments == 0:
		return null
	surface.generate_normals()
	return surface.commit()
