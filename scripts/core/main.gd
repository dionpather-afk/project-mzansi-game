extends Node3D

## Main-scene startup, player diagnostics and simple dialogue HUD.

@onready var player: CharacterBody3D = $Player
@onready var status_label: Label = $CanvasLayer/StatusLabel
@onready var dialogue_label: Label = $CanvasLayer/DialogueLabel
@onready var mission_manager: Node = $MissionManager

var message_time_remaining: float = 0.0


func _ready() -> void:
	add_to_group("game_hud")
	print("Project Mzansi: player, CBD block, vehicle and pedestrian systems loaded.")
	print("Controls: WASD move, Shift run, Space jump, mouse look, E interact/vehicle.")
	WantedSystem.wanted_message.connect(show_message)
	if OS.has_feature("web"):
		_use_browser_settings()


func _use_browser_settings() -> void:
	# Browsers have less graphics headroom, so use shorter shadows and no glow.
	var sun: DirectionalLight3D = $DirectionalLight3D
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 70.0
	var environment: Environment = $WorldEnvironment.environment
	environment.glow_enabled = false
	get_viewport().scaling_3d_scale = 0.8


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		if $PoliceResponse.try_comply():
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F6 and OS.is_debug_build():
		WantedSystem.report_incident(2, "Development test incident", "sprint19_test_witness", "Temporary Sprint 19 debug evidence")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("save_game"):
		var saved := GameState.save_game()
		show_message("Game saved." if saved else "Could not save the game.")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("load_game"):
		var loaded := GameState.load_game()
		show_message("Saved game loaded." if loaded else "No valid save file found.")
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var floor_state := "Grounded" if player.is_on_floor() else "Airborne"
	status_label.text = (
		"PROJECT MZANSI  |  GREATER DURBAN PROTOTYPE\n"
		+ ("Click the game, then move or drag the mouse to look\n" if OS.has_feature("web") and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED else "")
		+ "WASD or Arrows Move   Shift Run   Space Jump\n"
		+ "E Talk / Enter Vehicle   WASD or Arrows Drive\n"
		+ "Character: %s\n" % CharacterRoster.get_active_character_data().get("display_title", "Protagonist")
		+ "%s\n" % WantedSystem.get_hud_text()
		+ ("G Comply when police are close\n" if WantedSystem.wanted_stars > 0 else "")
		+ "Speed: %.1f m/s   State: %s   Cash: R%d\n%s" % [horizontal_speed, floor_state, GameState.money, mission_manager.get_status_text()]
	)
	if message_time_remaining > 0.0:
		message_time_remaining -= delta
		if message_time_remaining <= 0.0:
			dialogue_label.text = ""
			dialogue_label.visible = false


func show_message(message: String) -> void:
	dialogue_label.text = message
	dialogue_label.visible = true
	message_time_remaining = 5.0
