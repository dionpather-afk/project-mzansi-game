extends Area3D

## Interactable marker for a mission objective.

@export var target_id: String = "pickup"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func interact() -> void:
	var manager := get_tree().get_first_node_in_group("mission_manager")
	if manager and manager.has_method("handle_target"):
		manager.handle_target(self)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		add_to_group("nearby_mission_target")


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and is_in_group("nearby_mission_target"):
		remove_from_group("nearby_mission_target")
