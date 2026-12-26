extends Node

signal health_updated(new_health: int)
signal score_updated(new_score: int)
signal game_over

var health: int = 2
var score: int = 0
var is_game_running: bool = true

func reset_game() -> void:
	health = 2
	score = 0
	is_game_running = true
	health_updated.emit(health)
	score_updated.emit(score)

func take_damage(amount: int = 1) -> void:
	if not is_game_running:
		return
	health = maxi(health - amount, 0)
	health_updated.emit(health)
	if health == 0:
		is_game_running = false
		game_over.emit()

func add_score(amount: int = 10) -> void:
	if not is_game_running:
		return
	score += maxi(amount, 0)
	score_updated.emit(score)
