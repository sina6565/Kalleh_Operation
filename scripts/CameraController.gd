extends Camera3D

## Smooth runner camera. Can be paused while an intro camera is active.
@export var follow_target: NodePath = NodePath("../Player")
@export var follow_distance: float = 8.0
@export var height: float = 4.0
@export var smoothing: float = 6.0

var _target_node: Node3D
var _shake_amount: float = 0.0
var _shake_time: float = 0.0

func _ready() -> void:
	if not follow_target.is_empty(): _target_node = get_node_or_null(follow_target) as Node3D

func set_follow_target(target: Node3D) -> void:
	_target_node = target

func _process(delta: float) -> void:
	if not is_instance_valid(_target_node): return
	var player_pos := _target_node.global_position
	var desired := player_pos + Vector3(0, height, follow_distance)
	global_position = global_position.lerp(desired, clampf(smoothing * delta, 0.0, 1.0))
	look_at(player_pos + Vector3(0, 1.2, 0), Vector3.UP)
	if _shake_time > 0.0:
		_shake_time -= delta
		var amount := _shake_amount * _shake_time
		global_position += Vector3(randf_range(-amount, amount), randf_range(-amount, amount), 0)

func shake(amount: float, duration: float) -> void:
	_shake_amount = amount
	_shake_time = duration
