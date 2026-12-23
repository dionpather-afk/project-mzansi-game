extends CharacterBody3D

## Lightweight third-person controller with procedural placeholder locomotion.

@export var protagonist_profile: ProtagonistProfile
@export var walk_speed: float = 4.0
@export var sprint_speed: float = 6.5
@export var jump_velocity: float = 4.5
@export var acceleration: float = 18.0
@export var mouse_sensitivity: float = 0.0025
@export var keyboard_turn_speed: float = 2.2
@export var minimum_camera_pitch: float = deg_to_rad(-45.0)
@export var maximum_camera_pitch: float = deg_to_rad(25.0)
@export var camera_follow_smoothing: float = 10.0
@export var walk_cycle_speed: float = 8.0
@export var run_cycle_speed: float = 11.0
@export var limb_swing_amount: float = 0.48

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var left_arm: Node3D = $LeftArmPivot
@onready var right_arm: Node3D = $RightArmPivot
@onready var left_leg: Node3D = $LeftLegPivot
@onready var right_leg: Node3D = $RightLegPivot

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var gait_phase: float = 0.0
var camera_target_position: Vector3 = Vector3(0.0, 1.55, 0.0)


func _ready() -> void:
	add_to_group("player")
	if protagonist_profile != null:
		set_meta("character_id", protagonist_profile.character_id)
	if not CharacterRoster.switch_denied.is_connected(_on_character_switch_denied):
		CharacterRoster.switch_denied.connect(_on_character_switch_denied)
	# Browsers only hand over the mouse after a click.
	if not OS.has_feature("web"):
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

	# Holding a mouse button and dragging also works, because some browsers
	# do not allow a game to capture the mouse.
	if event is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or event.button_mask != 0):
		rotate_y(-event.relative.x * mouse_sensitivity)
		spring_arm.rotation.x = clamp(
			spring_arm.rotation.x - event.relative.y * mouse_sensitivity,
			minimum_camera_pitch,
			maximum_camera_pitch
		)


func _physics_process(delta: float) -> void:
	rotate_y(Input.get_axis("turn_right", "turn_left") * keyboard_turn_speed * delta)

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

	# The camera is attached to the character, so the mouse sets the facing
	# direction and the keys walk forwards, backwards and sideways from it.
	var world_direction := global_transform.basis * direction
	world_direction.y = 0.0
	world_direction = world_direction.normalized()

	var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := world_direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	move_and_slide()


func _process(delta: float) -> void:
	# Smooth the camera rig itself; Camera3D does not need unsupported smoothing properties.
	var follow_weight := 1.0 - exp(-camera_follow_smoothing * delta)
	spring_arm.position = spring_arm.position.lerp(camera_target_position, follow_weight)

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var movement_ratio := clampf(horizontal_speed / maxf(sprint_speed, 0.01), 0.0, 1.0)

	if movement_ratio > 0.08 and is_on_floor():
		var cycle_speed := run_cycle_speed if Input.is_action_pressed("sprint") else walk_cycle_speed
		gait_phase += delta * cycle_speed
		var swing := sin(gait_phase) * limb_swing_amount * movement_ratio
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		left_leg.rotation.x = -swing
		right_leg.rotation.x = swing
	else:
		gait_phase = 0.0
		left_arm.rotation.x = lerp_angle(left_arm.rotation.x, 0.0, delta * 8.0)
		right_arm.rotation.x = lerp_angle(right_arm.rotation.x, 0.0, delta * 8.0)
		left_leg.rotation.x = lerp_angle(left_leg.rotation.x, 0.0, delta * 8.0)
		right_leg.rotation.x = lerp_angle(right_leg.rotation.x, 0.0, delta * 8.0)


func _on_character_switch_denied(reason: String) -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message(reason)
