extends Node

## Data-driven campaign state, collectible currency, runner spawning and stage transitions.
signal health_updated(new_health)
signal game_over
signal score_updated(new_score)
signal coins_updated(new_total)
signal stage_updated(stage_number, stage_name)
signal stage_complete(stage_number)
signal powerup_changed(powerup_name, seconds_left)

const CONFIG_PATH := "res://data/game_config.json"
const SAVE_PATH := "user://kalleh_save.cfg"

@export var player_scene: PackedScene
@export var obstacle_scene: PackedScene
@export var collectible_scene: PackedScene
@export var spawn_interval: float = 1.0
@export var spawn_distance: float = -30.0
@export var stage_length: float = 300.0
@export var coin_value: int = 1

var speed: float = 12.0
var gravity: float = 20.0
var health: int = 3
var is_game_running: bool = true
var score: int = 0
var coins: int = 0
var stage_number: int = 1
var active_powerup: String = ""
var powerup_seconds: float = 0.0

var _spawn_timer := 0.0
var _stage_start_z := 0.0
var _player: CharacterBody3D
var _rng := RandomNumberGenerator.new()
var _config: Dictionary = {}

func _ready() -> void:
	_rng.randomize()
	_config = _load_config()
	stage_length = float(_config.get("campaign", {}).get("stage_length", stage_length))
	_load_progress()
	var main := get_tree().current_scene
	_player = main.get_node_or_null("Player") as CharacterBody3D if main else null
	if _player:
		_stage_start_z = _player.global_position.z
		_player.collected.connect(_on_player_collected)
		_player.hit.connect(_on_player_hit)
	var stages: Array = _config.get("campaign", {}).get("stages", [])
	if stage_number > stages.size(): stage_number = 1
	_emit_stage_info()
	health_updated.emit(health)
	coins_updated.emit(coins)

func _process(delta: float) -> void:
	if not is_game_running: return
	if powerup_seconds > 0.0:
		powerup_seconds = maxf(0.0, powerup_seconds - delta)
		powerup_changed.emit(active_powerup, powerup_seconds)
		if powerup_seconds == 0.0: _clear_powerup()
	if not is_instance_valid(_player): return
	if _stage_start_z - _player.global_position.z >= stage_length:
		_complete_stage()
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = spawn_interval
		_spawn_random_entity()

func take_damage(amount: int = 1) -> void:
	if not is_game_running: return
	health = maxi(0, health - maxi(1, amount))
	health_updated.emit(health)
	if health <= 0: trigger_game_over()

func trigger_game_over() -> void:
	if not is_game_running: return
	is_game_running = false
	game_over.emit()

func add_score(amount: int) -> void:
	score = maxi(0, score + amount)
	score_updated.emit(score)

func add_coins(amount: int) -> void:
	coins = maxi(0, coins + amount)
	coins_updated.emit(coins)
	_save_progress()

func activate_powerup(powerup_id: String, duration: float = -1.0) -> bool:
	var definitions: Dictionary = _config.get("powerups", {})
	if not definitions.has(powerup_id): return false
	var definition: Dictionary = definitions[powerup_id]
	active_powerup = powerup_id
	powerup_seconds = duration if duration > 0.0 else float(definition.get("duration", 8.0))
	if powerup_id == "chill_burst":
		if is_instance_valid(_player): _player.forward_speed *= float(definition.get("speed_multiplier", 1.15))
	elif powerup_id == "shield":
		pass
	elif powerup_id == "style_dash":
		if is_instance_valid(_player): _player.perform_trick()
	powerup_changed.emit(active_powerup, powerup_seconds)
	return true

func consume_shield() -> bool:
	if active_powerup != "shield" or powerup_seconds <= 0.0: return false
	_clear_powerup()
	return true

func _clear_powerup() -> void:
	if active_powerup == "chill_burst" and is_instance_valid(_player):
		_player.forward_speed = float(_config.get("player", {}).get("forward_speed", 12.0))
	active_powerup = ""
	powerup_seconds = 0.0
	powerup_changed.emit("", 0.0)

func _on_player_collected(item: Node) -> void:
	if item.is_in_group("powerup"):
		activate_powerup(str(item.get("powerup_id")))
		return
	var amount := int(item.get("value")) if "value" in item else coin_value
	add_coins(amount)
	add_score(amount * 10)

func _on_player_hit(_damage: int) -> void:
	if consume_shield(): return
	take_damage(1)

func _spawn_random_entity() -> void:
	if not is_instance_valid(_player): return
	var lanes: Array = _config.get("lanes", [-2.0, 0.0, 2.0])
	if lanes.is_empty(): return
	var lane_x := float(lanes[_rng.randi_range(0, lanes.size() - 1)])
	var roll := _rng.randf()
	var collectible_chance := float(_config.get("campaign", {}).get("collectible_chance", 0.58))
	if roll < collectible_chance:
		_spawn_pickup(lane_x, false)
	elif roll < collectible_chance + 0.08:
		_spawn_pickup(lane_x, true)
	elif obstacle_scene:
		var obstacle := obstacle_scene.instantiate()
		get_tree().current_scene.add_child(obstacle)
		if obstacle is Node3D: obstacle.global_position = Vector3(lane_x, 0.5, _player.global_position.z + spawn_distance)

func _spawn_pickup(lane_x: float, is_powerup: bool) -> void:
	if collectible_scene == null: return
	var pickup := collectible_scene.instantiate()
	get_tree().current_scene.add_child(pickup)
	if pickup is Node3D: pickup.global_position = Vector3(lane_x, 0.9, _player.global_position.z + spawn_distance)
	if is_powerup:
		pickup.set("value", 0)
		pickup.set("powerup_id", "chill_burst")
		pickup.add_to_group("powerup")

func _complete_stage() -> void:
	if not is_game_running: return
	is_game_running = false
	stage_complete.emit(stage_number)
	var campaign: Dictionary = _config.get("campaign", {})
	var stages: Array = campaign.get("stages", [])
	var final_stage := stage_number >= stages.size()
	if final_stage:
		var finale := load("res://scenes/finale_scene.tscn") as PackedScene
		if finale: get_tree().change_scene_to_packed(finale)
		return
	var next_stage := stage_number + 1
	_unlock_stage(next_stage)
	var scene_path := str(stages[stage_number].get("scene", "res://scenes/main.tscn"))
	if ResourceLoader.exists(scene_path):
		get_tree().change_scene_to_file(scene_path)

func _unlock_stage(unlocked: int) -> void:
	var save := ConfigFile.new()
	save.load(SAVE_PATH)
	save.set_value("campaign", "unlocked_stage", maxi(unlocked, int(save.get_value("campaign", "unlocked_stage", 1))))
	save.set_value("wallet", "coins", coins)
	save.save(SAVE_PATH)

func _load_progress() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		coins = int(save.get_value("wallet", "coins", 0))
		stage_number = int(save.get_value("campaign", "selected_stage", 1))

func _save_progress() -> void:
	var save := ConfigFile.new()
	save.load(SAVE_PATH)
	save.set_value("wallet", "coins", coins)
	save.set_value("campaign", "selected_stage", stage_number)
	save.save(SAVE_PATH)

func _emit_stage_info() -> void:
	var stages: Array = _config.get("campaign", {}).get("stages", [])
	if stages.is_empty(): return
	var stage: Dictionary = stages[clampi(stage_number - 1, 0, stages.size() - 1)]
	stage_updated.emit(stage_number, str(stage.get("name", "مرحله %d" % stage_number)))

func _load_config() -> Dictionary:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null: return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}
