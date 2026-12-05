extends Node

## Offline-first player economy, inventory and save/load service.

const SAVE_PATH := "user://project_mzansi_save.json"

var money: int = 0
var inventory: Dictionary = {}
var saved_story_choice: String = ""


func add_money(amount: int) -> void:
	money = maxi(0, money + amount)


func add_item(item_id: String, amount: int = 1) -> void:
	var current_amount := int(inventory.get(item_id, 0))
	var next_amount := maxi(0, current_amount + amount)
	if next_amount == 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = next_amount


func save_game() -> bool:
	var mission_manager := get_tree().get_first_node_in_group("mission_manager")
	var story_manager := get_tree().get_first_node_in_group("story_manager")
	var save_data := {
		"version": 1,
		"money": money,
		"inventory": inventory,
		"mission": mission_manager.get_save_data() if mission_manager and mission_manager.has_method("get_save_data") else {},
		"story_choice": story_manager.choice_id if story_manager else saved_story_choice,
		"characters": CharacterRoster.get_save_data(),
		"wanted": WantedSystem.get_save_data()
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing.")
		return false
	file.store_string(JSON.stringify(save_data))
	file.close()
	return true


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Save file is not valid game data.")
		return false

	money = maxi(0, int(parsed.get("money", 0)))
	var loaded_inventory: Variant = parsed.get("inventory", {})
	inventory = loaded_inventory if typeof(loaded_inventory) == TYPE_DICTIONARY else {}
	saved_story_choice = str(parsed.get("story_choice", ""))
	var character_data: Variant = parsed.get("characters", {})
	if character_data is Dictionary:
		CharacterRoster.load_save_data(character_data)
	var wanted_data: Variant = parsed.get("wanted", {})
	if wanted_data is Dictionary:
		WantedSystem.load_save_data(wanted_data)

	var mission_manager := get_tree().get_first_node_in_group("mission_manager")
	if mission_manager and mission_manager.has_method("load_save_data"):
		mission_manager.load_save_data(parsed.get("mission", {}))
	var story_manager := get_tree().get_first_node_in_group("story_manager")
	if story_manager and story_manager.has_method("load_choice"):
		story_manager.load_choice(saved_story_choice)
	return true
