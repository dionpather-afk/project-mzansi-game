extends Node3D

## Main-scene startup and lightweight player diagnostics.

@onready var player: CharacterBody3D = $Player
@onready var status_label: Label = $CanvasLayer/StatusLabel


func _ready() -> void:
	print("Project Mzansi: Sprint 2 player movement prototype loaded.")
	print("Controls: WASD move, Shift run, Space jump, mouse look, Esc release/capture mouse.")


func _process(_delta: float) -> void:
	var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var floor_state := "Grounded" if player.is_on_floor() else "Airborne"
	status_label.text = (
		"PROJECT MZANSI  |  SPRINT 2\n"
		+ "WASD Move   Shift Run   Space Jump\n"
		+ "Mouse Look   Esc Release/Capture Mouse\n"
		+ "Speed: %.1f m/s   State: %s" % [horizontal_speed, floor_state]
	)
