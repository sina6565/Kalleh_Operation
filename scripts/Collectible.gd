extends Area3D

@export var value: int = 1
@export var powerup_id: String = ""
@export var spin_speed: float = 2.8

var _time := 0.0
var _base_y := 0.9
var _mesh: MeshInstance3D

func _ready() -> void:
	monitoring = true
	monitorable = true
	if has_node("Collision"): $Collision.shape = SphereShape3D.new()
	body_entered.connect(_on_body_entered)
	_build_pickup_visual()
	_base_y = position.y

func _process(delta: float) -> void:
	_time += delta
	rotation.y += spin_speed * delta
	position.y = _base_y + 0.12 * sin(_time * 3.0)

func _build_pickup_visual() -> void:
	_mesh = MeshInstance3D.new()
	_mesh.name = "IceCreamPickup"
	var sphere := SphereMesh.new()
	sphere.radius = 0.34
	sphere.height = 0.68
	_mesh.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#f5dfb8") if powerup_id.is_empty() else Color("#62eaff")
	material.emission_enabled = true
	material.emission = material.albedo_color * 0.22
	_mesh.material_override = material
	add_child(_mesh)
	var stick := MeshInstance3D.new()
	stick.name = "WaferStick"
	var box := BoxMesh.new()
	box.size = Vector3(0.12, 0.35, 0.12)
	stick.mesh = box
	var stick_material := StandardMaterial3D.new()
	stick_material.albedo_color = Color("#c58a53")
	stick.material_override = stick_material
	stick.position.y = -0.37
	add_child(stick)

func _on_body_entered(body: Node3D) -> void:
	if body.has_method("_on_body_entered"):
		body._on_body_entered(self)

func collect(_player: Node) -> void:
	if powerup_id != "": add_to_group("powerup")
	queue_free()
