extends CanvasLayer

## Lightweight pause overlay. This node remains active while the game tree is paused.

@onready var panel: Control = $PausePanel
@onready var instructions: Label = $PausePanel/PauseInstructions

var is_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		is_open = not is_open
		panel.visible = is_open
		get_tree().paused = is_open
		if is_open or OS.has_feature("web"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		instructions.text = "Press ESC to resume\nF5 Save   F9 Load\nWASD or Arrows Move   Shift Run   Space Jump"
		get_viewport().set_input_as_handled()
	elif is_open and event.is_action_pressed("save_game"):
		instructions.text = "Game saved." if GameState.save_game() else "Could not save the game.\nPress ESC to resume."
		get_viewport().set_input_as_handled()
	elif is_open and event.is_action_pressed("load_game"):
		instructions.text = "Saved game loaded." if GameState.load_game() else "No valid save file found.\nPress ESC to resume."
		get_viewport().set_input_as_handled()
