extends CharacterBody3D

## Lightweight pedestrian patrol. Routes are local offsets converted to fixed world points at startup.

@export var patrol_points: Array[Vector3] = [Vector3.ZERO, Vector3(0, 0, 12), Vector3(0, 0, 24), Vector3(0, 0, 12)]
@export var walking_speed: float = 1.35
@export var arrival_distance: float = 0.7

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var world_points: Array[Vector3] = []
var target_index: int = 1


func _ready() -> void:
	add_to_group("pedestrians")
	for point in patrol_points:
		world_points.append(global_position + point)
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
