extends Node

## Small first mission: collect a community parcel and deliver it nearby.

@export var mission_time_limit: float = 180.0

var mission_stage: int = 0
var time_remaining: float = 0.0
var reward_amount: int = 250
var mission_failed: bool = false
var mission_completed: bool = false
var story_choice: String = ""


func _ready() -> void:
	add_to_group("mission_manager")
	print("Mission available: A Helpful Delivery.")
	call_deferred("_show", "New task: collect the parcel from the marked pickup point.")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mission_retry") and mission_failed:
		retry_mission()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if mission_stage > 0 and not mission_failed and not mission_completed:
		time_remaining = maxf(0.0, time_remaining - delta)
		if time_remaining <= 0.0:
			mission_failed = true
			_show("Delivery time expired. Press R to retry the task.")


func apply_story_choice(choice: String) -> void:
	story_choice = choice
	if choice == "help_neighbour":
		mission_time_limit = 240.0
		reward_amount = 200
	elif choice == "prioritise_delivery":
		mission_time_limit = 150.0
		reward_amount = 300


func handle_target(target: Node) -> void:
	if mission_failed or mission_completed:
		return
	if mission_stage == 0 and target.target_id == "pickup":
		mission_stage = 1
		GameState.add_item("parcel", 1)
		time_remaining = mission_time_limit
		_show("Parcel collected. Deliver it to the marked community centre.")
	elif mission_stage == 1 and target.target_id == "dropoff":
		mission_stage = 2
		mission_completed = true
		GameState.add_item("parcel", -1)
		GameState.add_money(reward_amount)
		_show("Delivery complete! R%d added to your balance." % reward_amount)


func get_status_text() -> String:
	if mission_failed:
		return "Mission: Failed - press R to retry"
	if mission_completed:
		return "Mission: Complete - reward R%d" % reward_amount
	if mission_stage == 0:
		return "Mission: Collect the parcel at the marked point"
	if mission_stage == 1:
		return "Mission: Deliver parcel | %.0f sec" % time_remaining
	return "Mission: Ready"


func retry_mission() -> void:
	GameState.add_item("parcel", -1)
	mission_stage = 0
	time_remaining = 0.0
	mission_failed = false
	mission_completed = false
	_show("Task restarted. Collect the parcel from the marked pickup point.")


func get_save_data() -> Dictionary:
	return {
		"stage": mission_stage,
		"time_remaining": time_remaining,
		"failed": mission_failed,
		"completed": mission_completed,
		"reward": reward_amount,
		"time_limit": mission_time_limit
	}


func load_save_data(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	mission_stage = clampi(int(data.get("stage", 0)), 0, 2)
	time_remaining = maxf(0.0, float(data.get("time_remaining", 0.0)))
	mission_failed = bool(data.get("failed", false))
	mission_completed = bool(data.get("completed", false))
	reward_amount = maxi(0, int(data.get("reward", reward_amount)))
	mission_time_limit = maxf(30.0, float(data.get("time_limit", mission_time_limit)))


func _show(message: String) -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message(message)
