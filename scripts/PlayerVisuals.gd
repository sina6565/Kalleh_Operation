extends Node3D

## Procedural penguin visuals: expressive silhouette, ice-cream prop and lightweight animation.
@onready var _player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var body: MeshInstance3D = $Body
@onready var left_wing: MeshInstance3D = $LeftWing
@onready var right_wing: MeshInstance3D = $RightWing
@onready var head: MeshInstance3D = $Head

var _time := 0.0
var _base_body_y := 0.9
var _base_head_y := 1.6
var _base_left_wing: Vector3
var _base_right_wing: Vector3
var _scoop: MeshInstance3D
var _cream_timer := 0.0

func _ready() -> void:
	_base_left_wing = left_wing.position
	_base_right_wing = right_wing.position
	_add_face()
	_add_feet()
	_add_ice_cream()
	_player.jumped.connect(_on_player_jumped)
	_player.landed.connect(_on_player_landed)
	_player.hit.connect(_on_player_hit)
	_player.collected.connect(_on_player_collected)

func _physics_process(delta: float) -> void:
	_time += delta
	if not _player.gameplay_active:
		return
	if _player.is_on_floor() and not _player.is_jumping:
		body.position.y = _base_body_y + 0.035 * sin(_time * 18.0)
		left_wing.rotation.z = 0.2 * sin(_time * 20.0)
		right_wing.rotation.z = -0.2 * sin(_time * 20.0)
		head.rotation.x = 0.04 * sin(_time * 6.0)
	else:
		body.position.y = lerpf(body.position.y, 1.05, 0.16)
		left_wing.rotation.z = lerpf(left_wing.rotation.z, -0.55, 0.2)
		right_wing.rotation.z = lerpf(right_wing.rotation.z, 0.55, 0.2)
	if _cream_timer > 0.0:
		_cream_timer -= delta
		if _cream_timer <= 0.0: _scoop.visible = false

func _add_face() -> void:
	_add_sphere("LeftEye", 0.075, Vector3(-0.15, 1.76, 0.31), Color.WHITE)
	_add_sphere("RightEye", 0.075, Vector3(0.15, 1.76, 0.31), Color.WHITE)
	_add_sphere("LeftPupil", 0.037, Vector3(-0.15, 1.76, 0.37), Color("#101722"))
	_add_sphere("RightPupil", 0.037, Vector3(0.15, 1.76, 0.37), Color("#101722"))
	_add_box("Beak", Vector3(0.2, 0.13, 0.24), Vector3(0, 1.58, 0.39), Color("#ffad3d"))

func _add_feet() -> void:
	_add_box("LeftFoot", Vector3(0.36, 0.12, 0.4), Vector3(-0.25, 0.12, 0.1), Color("#ffad3d"))
	_add_box("RightFoot", Vector3(0.36, 0.12, 0.4), Vector3(0.25, 0.12, 0.1), Color("#ffad3d"))

func _add_ice_cream() -> void:
	_add_box("PopsicleStick", Vector3(0.11, 0.38, 0.09), Vector3(0.7, 0.68, 0.15), Color("#d7a26e"))
	_scoop = _add_sphere("IceCreamScoop", 0.22, Vector3(0.75, 0.91, 0.2), Color("#f4dfbb"))
	_scoop.visible = false

func _on_player_jumped() -> void:
	left_wing.rotation.z = -0.65
	right_wing.rotation.z = 0.65

func _on_player_landed() -> void:
	body.position.y = 0.72

func _on_player_hit(_damage: int = 1) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(body, "rotation:z", 0.2, 0.08)
	tween.tween_property(head, "rotation:z", -0.18, 0.08)
	tween.chain().tween_property(body, "rotation:z", 0.0, 0.25)
	tween.parallel().tween_property(head, "rotation:z", 0.0, 0.25)

func _on_player_collected(_item: Node) -> void:
	_scoop.visible = true
	_cream_timer = 0.45
	var tween := create_tween()
	tween.tween_property(body, "scale:y", 1.12, 0.1)
	tween.tween_property(body, "scale:y", 1.0, 0.18)

func _add_box(node_name: String, dimensions: Vector3, position: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	mesh_instance.material_override = material
	mesh_instance.position = position
	add_child(mesh_instance)
	return mesh_instance

func _add_sphere(node_name: String, radius: float, position: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.5
	mesh_instance.material_override = material
	mesh_instance.position = position
	add_child(mesh_instance)
	return mesh_instance
