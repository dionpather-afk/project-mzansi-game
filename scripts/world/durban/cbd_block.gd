extends Node3D

## Original low-poly CBD-inspired block. Dimensions and placements are placeholders
## until the municipal road geometry and scale are validated.

const ROAD_DARK := Color(0.105, 0.12, 0.14)
const PAVEMENT := Color(0.48, 0.49, 0.46)
const CONCRETE := Color(0.62, 0.62, 0.58)
const WINDOW := Color(0.18, 0.34, 0.42)
const BUILDING_COLOURS := [
	Color(0.72, 0.66, 0.55),
	Color(0.58, 0.62, 0.64),
	Color(0.70, 0.72, 0.67),
	Color(0.63, 0.57, 0.50)
]


func _ready() -> void:
	_build_roads()
	_build_pedestrian_crossings()
	_build_buildings()
	_build_street_furniture()


func _build_roads() -> void:
	_box(self, "MainStreet", Vector3(14.0, 0.12, 130.0), Vector3(0, 0.02, 0), ROAD_DARK, true)
	_box(self, "CrossStreet", Vector3(110.0, 0.12, 14.0), Vector3(0, 0.025, 0), ROAD_DARK, true)

	# Raised pavements on both sides of the north-south street.
	for side in [-1.0, 1.0]:
		_box(self, "Pavement_Main_%s" % side, Vector3(5.0, 0.3, 130.0), Vector3(side * 9.5, 0.15, 0), PAVEMENT, true)
		_box(self, "Pavement_Cross_%s" % side, Vector3(110.0, 0.3, 5.0), Vector3(0, 0.15, side * 9.5), PAVEMENT, true)

	# Painted centre dashes, deliberately simple and readable.
	for dash_index in range(18):
		var dash_z := -60.0 + float(dash_index) * 7.0
		_box(self, "RoadDash_%02d" % dash_index, Vector3(0.18, 0.025, 3.2), Vector3(0, 0.095, dash_z), CONCRETE, false)



func _build_pedestrian_crossings() -> void:
	# Four zebra crossings make the first block readable to pedestrians.
	# These are generic prototype markings, not a claim about a surveyed junction.
	var stripe_colour := Color(0.88, 0.89, 0.85)
	var stripe_count := 9
	var stripe_spacing := 1.35
	for side in [-1.0, 1.0]:
		var crossing_z := side * 10.5
		for index in range(stripe_count):
			var stripe_x := (float(index) - float(stripe_count - 1) * 0.5) * stripe_spacing
			_box(
				self,
				"Zebra_Main_%s_%02d" % [side, index],
				Vector3(0.82, 0.025, 1.05),
				Vector3(stripe_x, 0.105, crossing_z),
				stripe_colour,
				false
			)

		var crossing_x := side * 10.5
		for index in range(stripe_count):
			var stripe_z := (float(index) - float(stripe_count - 1) * 0.5) * stripe_spacing
			_box(
				self,
				"Zebra_Cross_%s_%02d" % [side, index],
				Vector3(1.05, 0.025, 0.82),
				Vector3(crossing_x, 0.11, stripe_z),
				stripe_colour,
				false
			)

	# Stop lines sit just before each crossing, facing approaching traffic.
	for side in [-1.0, 1.0]:
		_box(
			self,
			"StopLine_Main_%s" % side,
			Vector3(12.0, 0.025, 0.22),
			Vector3(0, 0.105, side * 8.7),
			stripe_colour,
			false
		)
		_box(
			self,
			"StopLine_Cross_%s" % side,
			Vector3(0.22, 0.025, 12.0),
			Vector3(side * 8.7, 0.11, 0),
			stripe_colour,
			false
		)


func _build_buildings() -> void:
	var placements := [
		[Vector3(-20, 0, -42), Vector3(14, 15, 22), 0],
		[Vector3(20, 0, -42), Vector3(14, 19, 22), 1],
		[Vector3(-20, 0, -12), Vector3(14, 12, 18), 2],
		[Vector3(20, 0, -12), Vector3(14, 16, 18), 3],
		[Vector3(-20, 0, 25), Vector3(14, 18, 24), 1],
		[Vector3(20, 0, 25), Vector3(14, 13, 24), 0],
		[Vector3(-20, 0, 55), Vector3(14, 21, 20), 3],
		[Vector3(20, 0, 55), Vector3(14, 17, 20), 2]
	]

	for index in range(placements.size()):
		var item: Array = placements[index]
		var centre: Vector3 = item[0]
		var dimensions: Vector3 = item[1]
		var colour_index: int = item[2]
		_box(self, "Building_%02d" % index, dimensions, centre + Vector3(0, dimensions.y * 0.5, 0), BUILDING_COLOURS[colour_index], true)
		_add_front_windows(index, centre, dimensions)


func _add_front_windows(building_index: int, centre: Vector3, dimensions: Vector3) -> void:
	var floors := maxi(2, int(dimensions.y / 3.2))
	for floor_index in range(floors):
		var y := 2.0 + float(floor_index) * 3.0
		if y > dimensions.y - 1.0:
			continue
		for window_index in range(3):
			var z := centre.z - dimensions.z * 0.5 + 3.5 + float(window_index) * 4.0
			_box(self, "Window_%02d_%02d_%02d" % [building_index, floor_index, window_index], Vector3(0.08, 1.25, 1.8), Vector3(centre.x + sign(centre.x) * (dimensions.x * 0.5 + 0.045), y, z), WINDOW, false)


func _build_street_furniture() -> void:
	for side in [-1.0, 1.0]:
		for lamp_index in range(5):
			var z := -48.0 + float(lamp_index) * 24.0
			var x := side * 11.5
			_box(self, "LampPost_%s_%02d" % [side, lamp_index], Vector3(0.18, 5.0, 0.18), Vector3(x, 2.5, z), Color(0.16, 0.17, 0.18), false)
			_box(self, "LampHead_%s_%02d" % [side, lamp_index], Vector3(0.8, 0.18, 0.35), Vector3(x, 4.95, z), Color(0.86, 0.78, 0.54), false)


func _box(parent: Node3D, node_name: String, dimensions: Vector3, centre: Vector3, colour: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.92
	mesh_instance.material_override = material

	if solid:
		var body := StaticBody3D.new()
		body.name = node_name + "_Body"
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.position = centre
		body.add_child(collision)
		parent.add_child(body)
		mesh_instance.position = centre
	else:
		mesh_instance.position = centre
	parent.add_child(mesh_instance)
