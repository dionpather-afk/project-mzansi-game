extends CharacterBody3D

## Lightweight pedestrian patrol and simple proximity conversation.

@export var patrol_points: Array[Vector3] = [Vector3.ZERO, Vector3(0, 0, 12), Vector3(0, 0, 24), Vector3(0, 0, 12)]
@export var walking_speed: float = 1.35
@export var arrival_distance: float = 0.7
@export var display_name: String = "Local resident"
@export_multiline var greeting: String = "Morning. Hope you're enjoying the city."

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var world_points: Array[Vector3] = []
var target_index: int = 1


func _ready() -> void:
	add_to_group("pedestrians")
	for point in patrol_points:
		world_points.append(global_position + point)
	$InteractionArea.body_entered.connect(_on_interaction_area_body_entered)
	$InteractionArea.body_exited.connect(_on_interaction_area_body_exited)
	if world_points.size() < 2:
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var target := world_points[target_index]
	var offset := target - global_position
	offset.y = 0.0

	if offset.length() <= arrival_distance:
		target_index = (target_index + 1) % world_points.size()
		target = world_points[target_index]
		offset = target - global_position
		offset.y = 0.0

	var direction := offset.normalized()
	velocity.x = direction.x * walking_speed
	velocity.z = direction.z * walking_speed
	if direction.length_squared() > 0.01:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()


func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message("%s: %s" % [display_name, greeting])


func _on_interaction_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		add_to_group("nearby_interactable")


func _on_interaction_area_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and is_in_group("nearby_interactable"):
		remove_from_group("nearby_interactable")
