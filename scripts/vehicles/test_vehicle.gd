extends CharacterBody3D

## Simple original low-poly test car for Sprint 4. Physics feel is provisional.

@export var forward_acceleration: float = 13.0
@export var reverse_acceleration: float = 7.0
@export var maximum_speed: float = 22.0
@export var reverse_speed: float = 7.0
@export var braking_strength: float = 20.0
@export var rolling_drag: float = 3.5
@export var steering_rate: float = 1.7
@export var mouse_sensitivity: float = 0.0025

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var vehicle_camera: Camera3D = $SpringArm3D/Camera3D

var current_speed: float = 0.0
var driver: CharacterBody3D
var nearby_player: CharacterBody3D


func _ready() -> void:
	add_to_group("drivable_vehicle")
	vehicle_camera.current = false
	$InteractionArea.body_entered.connect(_on_interaction_area_body_entered)
	$InteractionArea.body_exited.connect(_on_interaction_area_body_exited)


func _physics_process(delta: float) -> void:
	if driver == null:
		current_speed = move_toward(current_speed, 0.0, rolling_drag * delta)
		return

	var throttle := Input.get_action_strength("move_forward")
	var reverse := Input.get_action_strength("move_backward")
	var steer := clampf(Input.get_axis("move_left", "move_right") + Input.get_axis("turn_left", "turn_right"), -1.0, 1.0)

	if Input.is_action_pressed("jump"):
		current_speed = move_toward(current_speed, 0.0, braking_strength * delta)
	elif throttle > 0.0:
		current_speed = move_toward(current_speed, maximum_speed, forward_acceleration * throttle * delta)
	elif reverse > 0.0:
		current_speed = move_toward(current_speed, -reverse_speed, reverse_acceleration * reverse * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, rolling_drag * delta)

	if absf(current_speed) > 0.2:
		var direction_sign := signf(current_speed)
		rotate_y(-steer * steering_rate * delta * direction_sign)
		# Bring the camera back behind the car while it is moving.
		spring_arm.rotation.y = lerp_angle(spring_arm.rotation.y, 0.0, 1.5 * delta)

	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	move_and_slide()


func toggle_driver(player: CharacterBody3D) -> void:
	if driver == null:
		driver = player
		driver.visible = false
		driver.set_physics_process(false)
		driver.set_process_unhandled_input(false)
		vehicle_camera.current = true
		print("Vehicle entered. W/S accelerate and reverse, A/D steer, Space brake, E exit.")
	elif driver == player and absf(current_speed) < 1.5:
		_exit_vehicle()


func _exit_vehicle() -> void:
	var exiting_player := driver
	driver = null
	vehicle_camera.current = false
	exiting_player.global_position = global_position + global_transform.basis.x * 2.0 + Vector3.UP * 0.2
	exiting_player.visible = true
	exiting_player.set_physics_process(true)
	exiting_player.set_process_unhandled_input(true)
	var player_camera := exiting_player.get_node_or_null("SpringArm3D/Camera3D") as Camera3D
	if player_camera:
		player_camera.current = true
	print("Vehicle exited.")


func _unhandled_input(event: InputEvent) -> void:
	if driver == null:
		return
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or event.button_mask != 0):
		spring_arm.rotation.y -= event.relative.x * mouse_sensitivity
	if event.is_action_pressed("interact"):
		if absf(current_speed) < 1.5:
			_exit_vehicle()
		get_viewport().set_input_as_handled()


func _on_interaction_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and driver == null:
		nearby_player = body as CharacterBody3D
		add_to_group("nearby_vehicle")


func _on_interaction_area_body_exited(body: Node3D) -> void:
	if body == nearby_player:
		nearby_player = null
		remove_from_group("nearby_vehicle")
