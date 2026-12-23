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

const SIGNAL_RED := Color(0.95, 0.08, 0.05)
const SIGNAL_AMBER := Color(1.0, 0.52, 0.04)
const SIGNAL_GREEN := Color(0.08, 0.85, 0.18)
const SIGNAL_OFF := Color(0.12, 0.13, 0.13)

var _signal_timer := 0.0
var _signal_phase := 0
var _signal_heads: Array[Dictionary] = []


func _ready() -> void:
	add_to_group("traffic_signal_controllers")
	_build_roads()
	_build_pedestrian_crossings()
	_build_buildings()
	_build_street_furniture()
	_build_street_signs()
	_build_bus_stop()
	_build_public_realm_details()
	_build_street_activity()
	# Merge before the signals are added: their lamps change colour while playing.
	StaticSceneryMerger.merge(self)
	_build_traffic_signals()
	_update_traffic_signals()



func _process(delta: float) -> void:
	_signal_timer += delta
	var phase_duration := 10.0 if _signal_phase % 2 == 0 else 2.0
	if _signal_timer >= phase_duration:
		_signal_timer = 0.0
		_signal_phase = (_signal_phase + 1) % 4
		_update_traffic_signals()


func get_signal_state_for_direction(travel_direction: Vector3) -> String:
	var flat_direction := travel_direction
	flat_direction.y = 0.0
	if flat_direction.length_squared() < 0.001:
		return "red"

	if absf(flat_direction.z) >= absf(flat_direction.x):
		if _signal_phase == 0:
			return "green"
		if _signal_phase == 1:
			return "amber"
		return "red"

	if _signal_phase == 2:
		return "green"
	if _signal_phase == 3:
		return "amber"
	return "red"


func _build_traffic_signals() -> void:
	# Four lightweight signal heads at the prototype junction corners.
	# Signal timing is illustrative, not a real eThekwini traffic-control plan.
	for corner_x in [-1.0, 1.0]:
		for corner_z in [-1.0, 1.0]:
			var corner := Node3D.new()
			corner.name = "TrafficSignal_%s_%s" % [corner_x, corner_z]
			corner.position = Vector3(corner_x * 11.5, 0.0, corner_z * 11.5)
			add_child(corner)

			_box(corner, "SignalPole", Vector3(0.16, 4.1, 0.16), Vector3(0, 2.05, 0), Color(0.16, 0.17, 0.18), false)
			_box(corner, "SignalHousing", Vector3(0.62, 1.55, 0.42), Vector3(0, 4.15, 0), Color(0.055, 0.06, 0.065), false)

			var bulbs: Array[MeshInstance3D] = []
			var bulb_colours := [SIGNAL_RED, SIGNAL_AMBER, SIGNAL_GREEN]
			for bulb_index in range(3):
				var bulb := MeshInstance3D.new()
				bulb.name = ["Red", "Amber", "Green"][bulb_index] + "Lamp"
				var sphere := SphereMesh.new()
				sphere.radius = 0.19
				sphere.height = 0.38
				bulb.mesh = sphere
				bulb.position = Vector3(0, 4.62 - float(bulb_index) * 0.47, -0.225)
				var material := StandardMaterial3D.new()
				material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				material.albedo_color = SIGNAL_OFF
				material.emission_enabled = true
				material.emission = bulb_colours[bulb_index]
				material.emission_energy_multiplier = 0.0
				bulb.material_override = material
				corner.add_child(bulb)
				bulbs.append(bulb)

			_signal_heads.append({
				"bulbs": bulbs,
				"axis": "north_south" if corner_x == corner_z else "east_west"
			})


func _update_traffic_signals() -> void:
	for head: Dictionary in _signal_heads:
		var bulbs: Array = head["bulbs"]
		var is_green_axis: bool = (_signal_phase == 0 or _signal_phase == 1) == (head["axis"] == "north_south")
		var active_index := 2 if is_green_axis and _signal_phase % 2 == 0 else 1 if is_green_axis else 0
		if _signal_phase % 2 == 1 and is_green_axis:
			active_index = 1
		for bulb_index in range(bulbs.size()):
			var bulb: MeshInstance3D = bulbs[bulb_index]
			var material: StandardMaterial3D = bulb.material_override
			material.emission_energy_multiplier = 1.5 if bulb_index == active_index else 0.0
			material.albedo_color = [SIGNAL_RED, SIGNAL_AMBER, SIGNAL_GREEN][bulb_index] if bulb_index == active_index else SIGNAL_OFF


func _build_roads() -> void:
	_box(self, "MainStreet", Vector3(14.0, 0.12, 130.0), Vector3(0, 0.02, 0), ROAD_DARK, true)
	_box(self, "CrossStreet", Vector3(110.0, 0.12, 14.0), Vector3(0, 0.025, 0), ROAD_DARK, true)

	# Raised pavements beside both streets, left open where the roads cross.
	for side in [-1.0, 1.0]:
		for end in [-1.0, 1.0]:
			_box(self, "Pavement_Main_%s_%s" % [side, end], Vector3(5.0, 0.3, 58.0), Vector3(side * 9.5, 0.15, end * 36.0), PAVEMENT, true)
			_box(self, "Pavement_Cross_%s_%s" % [side, end], Vector3(43.0, 0.3, 5.0), Vector3(end * 33.5, 0.15, side * 9.5), PAVEMENT, true)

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
		var crossing_z: float = side * 10.5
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

		var crossing_x: float = side * 10.5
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
		# Sprint 46: window grids now come from the facade material on every side,
		# replacing the three floating front windows per floor.
		var building_mesh := get_node("Building_%02d" % index) as MeshInstance3D
		building_mesh.material_override = DurbanMaterials.facade(BUILDING_COLOURS[colour_index], index % 3)
		_box(self, "RoofCap_%02d" % index, Vector3(dimensions.x + 0.3, 0.3, dimensions.z + 0.3), centre + Vector3(0, dimensions.y + 0.15, 0), CONCRETE, false)
		_add_shopfront(index, centre, dimensions)
		_add_upper_facade(index, centre, dimensions)


func _add_shopfront(building_index: int, centre: Vector3, dimensions: Vector3) -> void:
	# Original fictional retail frontage; no real company branding is used.
	var road_facing: float = -signf(centre.x)
	var face_x: float = centre.x + road_facing * (dimensions.x * 0.5 + 0.10)
	var glass_colour := Color(0.12, 0.27, 0.31, 0.88)
	var frame_colour := Color(0.12, 0.14, 0.15)
	var fascia_colour: Color = [Color(0.12, 0.25, 0.34), Color(0.36, 0.18, 0.12), Color(0.18, 0.30, 0.22), Color(0.32, 0.25, 0.13)][building_index % 4]

	# Two display windows and a central entrance on the road-facing facade.
	for bay_index in [0, 2]:
		var bay_z := centre.z + (float(bay_index) - 1.0) * dimensions.z * 0.27
		_box(self, "ShopfrontGlass_%02d_%02d" % [building_index, bay_index], Vector3(0.10, 2.15, dimensions.z * 0.23), Vector3(face_x, 1.45, bay_z), glass_colour, false)
		_box(self, "ShopfrontFrameTop_%02d_%02d" % [building_index, bay_index], Vector3(0.16, 0.12, dimensions.z * 0.24), Vector3(face_x, 2.58, bay_z), frame_colour, false)
		_box(self, "ShopfrontFrameBottom_%02d_%02d" % [building_index, bay_index], Vector3(0.16, 0.12, dimensions.z * 0.24), Vector3(face_x, 0.32, bay_z), frame_colour, false)

	var door_z := centre.z
	_box(self, "ShopEntranceDoor_%02d" % building_index, Vector3(0.12, 2.25, dimensions.z * 0.19), Vector3(face_x + road_facing * 0.025, 1.48, door_z), Color(0.08, 0.18, 0.22), false)
	_box(self, "ShopDoorHandle_%02d" % building_index, Vector3(0.06, 0.42, 0.06), Vector3(face_x + road_facing * 0.11, 1.45, door_z + dimensions.z * 0.07), Color(0.78, 0.72, 0.54), false)

	# Fascia and a shallow awning help distinguish each independent shop.
	_box(self, "ShopFascia_%02d" % building_index, Vector3(0.22, 0.72, dimensions.z * 0.82), Vector3(face_x + road_facing * 0.08, 3.12, centre.z), fascia_colour, false)
	_box(self, "ShopAwning_%02d" % building_index, Vector3(1.15, 0.14, dimensions.z * 0.86), Vector3(face_x + road_facing * 0.48, 2.72, centre.z), fascia_colour, false)

	var shop_names := ["CORNER MART", "CITY CAFE", "REPAIRS", "TAKEAWAY", "FASHION", "PHONE SHOP", "GROCER", "SERVICES"]
	_add_board_text(self, "ShopSign_%02d" % building_index, shop_names[building_index % shop_names.size()], Vector3(face_x + road_facing * 0.08, 3.12, centre.z), Vector3(road_facing, 0, 0), 0.125, 42, 0.01, 5)


func _add_front_windows(building_index: int, centre: Vector3, dimensions: Vector3) -> void:
	var floors := maxi(2, int(dimensions.y / 3.2))
	var road_facing: float = -signf(centre.x)
	var face_x: float = centre.x + road_facing * (dimensions.x * 0.5 + 0.045)
	for floor_index in range(floors):
		var y := 2.0 + float(floor_index) * 3.0
		if y > dimensions.y - 1.0:
			continue
		for window_index in range(3):
			var z := centre.z - dimensions.z * 0.5 + 3.5 + float(window_index) * 4.0
			_box(self, "Window_%02d_%02d_%02d" % [building_index, floor_index, window_index], Vector3(0.08, 1.25, 1.8), Vector3(face_x, y, z), WINDOW, false)


func _add_upper_facade(building_index: int, centre: Vector3, dimensions: Vector3) -> void:
	# Alternating facade treatments keep the skyline from looking like repeated boxes.
	var road_facing: float = -signf(centre.x)
	var face_x: float = centre.x + road_facing * (dimensions.x * 0.5 + 0.12)
	var trim_colour := Color(0.28, 0.30, 0.30) if building_index % 2 == 0 else Color(0.78, 0.72, 0.61)

	# Strong vertical facade edges and a roof parapet.
	for edge in [-1.0, 1.0]:
		_box(self, "FacadePier_%02d_%s" % [building_index, edge], Vector3(0.24, dimensions.y - 3.2, 0.28), Vector3(face_x, (dimensions.y - 3.2) * 0.5 + 2.0, centre.z + edge * (dimensions.z * 0.5 - 0.45)), trim_colour, false)
	_box(self, "RoofParapet_%02d" % building_index, Vector3(0.28, 0.85, dimensions.z + 0.5), Vector3(face_x, dimensions.y - 0.35, centre.z), trim_colour, false)

	# Half of the buildings receive simple projecting balconies; the others get
	# vertical sun-shading fins, a common practical facade treatment.
	if building_index % 2 == 0:
		var balcony_floors := maxi(1, int((dimensions.y - 3.5) / 5.0))
		for balcony_index in range(balcony_floors):
			var balcony_y := 4.0 + float(balcony_index) * 5.0
			if balcony_y + 1.0 >= dimensions.y:
				continue
			var balcony_x: float = face_x + road_facing * 0.72
			_box(self, "BalconySlab_%02d_%02d" % [building_index, balcony_index], Vector3(1.35, 0.16, dimensions.z * 0.72), Vector3(balcony_x, balcony_y, centre.z), Color(0.48, 0.48, 0.45), false)
			_box(self, "BalconyFrontRail_%02d_%02d" % [building_index, balcony_index], Vector3(0.10, 0.82, dimensions.z * 0.72), Vector3(balcony_x + road_facing * 0.65, balcony_y + 0.48, centre.z), Color(0.18, 0.20, 0.20), false)
			for rail_side in [-1.0, 1.0]:
				_box(self, "BalconySideRail_%02d_%02d_%s" % [building_index, balcony_index, rail_side], Vector3(1.25, 0.82, 0.10), Vector3(balcony_x, balcony_y + 0.48, centre.z + rail_side * dimensions.z * 0.36), Color(0.18, 0.20, 0.20), false)
	else:
		for fin_index in range(4):
			var fin_z := centre.z - dimensions.z * 0.38 + float(fin_index) * dimensions.z * 0.25
			_box(self, "SunShadeFin_%02d_%02d" % [building_index, fin_index], Vector3(0.42, dimensions.y - 3.5, 0.22), Vector3(face_x + road_facing * 0.2, (dimensions.y - 3.5) * 0.5 + 2.0, fin_z), trim_colour, false)

	# Small rooftop service units add a believable working-city silhouette.
	for unit_index in range(2):
		var unit_z := centre.z - 3.5 + float(unit_index) * 7.0
		_box(self, "RooftopServiceUnit_%02d_%02d" % [building_index, unit_index], Vector3(2.0, 1.1, 1.8), Vector3(centre.x, dimensions.y + 0.55, unit_z), Color(0.40, 0.43, 0.43), false)




func _build_street_furniture() -> void:
	for side in [-1.0, 1.0]:
		for lamp_index in range(5):
			var z := -48.0 + float(lamp_index) * 24.0
			var x: float = side * 11.5
			_box(self, "LampPost_%s_%02d" % [side, lamp_index], Vector3(0.18, 5.0, 0.18), Vector3(x, 2.5, z), Color(0.16, 0.17, 0.18), false)
			_box(self, "LampHead_%s_%02d" % [side, lamp_index], Vector3(0.8, 0.18, 0.35), Vector3(x, 4.95, z), Color(0.86, 0.78, 0.54), false)


func _build_street_signs() -> void:
	# Temporary generic street-name blades. Replace labels only after GIS naming
	# and exact junction placement have been checked.
	for side in [-1.0, 1.0]:
		var post := Node3D.new()
		post.name = "StreetNameSign_%s" % side
		post.position = Vector3(side * 12.2, 0.0, side * 14.0)
		post.rotation.y = PI if side > 0.0 else 0.0
		add_child(post)
		_box(post, "SignPost", Vector3(0.12, 3.6, 0.12), Vector3(0, 1.8, 0), Color(0.16, 0.17, 0.18), false)
		_add_street_name_blade(post, "CBD STREET", Vector3(0, 3.05, -0.09))
		_add_street_name_blade(post, "CROSS STREET", Vector3(0, 3.72, -0.09))


func _add_street_name_blade(parent: Node3D, wording: String, local_position: Vector3) -> void:
	_box(parent, "StreetNameBlade", Vector3(2.8, 0.48, 0.12), local_position, Color(0.035, 0.22, 0.34), false)
	_add_board_text(parent, "StreetNameText", wording, local_position, Vector3(0, 0, -1), 0.075, 48, 0.01, 5)


func _build_bus_stop() -> void:
	# One original, simplified roadside shelter to make the pavement feel lived-in.
	var shelter := Node3D.new()
	shelter.name = "PrototypeBusStop"
	shelter.position = Vector3(10.0, 0.0, 35.0)
	add_child(shelter)
	var frame_colour := Color(0.16, 0.19, 0.2)
	_box(shelter, "ShelterRoof", Vector3(3.8, 0.16, 1.8), Vector3(0, 2.65, 0), Color(0.22, 0.27, 0.29), false)
	_box(shelter, "ShelterBack", Vector3(3.8, 2.25, 0.1), Vector3(0, 1.48, 0.82), Color(0.48, 0.57, 0.58), false)
	_box(shelter, "ShelterSideLeft", Vector3(0.1, 2.25, 1.65), Vector3(-1.85, 1.48, 0), frame_colour, false)
	_box(shelter, "ShelterSideRight", Vector3(0.1, 2.25, 1.65), Vector3(1.85, 1.48, 0), frame_colour, false)
	_box(shelter, "BenchSeat", Vector3(2.7, 0.16, 0.48), Vector3(0, 0.62, 0.35), Color(0.32, 0.25, 0.18), false)
	_box(shelter, "BenchSupport", Vector3(2.45, 0.55, 0.12), Vector3(0, 0.32, 0.35), frame_colour, false)
	_box(shelter, "BusStopPost", Vector3(0.12, 2.8, 0.12), Vector3(2.25, 1.4, -0.7), frame_colour, false)
	_box(shelter, "BusStopPanel", Vector3(0.8, 0.75, 0.12), Vector3(2.25, 2.35, -0.7), Color(0.035, 0.22, 0.34), false)
	_add_board_text(shelter, "BusStopText", "BUS STOP", Vector3(2.25, 2.35, -0.7), Vector3(0, 0, -1), 0.075, 42, 0.01, 4)


func _build_public_realm_details() -> void:
	# Small original props add everyday street detail without heavy assets.
	var bin_colour := Color(0.12, 0.28, 0.22)
	for index in range(4):
		var bin := Node3D.new()
		bin.name = "PublicLitterBin_%02d" % index
		bin.position = [
			Vector3(-11.0, 0.0, -30.0),
			Vector3(11.0, 0.0, -5.0),
			Vector3(-11.0, 0.0, 25.0),
			Vector3(11.0, 0.0, 48.0)
		][index]
		add_child(bin)
		_box(bin, "BinBody", Vector3(0.62, 0.95, 0.62), Vector3(0, 0.48, 0), bin_colour, false)
		_box(bin, "BinLid", Vector3(0.7, 0.12, 0.7), Vector3(0, 1.0, 0), Color(0.08, 0.1, 0.09), false)
		_box(bin, "BinOpening", Vector3(0.34, 0.08, 0.025), Vector3(0, 0.78, -0.315), Color(0.025, 0.03, 0.025), false)

	# Short bollards protect selected pavement corners from vehicle encroachment.
	for side in [-1.0, 1.0]:
		for index in range(3):
			var bollard_z := -13.0 + float(index) * 3.0
			_cylinder(self, "PavementBollard_%s_%02d" % [side, index], 0.13, 0.9, Vector3(side * 12.0, 0.45, bollard_z), Color(0.24, 0.25, 0.24))

	# Planters bring greenery into the hard-surfaced block.
	for planter_index in range(2):
		var planter_x := -11.5 if planter_index == 0 else 11.5
		var planter_z := -42.0 if planter_index == 0 else 55.0
		var planter := Node3D.new()
		planter.name = "StreetPlanter_%02d" % planter_index
		planter.position = Vector3(planter_x, 0.0, planter_z)
		add_child(planter)
		_box(planter, "PlanterBox", Vector3(2.2, 0.55, 1.3), Vector3(0, 0.28, 0), Color(0.42, 0.38, 0.31), false)
		for shrub_index in range(5):
			var shrub_x := -0.75 + float(shrub_index) * 0.37
			_sphere(planter, "Shrub_%02d" % shrub_index, 0.32, Vector3(shrub_x, 0.78, 0), Color(0.16, 0.32, 0.18))

	# Utility cabinets are common pieces of street infrastructure.
	for cabinet_index in range(2):
		var cabinet := Node3D.new()
		cabinet.name = "StreetUtilityCabinet_%02d" % cabinet_index
		cabinet.position = Vector3(-11.6 if cabinet_index == 0 else 11.6, 0.0, 12.0 if cabinet_index == 0 else -52.0)
		add_child(cabinet)
		_box(cabinet, "CabinetBody", Vector3(0.85, 1.35, 0.62), Vector3(0, 0.68, 0), Color(0.38, 0.43, 0.42), false)
		_box(cabinet, "CabinetDoor", Vector3(0.68, 1.12, 0.035), Vector3(0, 0.68, -0.33), Color(0.31, 0.36, 0.35), false)
		_box(cabinet, "CabinetHandle", Vector3(0.05, 0.22, 0.05), Vector3(0.24, 0.68, -0.37), Color(0.12, 0.13, 0.13), false)


func _build_street_activity() -> void:
	# Original, lightweight street-life props. Dynamic vendors and pedestrians
	# belong to later NPC/economy sprints; these are visual scene dressing only.
	_add_vendor_stall(Vector3(-10.7, 0.0, 38.0), "FRUIT & VEG")
	_add_vendor_stall(Vector3(10.7, 0.0, -36.0), "SNACKS")
	_add_a_frame_board(Vector3(-10.5, 0.0, -3.0), "TODAY'S SPECIAL")
	_add_a_frame_board(Vector3(10.5, 0.0, 18.0), "WELCOME")
	_add_display_crates(Vector3(-10.8, 0.0, -24.0))
	_add_display_crates(Vector3(10.8, 0.0, 52.0))
	_add_community_noticeboard(Vector3(10.7, 0.0, -18.0))


func _add_vendor_stall(centre: Vector3, stall_label: String) -> void:
	var stall := Node3D.new()
	stall.name = "StreetVendorDisplay_" + stall_label.replace(" ", "_").replace("&", "AND")
	stall.position = centre
	add_child(stall)
	var frame := Color(0.18, 0.20, 0.19)
	var counter := Color(0.42, 0.27, 0.16)
	_box(stall, "Counter", Vector3(2.5, 0.95, 1.15), Vector3(0, 0.58, 0), counter, false)
	_box(stall, "CounterTop", Vector3(2.65, 0.12, 1.25), Vector3(0, 1.12, 0), Color(0.28, 0.30, 0.27), false)
	for leg_x in [-1.05, 1.05]:
		_box(stall, "CanopySupport_%s" % leg_x, Vector3(0.10, 2.25, 0.10), Vector3(leg_x, 1.55, -0.42), frame, false)
	_box(stall, "Canopy", Vector3(2.9, 0.16, 1.65), Vector3(0, 2.72, 0), Color(0.68, 0.30, 0.16), false)
	_box(stall, "FrontApron", Vector3(2.5, 0.38, 0.08), Vector3(0, 0.68, -0.59), Color(0.20, 0.32, 0.25), false)
	_add_board_text(stall, "VendorLabel", stall_label, Vector3(0, 1.32, -0.62), Vector3(0, 0, -1), 0.03, 34, 0.012, 4)
	# Simple colourful produce/stock shapes: decorative only, not interactive.
	for stock_index in range(5):
		var stock_x := -0.85 + float(stock_index) * 0.42
		_sphere(stall, "StockDisplay_%02d" % stock_index, 0.18, Vector3(stock_x, 1.34, 0.12), [Color(0.72, 0.22, 0.12), Color(0.82, 0.58, 0.12), Color(0.25, 0.52, 0.22)][stock_index % 3])


func _add_a_frame_board(centre: Vector3, wording: String) -> void:
	var board := Node3D.new()
	board.name = "PavementAFrame_" + wording.replace(" ", "_").replace("'", "")
	board.position = centre
	add_child(board)
	_box(board, "BoardFace", Vector3(0.10, 1.05, 0.72), Vector3(0, 0.78, 0), Color(0.16, 0.25, 0.23), false)
	_box(board, "BoardFoot", Vector3(0.55, 0.10, 0.9), Vector3(0, 0.12, 0), Color(0.13, 0.14, 0.13), false)
	_add_board_text(board, "BoardText", wording, Vector3(0, 0.83, 0), Vector3(1, 0, 0), 0.065, 25, 0.009, 4)


func _add_display_crates(centre: Vector3) -> void:
	var display := Node3D.new()
	display.name = "ShopDeliveryDisplay"
	display.position = centre
	add_child(display)
	for crate_index in range(3):
		var offset_x := float(crate_index % 2) * 0.72
		var offset_z := float(crate_index / 2) * 0.62
		_box(display, "DeliveryCrate_%02d" % crate_index, Vector3(0.62, 0.58, 0.58), Vector3(offset_x, 0.30, offset_z), Color(0.42, 0.29, 0.17), false)
		_box(display, "CrateBand_%02d" % crate_index, Vector3(0.64, 0.08, 0.60), Vector3(offset_x, 0.34, offset_z), Color(0.28, 0.20, 0.13), false)


func _add_community_noticeboard(centre: Vector3) -> void:
	var noticeboard := Node3D.new()
	noticeboard.name = "CommunityNoticeboard"
	noticeboard.position = centre
	add_child(noticeboard)
	_box(noticeboard, "NoticeboardPostLeft", Vector3(0.12, 2.1, 0.12), Vector3(-0.72, 1.05, 0), Color(0.20, 0.21, 0.19), false)
	_box(noticeboard, "NoticeboardPostRight", Vector3(0.12, 2.1, 0.12), Vector3(0.72, 1.05, 0), Color(0.20, 0.21, 0.19), false)
	_box(noticeboard, "NoticeboardPanel", Vector3(1.65, 1.15, 0.14), Vector3(0, 1.55, 0), Color(0.38, 0.27, 0.17), false)
	for notice_index in range(3):
		_box(noticeboard, "CommunityNotice_%02d" % notice_index, Vector3(0.38, 0.56, 0.035), Vector3(-0.48 + float(notice_index) * 0.48, 1.58, -0.09), [Color(0.84, 0.76, 0.56), Color(0.70, 0.78, 0.72), Color(0.82, 0.68, 0.59)][notice_index], false)


func _cylinder(parent: Node3D, node_name: String, radius: float, height: float, centre: Vector3, colour: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.9
	mesh_instance.material_override = material
	mesh_instance.position = centre
	parent.add_child(mesh_instance)


func _sphere(parent: Node3D, node_name: String, radius: float, centre: Vector3, colour: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 1.0
	mesh_instance.material_override = material
	mesh_instance.position = centre
	parent.add_child(mesh_instance)


func _box(parent: Node3D, node_name: String, dimensions: Vector3, centre: Vector3, colour: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material_for(colour)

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


## Sprint 46: realistic surfaces. Known palette colours map to shared textured
## materials; anything else becomes a plain painted finish.
func _material_for(colour: Color) -> Material:
	if colour == ROAD_DARK:
		return DurbanMaterials.asphalt()
	if colour == PAVEMENT:
		return DurbanMaterials.pavement()
	if colour == CONCRETE:
		return DurbanMaterials.concrete()
	if colour == WINDOW or (colour.a < 1.0 and colour.b > colour.r):
		return DurbanMaterials.glass()
	if BUILDING_COLOURS.has(colour):
		return DurbanMaterials.plaster(colour)
	return DurbanMaterials.paint(colour, 0.75)


## Sign lettering readable from both sides. Label3D text is drawn mirrored when
## seen from behind, so each face of a board gets its own one-sided label.
## `normal` is the board's horizontal facing direction in the parent's space.
func _add_board_text(parent: Node3D, node_name: String, wording: String, board_centre: Vector3, normal: Vector3, offset: float, font_size: int, pixel_size: float, outline: int) -> void:
	for face in [1.0, -1.0]:
		var direction: Vector3 = normal * face
		var label := Label3D.new()
		label.name = node_name + ("_Front" if face > 0.0 else "_Back")
		label.text = wording
		label.font_size = font_size
		label.pixel_size = pixel_size
		label.outline_size = outline
		label.double_sided = false
		label.position = board_centre + direction * offset
		label.rotation.y = atan2(direction.x, direction.z)
		parent.add_child(label)
