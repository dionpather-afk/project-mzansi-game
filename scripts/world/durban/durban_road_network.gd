extends Node

## Greater Durban navigation graph.
## Uses a reviewed generated GIS graph when present; otherwise retains the provisional fallback.
## The generated graph must be visually checked and calibrated before being enabled.

const GENERATED_GRAPH_PATH := "res://data/geography/game/greater_durban_road_graph.json"

const FALLBACK_NODES := {
	"cbd_core": Vector3(0, 0.2, 0),
	"west_corridor": Vector3(-195, 0.2, 0),
	"cato_centre": Vector3(-250, 0.2, 0),
	"cato_east": Vector3(-198, 0.2, 0),
	"cato_west": Vector3(-302, 0.2, 0),
	"cato_north": Vector3(-250, 0.2, -52),
	"cato_south": Vector3(-250, 0.2, 52),
	"north_corridor": Vector3(0, 0.2, -195),
	"kwamashu_centre": Vector3(0, 0.2, -330),
	"kwamashu_east": Vector3(52, 0.2, -330),
	"kwamashu_west": Vector3(-52, 0.2, -330),
	"kwamashu_north": Vector3(0, 0.2, -382),
	"kwamashu_south": Vector3(0, 0.2, -278),
	"south_corridor": Vector3(0, 0.2, 195),
	"umlazi_centre": Vector3(0, 0.2, 330),
	"umlazi_east": Vector3(52, 0.2, 330),
	"umlazi_west": Vector3(-52, 0.2, 330),
	"umlazi_north": Vector3(0, 0.2, 278),
	"umlazi_south": Vector3(0, 0.2, 382)
}

const FALLBACK_LINKS := [
	["cbd_core", "west_corridor"],
	["west_corridor", "cato_centre"],
	["cbd_core", "north_corridor"],
	["north_corridor", "kwamashu_centre"],
	["cbd_core", "south_corridor"],
	["south_corridor", "umlazi_centre"],
	["cato_centre", "cato_east"],
	["cato_centre", "cato_west"],
	["cato_centre", "cato_north"],
	["cato_centre", "cato_south"],
	["kwamashu_centre", "kwamashu_east"],
	["kwamashu_centre", "kwamashu_west"],
	["kwamashu_centre", "kwamashu_north"],
	["kwamashu_centre", "kwamashu_south"],
	["umlazi_centre", "umlazi_east"],
	["umlazi_centre", "umlazi_west"],
	["umlazi_centre", "umlazi_north"],
	["umlazi_centre", "umlazi_south"]
]

var road_nodes: Dictionary = {}
var adjacency: Dictionary = {}
var using_generated_graph := false
var generated_graph_message := ""


func _ready() -> void:
	_build_fallback_graph()
	_try_load_generated_graph()


func _build_fallback_graph() -> void:
	road_nodes = FALLBACK_NODES.duplicate()
	adjacency.clear()
	for node_id in road_nodes.keys():
		adjacency[node_id] = []
	for link: Array in FALLBACK_LINKS:
		var from_id: Variant = link[0]
		var to_id: Variant = link[1]
		var distance: float = road_nodes[from_id].distance_to(road_nodes[to_id])
		adjacency[from_id].append({"to": to_id, "cost": distance})
		adjacency[to_id].append({"to": from_id, "cost": distance})
	using_generated_graph = false


func _try_load_generated_graph() -> void:
	if not FileAccess.file_exists(GENERATED_GRAPH_PATH):
		generated_graph_message = "Generated GIS graph not found; provisional fallback active."
		return

	var file := FileAccess.open(GENERATED_GRAPH_PATH, FileAccess.READ)
	if file == null:
		generated_graph_message = "Could not open generated GIS graph; provisional fallback active."
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		generated_graph_message = "Generated GIS graph JSON is invalid; provisional fallback active."
		return

	var payload: Dictionary = parsed
	if str(payload.get("format", "")) != "project-mzansi-road-graph-v1":
		generated_graph_message = "Generated GIS graph format is unsupported; provisional fallback active."
		return

	var raw_nodes: Variant = payload.get("nodes", [])
	var raw_edges: Variant = payload.get("edges", [])
	if not raw_nodes is Array or not raw_edges is Array or raw_nodes.is_empty() or raw_edges.is_empty():
		generated_graph_message = "Generated GIS graph has no usable nodes or edges; provisional fallback active."
		return

	var candidate_nodes: Dictionary = {}
	var candidate_adjacency: Dictionary = {}
	for item in raw_nodes:
		if not item is Dictionary or not item.has("id") or not item.has("x") or not item.has("z"):
			generated_graph_message = "Generated GIS graph contains a malformed node; provisional fallback active."
			return
		var node_id: int = int(item["id"])
		candidate_nodes[node_id] = Vector3(float(item["x"]), 0.2, float(item["z"]))
		candidate_adjacency[node_id] = []

	var valid_edges := 0
	for edge in raw_edges:
		if not edge is Dictionary or not edge.has("from") or not edge.has("to"):
			continue
		var from_id: int = int(edge["from"])
		var to_id: int = int(edge["to"])
		if not candidate_nodes.has(from_id) or not candidate_nodes.has(to_id) or from_id == to_id:
			continue
		var cost: float = float(edge.get("cost", candidate_nodes[from_id].distance_to(candidate_nodes[to_id])))
		if cost <= 0.0:
			continue
		candidate_adjacency[from_id].append({"to": to_id, "cost": cost})
		candidate_adjacency[to_id].append({"to": from_id, "cost": cost})
		valid_edges += 1

	if valid_edges == 0:
		generated_graph_message = "Generated GIS graph has no valid connections; provisional fallback active."
		return

	road_nodes = candidate_nodes
	adjacency = candidate_adjacency
	using_generated_graph = true
	var qa: Dictionary = payload.get("qa", {})
	generated_graph_message = "Generated GIS graph loaded: %d nodes, %d edges, %d reported components. Map QA is still required." % [
		road_nodes.size(), valid_edges, int(qa.get("connected_components", -1))
	]
	print(generated_graph_message)


func nearest_node_id(world_position: Vector3) -> Variant:
	var nearest_id: Variant = null
	var nearest_distance := INF
	for node_id in road_nodes.keys():
		var node_position: Vector3 = road_nodes[node_id]
		var distance := Vector2(world_position.x, world_position.z).distance_to(Vector2(node_position.x, node_position.z))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = node_id
	return nearest_id


func get_route(start_position: Vector3, destination_position: Vector3) -> PackedVector3Array:
	var result := PackedVector3Array()
	var start_id: Variant = nearest_node_id(start_position)
	var destination_id: Variant = nearest_node_id(destination_position)
	if start_id == null or destination_id == null:
		return result
	if start_id == destination_id:
		result.append(road_nodes[destination_id])
		return result

	var distances: Dictionary = {}
	var previous: Dictionary = {}
	var unvisited: Array = []
	for node_id in road_nodes.keys():
		distances[node_id] = INF
		previous[node_id] = null
		unvisited.append(node_id)
	distances[start_id] = 0.0

	while not unvisited.is_empty():
		var current_id: Variant = null
		var current_distance := INF
		for candidate in unvisited:
			if float(distances[candidate]) < current_distance:
				current_distance = float(distances[candidate])
				current_id = candidate
		if current_id == null or current_distance == INF:
			break
		if current_id == destination_id:
			break
		unvisited.erase(current_id)
		for edge: Dictionary in adjacency[current_id]:
			var neighbour: Variant = edge["to"]
			if not unvisited.has(neighbour):
				continue
			var candidate_distance := current_distance + float(edge["cost"])
			if candidate_distance < float(distances[neighbour]):
				distances[neighbour] = candidate_distance
				previous[neighbour] = current_id

	if float(distances[destination_id]) == INF:
		return result

	var reverse_path: Array = []
	var cursor: Variant = destination_id
	while cursor != null:
		reverse_path.append(cursor)
		if cursor == start_id:
			break
		cursor = previous[cursor]
	if reverse_path.back() != start_id:
		return result
	reverse_path.reverse()
	for node_id in reverse_path:
		result.append(road_nodes[node_id])
	return result


func get_graph_status() -> String:
	if using_generated_graph:
		return generated_graph_message
	return "PROVISIONAL FALLBACK – " + generated_graph_message
