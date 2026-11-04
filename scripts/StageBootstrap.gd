extends Node3D

## Small data-driven stage wrapper for campaign stage scenes.
@export_range(1, 3) var stage_number: int = 1

func _ready() -> void:
	if has_node("../Player"):
		get_node("../Player").set("gameplay_active", true)
	if is_instance_valid(GameManager):
		GameManager.stage_number = stage_number
		GameManager.is_game_running = true
		GameManager.call("_emit_stage_info")
