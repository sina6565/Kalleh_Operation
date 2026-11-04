extends Node3D

## Lightweight in-world 2D-style ad sign, rendered as a lit panel and animated label.
@export var width: float = 3.0
@export var height: float = 1.1
@export var animated: bool = true
@export var message: String = "KALLEH • پیشنهاد ویژه"
@export var sign_color: Color = Color("#35d9d2")

var _label: Label3D
var _panel: MeshInstance3D
var _elapsed := 0.0

func _ready() -> void:
	_panel = MeshInstance3D.new()
	_panel.name = "PanelMesh"
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	_panel.mesh = quad
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#102439")
	material.emission_enabled = true
	material.emission = Color("#102439")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_panel.material_override = material
	add_child(_panel)

	_label = Label3D.new()
	_label.name = "AdCopy"
	_label.text = message
	_label.font_size = 32
	_label.pixel_size = 0.006
	_label.modulate = sign_color
	_label.outline_size = 6
	_label.outline_modulate = Color("#081521")
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.position.z = 0.025
	_label.no_depth_test = true
	add_child(_label)
	set_process(animated)

func configure(copy: String, tint: Color = Color("#35d9d2")) -> void:
	message = copy
	sign_color = tint
	if is_instance_valid(_label):
		_label.text = message
		_label.modulate = sign_color

func set_texture(_texture: Texture2D) -> void:
	# Kept for compatibility with callers that provide a campaign image.
	# A future ad-provider can map campaign textures onto the panel material.
	pass

func _process(delta: float) -> void:
	if not is_instance_valid(_label):
		return
	_elapsed += delta
	_label.modulate = sign_color.lerp(Color.WHITE, 0.16 + 0.12 * sin(_elapsed * 2.4))
	_label.position.y = 0.035 * sin(_elapsed * 2.0)
