extends CharacterBody3D

## Three-lane runner controller compatible with Godot 4.x.
signal collected(what)
signal hit(damage)
signal landed()
signal jumped()

@export var lane_positions: PackedFloat32Array = PackedFloat32Array([-2.0, 0.0, 2.0])
@export var forward_speed: float = 12.0
@export var lane_change_speed: float = 10.0
@export var jump_speed: float = 8.5
@export var gravity: float = 20.0

var current_lane: int = 1
var is_jumping: bool = false
var gameplay_active: bool = false

@onready var anim: AnimationPlayer = get_node_or_null("AnimationPlayer") as AnimationPlayer

func _ready() -> void:
	current_lane = clampi(current_lane, 0, maxi(0, lane_positions.size() - 1))
	velocity = Vector3.ZERO

func _physics_process(delta: float) -> void:
	if not gameplay_active:
		velocity = Vector3.ZERO
		return
	if lane_positions.is_empty(): return
	velocity.z = -forward_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif is_jumping:
		is_jumping = false
		landed.emit()
		if anim and anim.has_animation("land"): anim.play("land")
	var target_x := lane_positions[current_lane]
	velocity.x = (target_x - global_position.x) * lane_change_speed
	move_and_slide()
	if is_on_floor() and not is_jumping and anim and anim.has_animation("run") and not anim.is_playing(): anim.play("run")

func change_lane(direction: int) -> void:
	if lane_positions.is_empty(): return
	var new_lane := clampi(current_lane + direction, 0, lane_positions.size() - 1)
	if new_lane == current_lane: return
	current_lane = new_lane
	if anim and anim.has_animation("turn"): anim.play("turn")

func jump() -> void:
	if not gameplay_active or not is_on_floor(): return
	is_jumping = true
	velocity.y = jump_speed
	jumped.emit()
	if anim and anim.has_animation("jump"): anim.play("jump")

func _input(event: InputEvent) -> void:
	if not gameplay_active: return
	if event.is_action_pressed("ui_left"):
		change_lane(-1)
	elif event.is_action_pressed("ui_right"):
		change_lane(1)
	elif event.is_action_pressed("ui_accept"):
		jump()

func _on_body_entered(body: Node) -> void:
	if body.has_method("collect"):
		body.collect(self)
		collected.emit(body)
	elif body.has_method("hit_player"):
		body.hit_player(self)
		hit.emit(1)
