class_name StaticSceneryMerger
extends RefCounted

## Combines still scenery into a few larger meshes, so the renderer draws
## hundreds of objects instead of thousands. Looks and collision are unchanged:
## only MeshInstance3D nodes are merged, and StaticBody3D nodes stay in place.
## Anything that moves, animates or changes material must not be merged.

const CELL_SIZE := 90.0
const LARGE_MESH := 150.0


static func merge(root: Node3D, moving: Array = []) -> void:
	var groups := {}
	_collect(root, root, Transform3D.IDENTITY, moving, groups)
	for key: Array in groups:
		var items: Array = groups[key]
		if items.size() < 2:
			continue
		var merged := MeshInstance3D.new()
		merged.name = "MergedScenery"
		merged.mesh = _combine(items)
		merged.material_override = _shared_material(items[0][2])
		merged.cast_shadow = key[1]
		root.add_child(merged)
		for item: Array in items:
			(item[0] as MeshInstance3D).free()


static func _collect(root: Node3D, node: Node, parent_transform: Transform3D, moving: Array, groups: Dictionary) -> void:
	for child in node.get_children():
		# Scripted nodes (people, vehicles) look after themselves.
		if not child is Node3D or child.get_script() != null or child is CollisionObject3D or child in moving:
			continue
		var local: Transform3D = parent_transform * (child as Node3D).transform
		_collect(root, child, local, moving, groups)
		var item := child as MeshInstance3D
		if item == null or not item.visible or item.get_child_count() > 0 or item.mesh == null or item.mesh.get_surface_count() != 1:
			continue
		var material := item.get_active_material(0)
		var bounds := local * item.mesh.get_aabb()
		if material is ShaderMaterial or bounds.get_longest_axis_size() > LARGE_MESH:
			continue
		_simplify(item.mesh)
		var centre := bounds.get_center()
		var cell := Vector2i(floori(centre.x / CELL_SIZE), floori(centre.z / CELL_SIZE))
		var key := [_look(material), item.cast_shadow, cell]
		if not groups.has(key):
			groups[key] = []
		groups[key].append([item, local, material])


static func _simplify(mesh: Mesh) -> void:
	# Default round shapes use 64 sides, far more than small props need.
	if mesh is CylinderMesh:
		var cylinder := mesh as CylinderMesh
		var radius := maxf(cylinder.top_radius, cylinder.bottom_radius)
		cylinder.radial_segments = mini(cylinder.radial_segments, 8 if radius < 0.3 else 16 if radius < 2.0 else 40)
		cylinder.rings = mini(cylinder.rings, 1)
	elif mesh is SphereMesh:
		var sphere := mesh as SphereMesh
		sphere.radial_segments = mini(sphere.radial_segments, 12 if sphere.radius < 3.0 else 32)
		sphere.rings = mini(sphere.rings, 6 if sphere.radius < 3.0 else 16)


## Everything about a material except its colour. Colours move into the mesh.
static func _look(material: Material) -> Array:
	var m := material as StandardMaterial3D
	if m == null:
		return [material]
	if m.emission_enabled or m.vertex_color_use_as_albedo:
		return [m]
	return [m.albedo_texture, m.normal_texture, m.roughness_texture, m.uv1_scale, snappedf(m.roughness, 0.1), snappedf(m.metallic, 0.1), m.transparency, m.cull_mode, m.shading_mode]


static func _shared_material(material: Material) -> Material:
	if _look(material).size() == 1:
		return material
	var shared := material.duplicate() as StandardMaterial3D
	shared.albedo_color = Color.WHITE
	shared.vertex_color_use_as_albedo = true
	shared.vertex_color_is_srgb = true
	return shared


static func _combine(items: Array) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colours := PackedColorArray()
	var indices := PackedInt32Array()
	for item: Array in items:
		var arrays: Array = (item[0] as MeshInstance3D).mesh.surface_get_arrays(0)
		var place: Transform3D = item[1]
		var start := vertices.size()
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		vertices.append_array(place * points)
		normals.append_array(Transform3D(place.basis.inverse().transposed(), Vector3.ZERO) * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		if arrays[Mesh.ARRAY_TEX_UV] != null:
			uvs.append_array(arrays[Mesh.ARRAY_TEX_UV])
		uvs.resize(vertices.size())
		var tint := PackedColorArray()
		tint.resize(points.size())
		var standard := item[2] as StandardMaterial3D
		tint.fill(standard.albedo_color if standard != null else Color.WHITE)
		colours.append_array(tint)
		var source: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
		var mirrored := place.basis.determinant() < 0.0
		for i in range(0, source.size(), 3):
			indices.append(start + source[i])
			indices.append(start + source[i + (2 if mirrored else 1)])
			indices.append(start + source[i + (1 if mirrored else 2)])
	for i in range(normals.size()):
		normals[i] = normals[i].normalized()
	var result: Array = []
	result.resize(Mesh.ARRAY_MAX)
	result[Mesh.ARRAY_VERTEX] = vertices
	result[Mesh.ARRAY_NORMAL] = normals
	result[Mesh.ARRAY_TEX_UV] = uvs
	result[Mesh.ARRAY_COLOR] = colours
	result[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, result)
	return mesh
