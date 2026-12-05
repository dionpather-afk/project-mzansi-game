extends Node

## Short opening story setup with a choice that changes the first delivery task.

var choice_id: String = ""
var choice_locked: bool = false


func _ready() -> void:
	add_to_group("story_manager")
	call_deferred("_show_intro")


func _show_intro() -> void:
	_show("DURBAN: A neighbour has asked you to help deliver a parcel to the local community centre.\nChoose your approach: press 1 to help a neighbour first, or 2 to prioritise the delivery.")


func _unhandled_input(event: InputEvent) -> void:
	if choice_locked:
		return
	if event.is_action_pressed("story_help_neighbour"):
		_set_choice("help_neighbour")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("story_prioritise_delivery"):
		_set_choice("prioritise_delivery")
		get_viewport().set_input_as_handled()


func _set_choice(selected_choice: String) -> void:
	choice_id = selected_choice
	choice_locked = true
	var mission_manager := get_tree().get_first_node_in_group("mission_manager")
	if mission_manager and mission_manager.has_method("apply_story_choice"):
		mission_manager.apply_story_choice(choice_id)
	if choice_id == "help_neighbour":
		_show("You chose to help a neighbour first. The delivery window is longer, but the reward is smaller.")
	else:
		_show("You chose to prioritise the delivery. The time limit is tighter, but the reward is higher.")


func load_choice(saved_choice: String) -> void:
	if saved_choice == "help_neighbour" or saved_choice == "prioritise_delivery":
		choice_id = saved_choice
		choice_locked = true
		var mission_manager := get_tree().get_first_node_in_group("mission_manager")
		if mission_manager and mission_manager.has_method("apply_story_choice"):
			mission_manager.apply_story_choice(choice_id)


func _show(message: String) -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message(message)
