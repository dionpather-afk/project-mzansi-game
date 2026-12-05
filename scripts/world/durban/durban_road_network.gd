extends Node

## Provisional Greater Durban navigation graph.
## Coordinates are game-space placeholders, not surveyed geographic positions.
## Replace this graph only after GIS geometry and licensing are validated.

const ROAD_NODES := {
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

const ROAD_LINKS := [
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

var adjacency: Dictionary = {}


func _ready() -> void:
	_build_graph()


func _build_graph() -> void:
	adjacency.clear()
	for node_id in ROAD_NODES.keys():
		adjacency[node_id] = []
	for link: Array in ROAD_LINKS:
		var from_id: String = link[0]
		var to_id: String = link[1]
		var distance: float = ROAD_NODES[from_id].distance_to(ROAD_NODES[to_id])
		adjacency[from_id].append({"to": to_id, "cost": distance})
		adjacency[to_id].append({"to": from_id, "cost": distance})


func nearest_node_id(world_position: Vector3) -> String:
	var nearest_id := ""
	var nearest_distance := INF
	for node_id in ROAD_NODES.keys():
		var node_position: Vector3 = ROAD_NODES[node_id]
		var distance := Vector2(world_position.x, world_position.z).distance_to(Vector2(node_position.x, node_position.z))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = str(node_id)
	return nearest_id


func get_route(start_position: Vector3, destination_position: Vector3) -> PackedVector3Array:
	var start_id := nearest_node_id(start_position)
	var destination_id := nearest_node_id(destination_position)
	var result := PackedVector3Array()
	if start_id.is_empty() or destination_id.is_empty():
		return result
	if start_id == destination_id:
		result.append(ROAD_NODES[destination_id])
		return result

	var distances: Dictionary = {}
	var previous: Dictionary = {}
	var unvisited: Array[String] = []
	for node_id in ROAD_NODES.keys():
		distances[node_id] = INF
		previous[node_id] = ""
		unvisited.append(str(node_id))
	distances[start_id] = 0.0

	while not unvisited.is_empty():
		var current_id := ""
		var current_distance := INF
		for candidate in unvisited:
			if float(distances[candidate]) < current_distance:
				current_distance = float(distances[candidate])
				current_id = candidate
		if current_id.is_empty() or current_distance == INF:
			break
		if current_id == destination_id:
			break
		unvisited.erase(current_id)
		for edge: Dictionary in adjacency[current_id]:
			var neighbour: String = edge["to"]
			if not unvisited.has(neighbour):
				continue
			var candidate_distance := current_distance + float(edge["cost"])
			if candidate_distance < float(distances[neighbour]):
				distances[neighbour] = candidate_distance
				previous[neighbour] = current_id

	if float(distances[destination_id]) == INF:
		return result

	var reverse_path: Array[String] = []
	var cursor := destination_id
	while not cursor.is_empty():
		reverse_path.append(cursor)
		if cursor == start_id:
			break
		cursor = str(previous[cursor])
	reverse_path.reverse()
	for node_id in reverse_path:
		result.append(ROAD_NODES[node_id])
	return result


func get_graph_status() -> String:
	return "PROVISIONAL GAME-SPACE GRAPH – GIS ROAD GEOMETRY NOT YET VERIFIED"
