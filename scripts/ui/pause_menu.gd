extends CanvasLayer

## Lightweight pause overlay. This node remains active while the game tree is paused.

@onready var panel: Control = $PausePanel

var is_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		is_open = not is_open
		panel.visible = is_open
		get_tree().paused = is_open
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if is_open else Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
