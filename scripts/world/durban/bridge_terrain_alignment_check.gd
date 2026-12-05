extends Node3D

## Read-only QA probes for checking bridge approach ends against terrain collision.
## Assign probe X/Z positions and expected local surface heights from reviewed geometry.
## Terrain must use a dedicated collision layer selected by terrain_collision_mask.
## This component reports gaps/penetration; it never modifies terrain or road meshes.

@export var run_on_ready: bool = false
@export var probe_points_xz: Array[Vector2] = []
@export var expected_surface_heights_local: PackedFloat32Array = PackedFloat32Array()
@export_flags_3d_physics var terrain_collision_mask: int = 1
@export var ray_start_height_m: float = 20.0
@export var ray_depth_m: float = 40.0
@export var allowed_height_difference_m: float = 0.15

var last_report: Dictionary = {}


func _ready() -> void:
	if run_on_ready:
		validate_terrain_contact()


func validate_terrain_contact() -> Dictionary:
	if not _inputs_are_valid():
		last_report = {
			"valid": false,
			"status": "invalid_inputs",
			"message": "Supply matching probe positions and expected heights, plus valid ray settings."
		}
		push_warning(str(last_report["message"]))
		return last_report

	if get_world_3d() == null:
		last_report = {"valid": false, "status": "no_world", "message": "No active 3D world is available."}
		return last_report

	var space_state := get_world_3d().direct_space_state
	var results: Array[Dictionary] = []
	var all_within_tolerance := true

	for index in range(probe_points_xz.size()):
		var xz := probe_points_xz[index]
		var expected_y := expected_surface_heights_local[index]
		var ray_from := to_global(Vector3(xz.x, expected_y + ray_start_height_m, xz.y))
		var ray_to := to_global(Vector3(xz.x, expected_y - ray_depth_m, xz.y))
		var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to, terrain_collision_mask)
		var hit := space_state.intersect_ray(query)

		if hit.is_empty():
			all_within_tolerance = false
			results.append({
				"probe": index,
				"hit": false,
				"expected_world_y": to_global(Vector3(xz.x, expected_y, xz.y)).y,
				"message": "No terrain collision found beneath this probe."
			})
			continue

		var expected_world_y := to_global(Vector3(xz.x, expected_y, xz.y)).y
		var hit_position: Vector3 = hit["position"]
		var actual_world_y := hit_position.y
		var difference := actual_world_y - expected_world_y
		var within_tolerance := absf(difference) <= allowed_height_difference_m
		if not within_tolerance:
			all_within_tolerance = false

		results.append({
			"probe": index,
			"hit": true,
			"expected_world_y": expected_world_y,
			"terrain_world_y": actual_world_y,
			"height_difference_m": difference,
			"within_tolerance": within_tolerance,
			"message": "Within tolerance." if within_tolerance else "Terrain is above or below the expected road surface."
		})

	last_report = {
		"valid": true,
		"status": "pass" if all_within_tolerance else "review_required",
		"probe_count": probe_points_xz.size(),
		"passed": all_within_tolerance,
		"allowed_height_difference_m": allowed_height_difference_m,
		"results": results
	}
	print("Bridge terrain contact QA: ", last_report["status"], " (", results.size(), " probes)")
	return last_report


func _inputs_are_valid() -> bool:
	if probe_points_xz.is_empty() or probe_points_xz.size() != expected_surface_heights_local.size():
		return false
	if terrain_collision_mask <= 0:
		return false
	if not is_finite(ray_start_height_m) or ray_start_height_m <= 0.0:
		return false
	if not is_finite(ray_depth_m) or ray_depth_m <= 0.0:
		return false
	if not is_finite(allowed_height_difference_m) or allowed_height_difference_m < 0.0:
		return false
	for height in expected_surface_heights_local:
		if not is_finite(height):
			return false
	return true
