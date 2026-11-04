extends CharacterBody3D

## Three-lane runner with swipe/keyboard controls, jump, slide and stylized trick action.
signal collected(what)
signal hit(damage)
signal landed()
signal jumped()
signal slid()
signal trick_performed(trick_name)

@export var lane_positions: PackedFloat32Array = PackedFloat32Array([-2.0, 0.0, 2.0])
@export var forward_speed: float = 12.0
@export var lane_change_speed: float = 10.0
@export var jump_speed: float = 8.5
@export var gravity: float = 20.0
@export var slide_duration: float = 0.8
@export var trick_cooldown: float = 5.0

var current_lane: int = 1
var is_jumping := false
var is_sliding := false
var gameplay_active := false
var _slide_left := 0.0
var _trick_left := 0.0
var _touch_start := Vector2.ZERO
var _touch_active := false
var _capsule: CapsuleShape3D
var _normal_capsule_height := 1.2

@onready var anim: AnimationPlayer = get_node_or_null("AnimationPlayer") as AnimationPlayer
@onready var collision: CollisionShape3D = get_node_or_null("Collision") as CollisionShape3D

func _ready() -> void:
	current_lane = clampi(current_lane, 0, maxi(0, lane_positions.size() - 1))
	velocity = Vector3.ZERO
	if collision and collision.shape is CapsuleShape3D:
		_capsule = collision.shape.duplicate() as CapsuleShape3D
		collision.shape = _capsule
		_normal_capsule_height = _capsule.height

func _physics_process(delta: float) -> void:
	if not gameplay_active:
		velocity = Vector3.ZERO
		return
	_trick_left = maxf(0.0, _trick_left - delta)
	if is_sliding:
		_slide_left -= delta
		if _slide_left <= 0.0: _end_slide()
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
	if not gameplay_active or lane_positions.is_empty(): return
	var new_lane := clampi(current_lane + direction, 0, lane_positions.size() - 1)
	if new_lane == current_lane: return
	current_lane = new_lane
	if anim and anim.has_animation("turn"): anim.play("turn")

func jump() -> void:
	if not gameplay_active or not is_on_floor() or is_sliding: return
	is_jumping = true
	velocity.y = jump_speed
	jumped.emit()
	if anim and anim.has_animation("jump"): anim.play("jump")

func slide() -> void:
	if not gameplay_active or not is_on_floor() or is_sliding: return
	is_sliding = true
	_slide_left = slide_duration
	if _capsule: _capsule.height = _normal_capsule_height * 0.48
	if anim and anim.has_animation("slide"): anim.play("slide")
	slid.emit()

func _end_slide() -> void:
	is_sliding = false
	if _capsule: _capsule.height = _normal_capsule_height

func perform_trick() -> void:
	if not gameplay_active or _trick_left > 0.0: return
	_trick_left = trick_cooldown
	trick_performed.emit("spin")
	var visual := get_node_or_null("Mesh")
	if visual:
		var tween := create_tween()
		tween.tween_property(visual, "rotation:y", visual.rotation.y + TAU, 0.55).set_trans(Tween.TRANS_BACK)
	if is_instance_valid(GameManager): GameManager.add_score(50)

func _input(event: InputEvent) -> void:
	if not gameplay_active: return
	if event.is_action_pressed("ui_left"):
		change_lane(-1)
	elif event.is_action_pressed("ui_right"):
		change_lane(1)
	elif event.is_action_pressed("ui_accept"):
		jump()
	elif event.is_action_pressed("ui_down"):
		slide()
	elif event.is_action_pressed("ui_select"):
		perform_trick()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_touch_start = event.position
			_touch_active = true
		elif _touch_active:
			_touch_active = false
			_handle_swipe(event.position - _touch_start)

func _handle_swipe(delta: Vector2) -> void:
	if delta.length() < 45.0: return
	if absf(delta.x) > absf(delta.y):
		change_lane(-1 if delta.x < 0 else 1)
	elif delta.y < 0:
		jump()
	else:
		slide()

func _on_body_entered(body: Node) -> void:
	if body.has_method("collect"):
		body.collect(self)
		collected.emit(body)
	elif body.has_method("hit_player"):
		body.hit_player(self)
		hit.emit(1)

func take_damage() -> void:
	if is_instance_valid(GameManager): GameManager.take_damage()
