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
	_add_box("District_Main_Road", Vector3(10, 0.12, 150), Vector3.ZERO, ASPHALT, false, parent)
	_add_box("District_Cross_Road", Vector3(150, 0.12, 10), Vector3(0, 0.02, 0), ASPHALT, false, parent)
	for side in [-1.0, 1.0]:
		_add_box("District_Pavement_%s" % side, Vector3(3, 0.22, 150), Vector3(side * 6.5, 0.11, 0), PAVEMENT, false, parent)
		_add_box("District_Cross_Pavement_%s" % side, Vector3(150, 0.22, 3), Vector3(0, 0.11, side * 6.5), PAVEMENT, false, parent)
	for offset in [-52.0, 52.0]:
		_add_box("Local_Street_%s" % offset, Vector3(110, 0.12, 7), Vector3(offset, 0.02, 0), ASPHALT, false, parent)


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
