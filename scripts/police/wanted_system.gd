extends Node

## Fictional six-level wanted, pursuit, search and lingering-heat framework.
## This is gameplay logic only; it does not model real police procedures.

signal wanted_state_changed(stars: int, phase: String)
signal wanted_message(message: String)
signal evidence_recorded(evidence_id: String, description: String)

enum Phase {
	CLEAR,
	REPORTED,
	PURSUIT,
	SEARCH,
	COOLDOWN
}

const MAX_STARS := 6
const SEARCH_DURATION_BY_LEVEL := {
	1: 8.0,
	2: 12.0,
	3: 16.0,
	4: 22.0,
	5: 28.0,
	6: 35.0
}

var wanted_stars: int = 0
var phase: int = Phase.CLEAR
var current_character_id: String = "durban_lead"
var incident_reason: String = ""
var search_time_remaining: float = 0.0
var evidence_by_character: Dictionary = {}
var heat_by_character: Dictionary = {}
var last_known_area: String = "Durban CBD"
var pursuit_unit_count: int = 0


func _ready() -> void:
	CharacterRoster.active_character_changed.connect(_on_active_character_changed)
	_sync_character_lock()


func _process(delta: float) -> void:
	if phase == Phase.SEARCH:
		search_time_remaining = maxf(0.0, search_time_remaining - delta)
		if search_time_remaining <= 0.0:
			_finish_search()


func report_incident(stars: int, reason: String, evidence_id: String = "", evidence_description: String = "") -> void:
	var new_stars := clampi(stars, 1, MAX_STARS)
	wanted_stars = maxi(wanted_stars, new_stars)
	incident_reason = reason
	phase = Phase.REPORTED
	search_time_remaining = 0.0
	pursuit_unit_count = _response_units_for_level(wanted_stars)
	if not evidence_id.is_empty():
		record_evidence(evidence_id, evidence_description)
	heat_by_character[current_character_id] = maxi(int(heat_by_character.get(current_character_id, 0)), wanted_stars)
	_sync_character_lock()
	wanted_message.emit("Wanted level: %d star%s" % [wanted_stars, "" if wanted_stars == 1 else "s"])
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func start_pursuit() -> void:
	if wanted_stars <= 0:
		return
	phase = Phase.PURSUIT
	pursuit_unit_count = _response_units_for_level(wanted_stars)
	_sync_character_lock()
	wanted_message.emit("Police pursuit active.")
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func lose_direct_contact(area_name: String = "") -> void:
	if wanted_stars <= 0 or phase != Phase.PURSUIT:
		return
	if not area_name.is_empty():
		last_known_area = area_name
	phase = Phase.SEARCH
	search_time_remaining = float(SEARCH_DURATION_BY_LEVEL.get(wanted_stars, 12.0))
	_sync_character_lock()
	wanted_message.emit("You have broken direct contact. The search is still active.")
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func renew_pursuit() -> void:
	if wanted_stars <= 0 or phase != Phase.SEARCH:
		return
	phase = Phase.PURSUIT
	search_time_remaining = 0.0
	_sync_character_lock()
	wanted_message.emit("Police have reacquired the trail.")
	wanted_state_changed.emit(wanted_stars, get_phase_name())



func resolve_arrest(fine_amount: int = 200) -> void:
	if wanted_stars <= 0:
		return
	var fine := maxi(0, fine_amount)
	GameState.money = maxi(0, GameState.money - fine)
	wanted_stars = 0
	phase = Phase.CLEAR
	incident_reason = ""
	search_time_remaining = 0.0
	pursuit_unit_count = 0
	_sync_character_lock()
	wanted_message.emit("Arrested and released in this prototype. R%d fine applied." % fine)
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func resolve_incident() -> void:
	wanted_stars = 0
	phase = Phase.CLEAR
	incident_reason = ""
	search_time_remaining = 0.0
	pursuit_unit_count = 0
	_sync_character_lock()
	wanted_message.emit("Wanted status resolved.")
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func record_evidence(evidence_id: String, description: String) -> void:
	if evidence_id.is_empty():
		return
	var records: Array = evidence_by_character.get(current_character_id, [])
	var found := false
	for record: Variant in records:
		if record is Dictionary and str(record.get("id", "")) == evidence_id:
			found = true
			break
	if not found:
		records.append({"id": evidence_id, "description": description})
	evidence_by_character[current_character_id] = records
	evidence_recorded.emit(evidence_id, description)


func get_evidence_for_character(character_id: String) -> Array:
	var records: Variant = evidence_by_character.get(character_id, [])
	return records.duplicate(true) if records is Array else []


func get_heat_for_character(character_id: String) -> int:
	return int(heat_by_character.get(character_id, 0))


func get_phase_name() -> String:
	match phase:
		Phase.REPORTED:
			return "Reported"
		Phase.PURSUIT:
			return "Pursuit"
		Phase.SEARCH:
			return "Search"
		Phase.COOLDOWN:
			return "Cooldown"
		_:
			return "Clear"


func get_hud_text() -> String:
	if wanted_stars <= 0:
		var heat := get_heat_for_character(current_character_id)
		return "WANTED: CLEAR%s" % ("  |  HEAT: %d" % heat if heat > 0 else "")
	var stars := "★".repeat(wanted_stars) + "☆".repeat(MAX_STARS - wanted_stars)
	if phase == Phase.SEARCH:
		return "WANTED: %s  SEARCH %.0fs" % [stars, search_time_remaining]
	return "WANTED: %s  %s" % [stars, get_phase_name().to_upper()]


func get_save_data() -> Dictionary:
	return {
		"wanted_stars": wanted_stars,
		"phase": int(phase),
		"current_character_id": current_character_id,
		"incident_reason": incident_reason,
		"search_time_remaining": search_time_remaining,
		"evidence_by_character": evidence_by_character.duplicate(true),
		"heat_by_character": heat_by_character.duplicate(true),
		"last_known_area": last_known_area
	}


func load_save_data(data: Dictionary) -> void:
	wanted_stars = clampi(int(data.get("wanted_stars", 0)), 0, MAX_STARS)
	phase = clampi(int(data.get("phase", Phase.CLEAR)), Phase.CLEAR, Phase.COOLDOWN)
	current_character_id = str(data.get("current_character_id", CharacterRoster.active_character_id))
	incident_reason = str(data.get("incident_reason", ""))
	search_time_remaining = maxf(0.0, float(data.get("search_time_remaining", 0.0)))
	var evidence: Variant = data.get("evidence_by_character", {})
	evidence_by_character = evidence.duplicate(true) if evidence is Dictionary else {}
	var heat: Variant = data.get("heat_by_character", {})
	heat_by_character = heat.duplicate(true) if heat is Dictionary else {}
	last_known_area = str(data.get("last_known_area", "Durban CBD"))
	pursuit_unit_count = _response_units_for_level(wanted_stars) if phase == Phase.PURSUIT else 0
	_sync_character_lock()
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func _finish_search() -> void:
	phase = Phase.CLEAR
	wanted_stars = 0
	pursuit_unit_count = 0
	incident_reason = ""
	_sync_character_lock()
	wanted_message.emit("Immediate search ended. Recorded evidence and lingering heat remain.")
	wanted_state_changed.emit(wanted_stars, get_phase_name())


func _sync_character_lock() -> void:
	var pursuit_active := phase == Phase.PURSUIT
	var unresolved := wanted_stars > 0
	CharacterRoster.set_police_state(pursuit_active, unresolved)


func _on_active_character_changed(character_id: String) -> void:
	current_character_id = character_id
	_sync_character_lock()


func _response_units_for_level(level: int) -> int:
	match level:
		1:
			return 1
		2:
			return 2
		3:
			return 3
		4:
			return 4
		5:
			return 5
		6:
			return 6
		_:
			return 0


func check_identification(character_id: String, evidence_id: String, renewed_stars: int = 1) -> bool:
	if character_id != CharacterRoster.active_character_id:
		return false
	if get_heat_for_character(character_id) <= 0:
		return false
	var records := get_evidence_for_character(character_id)
	for record: Variant in records:
		if record is Dictionary and str(record.get("id", "")) == evidence_id:
			current_character_id = character_id
			report_incident(renewed_stars, "Recognised through previously recorded evidence", evidence_id, str(record.get("description", "")))
			start_pursuit()
			return true
	return false
