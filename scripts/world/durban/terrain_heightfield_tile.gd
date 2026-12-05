extends Node3D

## Loads one generated Project Mzansi heightfield tile as a low-poly terrain mesh.
## Attach to a test Node3D and assign a generated tile JSON file.
## This script is not automatically attached to the live world in Sprint 29.

@export_file("*.json") var height_data_path: String = ""
@export var create_collision: bool = true
@export var terrain_colour := Color(0.36, 0.43, 0.31)

var terrain_mesh: ArrayMesh


func _ready() -> void:
	if height_data_path.is_empty():
		push_warning("Terrain tile path is empty; no terrain generated.")
		return
	_load_heightfield_tile()


func _load_heightfield_tile() -> void:
	if not FileAccess.file_exists(height_data_path):
		push_warning("Terrain tile file not found: " + height_data_path)
		return
	var file := FileAccess.open(height_data_path, FileAccess.READ)
	if file == null:
		push_warning("Could not open terrain tile: " + height_data_path)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_warning("Terrain tile JSON is invalid.")
		return
	var data: Dictionary = parsed
	if str(data.get("format", "")) != "project-mzansi-heightfield-tile-v1":
		push_warning("Unsupported terrain tile format.")
		return

	var width := int(data.get("width", 0))
	var height := int(data.get("height", 0))
	var cell_size := float(data.get("horizontal_cell_size_metres", 0.0))
	var vertical_scale := float(data.get("vertical_scale", 1.0))
	var samples: Variant = data.get("samples_metres_north_to_south", [])
	if width < 2 or height < 2 or cell_size <= 0.0 or not samples is Array or samples.size() != height:
		push_warning("Terrain tile dimensions or sample rows are invalid.")
		return
	for row in samples:
		if not row is Array or row.size() != width:
			push_warning("Terrain tile contains a malformed sample row.")
			return

	position = Vector3(float(data.get("tile_origin_game_x", 0.0)), 0.0, float(data.get("tile_origin_game_z", 0.0)))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row_index in range(height - 1):
		for col_index in range(width - 1):
			var a := _vertex(samples, row_index, col_index, cell_size, vertical_scale)
			var b := _vertex(samples, row_index, col_index + 1, cell_size, vertical_scale)
			var c := _vertex(samples, row_index + 1, col_index, cell_size, vertical_scale)
			var d := _vertex(samples, row_index + 1, col_index + 1, cell_size, vertical_scale)
			_add_surface_vertex(surface, a, Vector2(float(col_index) / float(width - 1), float(row_index) / float(height - 1)))
			_add_surface_vertex(surface, c, Vector2(float(col_index) / float(width - 1), float(row_index + 1) / float(height - 1)))
			_add_surface_vertex(surface, b, Vector2(float(col_index + 1) / float(width - 1), float(row_index) / float(height - 1)))
			_add_surface_vertex(surface, b, Vector2(float(col_index + 1) / float(width - 1), float(row_index) / float(height - 1)))
			_add_surface_vertex(surface, c, Vector2(float(col_index) / float(width - 1), float(row_index + 1) / float(height - 1)))
			_add_surface_vertex(surface, d, Vector2(float(col_index + 1) / float(width - 1), float(row_index + 1) / float(height - 1)))

	surface.generate_normals()
	terrain_mesh = surface.commit()
	if terrain_mesh == null:
		push_warning("Terrain mesh generation failed.")
		return

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "GeneratedTerrainMesh"
	mesh_instance.mesh = terrain_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = terrain_colour
	material.roughness = 1.0
	mesh_instance.material_override = material
	add_child(mesh_instance)

	if create_collision:
		var shape := terrain_mesh.create_trimesh_shape()
		if shape != null:
			var body := StaticBody3D.new()
			body.name = "GeneratedTerrainCollision"
			var collision := CollisionShape3D.new()
			collision.shape = shape
			body.add_child(collision)
			add_child(body)


func _vertex(samples: Array, row: int, column: int, cell_size: float, vertical_scale: float) -> Vector3:
	return Vector3(float(column) * cell_size, float(samples[row][column]) * vertical_scale, float(row) * cell_size)


func _add_surface_vertex(surface: SurfaceTool, vertex: Vector3, uv: Vector2) -> void:
	surface.set_uv(uv)
	surface.add_vertex(vertex)
