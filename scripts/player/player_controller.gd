extends CharacterBody3D

## Sprint 2 prototype controller for keyboard and mouse testing.

@export var protagonist_profile: ProtagonistProfile
@export var walk_speed: float = 4.0
@export var sprint_speed: float = 6.5
@export var jump_velocity: float = 4.5
@export var acceleration: float = 18.0
@export var rotation_speed: float = 10.0
@export var mouse_sensitivity: float = 0.0025
@export var minimum_camera_pitch: float = deg_to_rad(-45.0)
@export var maximum_camera_pitch: float = deg_to_rad(25.0)

@onready var spring_arm: SpringArm3D = $SpringArm3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	add_to_group("player")
	if protagonist_profile != null:
		set_meta("character_id", protagonist_profile.character_id)
	if not CharacterRoster.switch_denied.is_connected(_on_character_switch_denied):
		CharacterRoster.switch_denied.connect(_on_character_switch_denied)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character"):
		var switched := CharacterRoster.request_next_character()
		if switched:
			var hud := get_tree().get_first_node_in_group("game_hud")
			if hud and hud.has_method("show_message"):
				var active_data := CharacterRoster.get_active_character_data()
				hud.show_message("Now playing: %s" % active_data.get("display_title", "Protagonist"))
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("interact"):
		var nearby_vehicle := get_tree().get_first_node_in_group("nearby_vehicle")
		if nearby_vehicle and nearby_vehicle.has_method("toggle_driver"):
			nearby_vehicle.toggle_driver(self)
			get_viewport().set_input_as_handled()
			return
		var nearby_person := get_tree().get_first_node_in_group("nearby_interactable")
		if nearby_person and nearby_person.has_method("interact"):
			nearby_person.interact()
			get_viewport().set_input_as_handled()
			return
		var nearby_target := get_tree().get_first_node_in_group("nearby_mission_target")
		if nearby_target and nearby_target.has_method("interact"):
			nearby_target.interact()
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		spring_arm.rotation.x = clamp(
			spring_arm.rotation.x - event.relative.y * mouse_sensitivity,
			minimum_camera_pitch,
			maximum_camera_pitch
		)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_vector := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var direction := Vector3(input_vector.x, 0.0, input_vector.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	# Movement follows the character's current facing direction.
	var world_direction := global_transform.basis * direction
	world_direction.y = 0.0
	world_direction = world_direction.normalized()

	var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := world_direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if world_direction.length_squared() > 0.001:
		var target_angle := atan2(-world_direction.x, -world_direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)

	move_and_slide()



func _on_character_switch_denied(reason: String) -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message(reason)
