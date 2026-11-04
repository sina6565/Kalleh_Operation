extends Node3D

## Three-stage finale: rescue a frozen ice-cream character, use twin cooling tanks, refresh the city.
var _root: Node3D
var _camera: Camera3D
var _caption: Label
var _penguin: Node3D
var _rescued: Node3D
var _tanks: Array[MeshInstance3D] = []
var _is_playing := false

func _ready() -> void:
	_build_scene()
	_play_finale()

func _build_scene() -> void:
	_root = self
	_add_box("FinaleFloor", Vector3(24, 0.2, 34), Vector3(0, -0.15, 0), Color("#b9dbe8"))
	_add_box("FreezerBack", Vector3(11, 8, 0.8), Vector3(0, 4, -7), Color("#317e9a"))
	_add_box("FreezerTop", Vector3(12, 0.7, 3), Vector3(0, 8.2, -6.5), Color("#55c4d6"))
	_add_box("FreezerDoorLeft", Vector3(3.2, 5, 0.4), Vector3(-1.7, 2.8, -5.7), Color("#234d72"))
	_add_box("FreezerDoorRight", Vector3(3.2, 5, 0.4), Vector3(1.7, 2.8, -5.7), Color("#234d72"))
	var title := Label3D.new()
	title.text = "قفل نهایی • اتاق بستنی"
	title.font_size = 44
	title.pixel_size = 0.01
	title.position = Vector3(0, 7.1, -5.35)
	add_child(title)
	_penguin = _make_penguin(Vector3(0, 0, 2.5), true)
	_penguin.name = "RescuePenguin"
	_rescued = _make_icecream_character(Vector3(0, 0.1, -3.2))
	_rescued.name = "RescuedIceCreamFriend"
	_rescued.visible = false
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 5.2, 13)
	_camera.fov = 52
	add_child(_camera)
	_camera.look_at(Vector3(0, 3, -1), Vector3.UP)
	_camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -25, 0)
	light.light_energy = 1.2
	add_child(light)
	_build_subtitles()

func _make_penguin(at: Vector3, with_tanks: bool) -> Node3D:
	var mascot := Node3D.new()
	mascot.position = at
	add_child(mascot)
	var body := _add_sphere(mascot, "Body", 0.65, Vector3(0, 0.95, 0), Color("#202b3d"))
	body.scale = Vector3(0.9, 1.2, 0.75)
	var belly := _add_sphere(mascot, "Belly", 0.48, Vector3(0, 0.93, 0.42), Color("#f4f4ed"))
	belly.scale = Vector3(0.9, 1.05, 0.5)
	_add_sphere(mascot, "Head", 0.4, Vector3(0, 1.75, 0.1), Color("#202b3d"))
	_add_sphere(mascot, "EyeL", 0.07, Vector3(-0.15, 1.78, 0.46), Color.WHITE)
	_add_sphere(mascot, "EyeR", 0.07, Vector3(0.15, 1.78, 0.46), Color.WHITE)
	_add_box(mascot, "Beak", Vector3(0.22, 0.13, 0.2), Vector3(0, 1.65, 0.51), Color("#ffad3d"))
	_add_box(mascot, "WingL", Vector3(0.2, 0.62, 0.22), Vector3(-0.6, 0.95, 0), Color("#202b3d"))
	_add_box(mascot, "WingR", Vector3(0.2, 0.62, 0.22), Vector3(0.6, 0.95, 0), Color("#202b3d"))
	_add_box(mascot, "FootL", Vector3(0.35, 0.12, 0.4), Vector3(-0.25, 0.12, 0.1), Color("#ffad3d"))
	_add_box(mascot, "FootR", Vector3(0.35, 0.12, 0.4), Vector3(0.25, 0.12, 0.1), Color("#ffad3d"))
	if with_tanks:
		for side in [-1.0, 1.0]:
			var tank := _add_sphere(mascot, "CoolingTank", 0.25, Vector3(side * 0.48, 1.0, -0.44), Color("#38c8e8"))
			tank.scale = Vector3(0.8, 1.35, 0.8)
			_tanks.append(tank)
			_add_box(mascot, "TankHarness", Vector3(0.08, 0.75, 0.12), Vector3(side * 0.38, 1.05, -0.25), Color("#8beaff"))
	return mascot

func _make_icecream_character(at: Vector3) -> Node3D:
	var friend := Node3D.new()
	friend.position = at
	add_child(friend)
	var cone := _add_sphere(friend, "IceCreamBody", 0.62, Vector3(0, 0.9, 0), Color("#fff0d3"))
	cone.scale = Vector3(0.85, 1.15, 0.75)
	_add_sphere(friend, "StrawberryScoop", 0.5, Vector3(0, 1.7, 0), Color("#ff9b9b"))
	_add_sphere(friend, "FriendEyeL", 0.06, Vector3(-0.14, 1.78, 0.42), Color("#342b43"))
	_add_sphere(friend, "FriendEyeR", 0.06, Vector3(0.14, 1.78, 0.42), Color("#342b43"))
	_add_box(friend, "FriendArmL", Vector3(0.2, 0.5, 0.2), Vector3(-0.55, 0.9, 0), Color("#fff0d3"))
	_add_box(friend, "FriendArmR", Vector3(0.2, 0.5, 0.2), Vector3(0.55, 0.9, 0), Color("#fff0d3"))
	return friend

func _build_subtitles() -> void:
	var layer := CanvasLayer.new()
	layer.name = "FinaleUI"
	add_child(layer)
	_caption = Label.new()
	_caption.anchor_left = 0.08
	_caption.anchor_right = 0.92
	_caption.anchor_top = 0.78
	_caption.anchor_bottom = 0.95
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_caption.add_theme_font_size_override("font_size", 26)
	_caption.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(_caption)

func _play_finale() -> void:
	_is_playing = true
	_caption.text = "پنگوئن با دو مخزن خنک‌کننده به قفل یخچال نزدیک می‌شود…"
	await _camera_move(Vector3(0, 4.7, 8), Vector3(0, 3.5, -4.5), 2.0)
	if not _is_playing: return
	_caption.text = "قفل یخچال را بشکن!"
	var left := get_node("FreezerDoorLeft")
	var right := get_node("FreezerDoorRight")
	var door_tween := create_tween().set_parallel(true)
	door_tween.tween_property(left, "position:x", -5.5, 0.8)
	door_tween.tween_property(right, "position:x", 5.5, 0.8)
	await door_tween.finished
	if not _is_playing: return
	_rescued.visible = true
	var rescue_tween := create_tween()
	rescue_tween.tween_property(_rescued, "position:z", -0.2, 1.2)
	rescue_tween.parallel().tween_property(_rescued, "position:y", 0.25, 0.6)
	rescue_tween.tween_property(_rescued, "position:y", 0.1, 0.5)
	await rescue_tween.finished
	if not _is_playing: return
	_caption.text = "شخصیت بستنی نجات پیدا کرد!"
	await get_tree().create_timer(1.5).timeout
	_caption.text = "پنگوئن مخزن‌ها را فعال می‌کند و خنکی را به شهر می‌فرستد!"
	for tank in _tanks:
		var pulse := create_tween().set_loops(3)
		pulse.tween_property(tank, "scale", Vector3(1.15, 1.5, 1.15), 0.22)
		pulse.tween_property(tank, "scale", Vector3(0.8, 1.35, 0.8), 0.22)
	_emit_cool_air()
	await get_tree().create_timer(2.2).timeout
	if not _is_playing: return
	_caption.text = "شهر خنک شد؛ دو مرحلهٔ دیگر برای نجات شهر در راه است!"
	await get_tree().create_timer(2.0).timeout
	_caption.text = "پایان مرحلهٔ اول • ادامهٔ داستان در به‌روزرسانی بعدی"
	_is_playing = false

func _camera_move(destination: Vector3, look_target: Vector3, duration: float) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_camera, "position", destination, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var elapsed := 0.0
	while elapsed < duration and _is_playing:
		_camera.look_at(look_target, Vector3.UP)
		await get_tree().process_frame
		elapsed += get_process_delta_time()

func _emit_cool_air() -> void:
	var particles := GPUParticles3D.new()
	particles.name = "CityCoolingBurst"
	particles.amount = 140
	particles.lifetime = 2.2
	particles.position = _penguin.position + Vector3(0, 1.5, -0.4)
	var particle_material := ParticleProcessMaterial.new()
	particle_material.direction = Vector3(0, 0, -1)
	particle_material.spread = 36.0
	particle_material.initial_velocity_min = 3.5
	particle_material.initial_velocity_max = 7.0
	particle_material.gravity = Vector3.ZERO
	particle_material.scale_min = 0.08
	particle_material.scale_max = 0.22
	particle_material.color = Color("#a4f3ff")
	particles.process_material = particle_material
	var draw := SphereMesh.new()
	draw.radius = 0.12
	draw.height = 0.24
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("#a4f3ff")
	material.emission_enabled = true
	material.emission = Color("#52c9ff")
	draw.material = material
	particles.draw_pass_1 = draw
	add_child(particles)
	particles.emitting = true

func _add_box(node_name: String, size: Vector3, at: Vector3, tint: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.55
	mesh_instance.material_override = material
	mesh_instance.position = at
	add_child(mesh_instance)
	return mesh_instance

func _add_sphere(parent: Node3D, node_name: String, radius: float, at: Vector3, tint: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.55
	mesh_instance.material_override = material
	mesh_instance.position = at
	parent.add_child(mesh_instance)
	return mesh_instance
