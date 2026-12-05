extends Node

## Central roster and switching gate for the planned three-protagonist game.
## Only the Durban lead is available in the current Greater Durban chapter.

signal active_character_changed(character_id: String)
signal switch_denied(reason: String)

const DURBAN_ID := "durban_lead"
const CAPE_TOWN_ID := "cape_town_lead"
const GAUTENG_ID := "gauteng_lead"

var characters: Dictionary = {
	DURBAN_ID: {
		"display_title": "Durban Protagonist",
		"home_region": "Durban, KwaZulu-Natal",
		"cultural_identity": "Black South African Zulu man",
		"story_status": "available",
		"appearance_preset": "durban_male_placeholder"
	},
	CAPE_TOWN_ID: {
		"display_title": "Cape Town Protagonist",
		"home_region": "Cape Town, Western Cape",
		"cultural_identity": "Coloured South African man",
		"story_status": "locked",
		"appearance_preset": "future_placeholder"
	},
	GAUTENG_ID: {
		"display_title": "Gauteng Protagonist",
		"home_region": "Gauteng",
		"cultural_identity": "White South African man",
		"story_status": "locked",
		"appearance_preset": "future_placeholder"
	}
}

var active_character_id: String = DURBAN_ID
var unlocked_character_ids: Array[String] = [DURBAN_ID]

# These state flags are deliberately owned here so later police and mission
# systems can enforce the approved no-switch-during-wanted-state rule.
var police_pursuit_active: bool = false
var unresolved_wanted_state: bool = false
var mission_character_lock: String = ""
var story_control_locked: bool = false


func get_active_character_data() -> Dictionary:
	var data: Variant = characters.get(active_character_id, {})
	return data.duplicate(true) if data is Dictionary else {}


func get_character_data(character_id: String) -> Dictionary:
	var data: Variant = characters.get(character_id, {})
	return data.duplicate(true) if data is Dictionary else {}


func request_switch(character_id: String) -> bool:
	var reason := get_switch_denial_reason(character_id)
	if not reason.is_empty():
		switch_denied.emit(reason)
		return false
	active_character_id = character_id
	active_character_changed.emit(active_character_id)
	return true


func request_next_character() -> bool:
	if unlocked_character_ids.size() < 2:
		switch_denied.emit("Only the Durban protagonist is available at this stage of the story.")
		return false
	var current_index := unlocked_character_ids.find(active_character_id)
	var next_index := (current_index + 1) % unlocked_character_ids.size()
	return request_switch(unlocked_character_ids[next_index])


func get_switch_denial_reason(character_id: String) -> String:
	if not characters.has(character_id):
		return "That character does not exist."
	if not unlocked_character_ids.has(character_id):
		return "That protagonist has not been introduced in the story yet."
	if character_id == active_character_id:
		return "You are already controlling this character."
	if police_pursuit_active:
		return "You cannot switch characters during an active police pursuit."
	if unresolved_wanted_state:
		return "You must resolve the current wanted status before switching characters."
	if story_control_locked:
		return "The current story sequence controls this character."
	if not mission_character_lock.is_empty() and active_character_id == mission_character_lock:
		return "This mission requires you to remain with the current protagonist."
	return ""


func unlock_character(character_id: String) -> bool:
	if not characters.has(character_id):
		return false
	if not unlocked_character_ids.has(character_id):
		unlocked_character_ids.append(character_id)
	characters[character_id]["story_status"] = "available"
	return true


func set_police_state(pursuit_active: bool, wanted_unresolved: bool) -> void:
	police_pursuit_active = pursuit_active
	unresolved_wanted_state = wanted_unresolved


func set_mission_character_lock(character_id: String) -> void:
	mission_character_lock = character_id


func set_story_control_locked(locked: bool) -> void:
	story_control_locked = locked


func get_save_data() -> Dictionary:
	return {
		"active_character_id": active_character_id,
		"unlocked_character_ids": unlocked_character_ids.duplicate()
	}


func load_save_data(data: Dictionary) -> void:
	var loaded_unlocked: Variant = data.get("unlocked_character_ids", [DURBAN_ID])
	unlocked_character_ids.clear()
	if loaded_unlocked is Array:
		for character_id: Variant in loaded_unlocked:
			var id := str(character_id)
			if characters.has(id) and not unlocked_character_ids.has(id):
				unlocked_character_ids.append(id)
	if not unlocked_character_ids.has(DURBAN_ID):
		unlocked_character_ids.push_front(DURBAN_ID)
	var loaded_active := str(data.get("active_character_id", DURBAN_ID))
	if unlocked_character_ids.has(loaded_active):
		active_character_id = loaded_active
	else:
		active_character_id = DURBAN_ID
	active_character_changed.emit(active_character_id)
