extends RefCounted

## Shared lightweight traffic-light approach logic for route-following vehicles.
## Controllers provide get_signal_state_for_direction(direction) and belong to
## the traffic_signal_controllers group.

static func calculate_safe_speed(
	tree: SceneTree,
	vehicle_position: Vector3,
	direction: Vector3,
	desired_speed: float,
	current_speed: float,
	braking_rate: float
) -> float:
	var safe_speed := desired_speed
	var approach_distance := 28.0
	var stop_line_distance := 9.5
	var lateral_tolerance := 10.0
	var effective_braking := maxf(braking_rate, 0.1)
	var braking_distance := (current_speed * current_speed) / (2.0 * effective_braking) + 2.0

	for controller in tree.get_nodes_in_group("traffic_signal_controllers"):
		if not is_instance_valid(controller) or not controller is Node3D:
			continue
		if not controller.has_method("get_signal_state_for_direction"):
			continue

		var offset: Vector3 = controller.global_position - vehicle_position
		offset.y = 0.0
		var ahead_distance := offset.dot(direction)
		if ahead_distance <= 0.0 or ahead_distance >= approach_distance:
			continue

		var lateral_offset := offset - direction * ahead_distance
		if lateral_offset.length() > lateral_tolerance:
			continue

		var signal_state := str(controller.call("get_signal_state_for_direction", direction))
		if signal_state == "green":
			continue
		# On amber, stop only when the vehicle has enough room to brake safely.
		if signal_state == "amber" and current_speed > 0.1 and ahead_distance <= braking_distance:
			continue

		var clearance := clampf(
			(ahead_distance - stop_line_distance) / (approach_distance - stop_line_distance),
			0.0,
			1.0
		)
		safe_speed = minf(safe_speed, desired_speed * clearance)
		if ahead_distance <= stop_line_distance:
			safe_speed = 0.0

	return safe_speed
