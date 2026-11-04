extends Node3D

## Procedural opening cinematic; all props are generated with built-in Godot meshes.
const CONFIG_PATH := "res://data/game_config.json"

var _main: Node3D
var _player: CharacterBody3D
var _game_camera: Camera3D
var _cinematic_camera: Camera3D
var _captions: Label
var _running := false

func _ready() -> void:
	_main = get_parent() as Node3D
	_player = _main.get_node_or_null("Player") as CharacterBody3D
	_game_camera = _main.get_node_or_null("Camera3D") as Camera3D
	if _player == null or _game_camera == null:
		push_error("IntroSequence needs Player and Camera3D nodes in Main.")
		return
	_player.gameplay_active = false
	_player.position = Vector3(0, 0, -5)
	var game_manager := _main.get_node_or_null("GameManager")
	if game_manager: game_manager.is_game_running = false
	_game_camera.current = false
	_game_camera.set_process(false)
	_build_cinematic_environment()
	_build_subtitles()
	_running = true
	_play_intro()

func _build_cinematic_environment() -> void:
	_environment_root = Node3D.new()
	_environment_root.name = "IntroSet"
	_main.add_child(_environment_root)
	_add_box(_environment_root, "HotStreet", Vector3(24, 0.2, 42), Vector3(0, -0.15, -12), Color("#d78643"))
	for side in [-1.0, 1.0]:
		for index in range(4):
			var z := -19.0 + float(index) * 7.0
			var height := 4.0 + float((index + 1) % 3)
			_add_box(_environment_root, "SunbakedBuilding", Vector3(5, height, 5), Vector3(side * 8.0, height * 0.5, z), Color("#b85c45" if index % 2 == 0 else "#cf7945"))
			_add_box(_environment_root, "DarkWindow", Vector3(1.0, 1.4, 0.08), Vector3(side * 8.0, 1.9, z - 2.55), Color("#623d45"))
	_add_sphere(_environment_root, "OversizedSun", 2.2, Vector3(0, 10, -27), Color("#ffdb68"), true)
	_add_overheated_residents()
	_add_box(_environment_root, "KallehFactory", Vector3(13, 8, 3.2), Vector3(0, 4, -7.3), Color("#d9edf1"))
	_add_box(_environment_root, "FactoryRoof", Vector3(14, 0.6, 4), Vector3(0, 8.3, -7.3), Color("#68c9d1"))
	_add_box(_environment_root, "FactoryDoorLeft", Vector3(1.5, 3.6, 0.3), Vector3(-0.85, 1.8, -5.55), Color("#154e68"))
	_add_box(_environment_root, "FactoryDoorRight", Vector3(1.5, 3.6, 0.3), Vector3(0.85, 1.8, -5.55), Color("#154e68"))
	_add_box(_environment_root, "FactorySign", Vector3(4.5, 1, 0.18), Vector3(0, 6.7, -5.55), Color("#1599a7"))
	var sign_text := Label3D.new()
	sign_text.text = "KALLEH • بستنی"
	sign_text.font_size = 48
	sign_text.pixel_size = 0.009
	sign_text.modulate = Color.WHITE
	sign_text.position = Vector3(0, 6.7, -5.42)
	_environment_root.add_child(sign_text)
	_build_penguin_hero()

func _build_penguin_hero() -> void:
	var penguin := Node3D.new()
	penguin.name = "PenguinHero"
	penguin.position = Vector3(0, 0, -3.2)
	_environment_root.add_child(penguin)
	var body := _add_sphere(penguin, "Body", 0.68, Vector3(0, 0.95, 0), Color("#202b3d"))
	body.scale = Vector3(0.9, 1.2, 0.72)
	var belly := _add_sphere(penguin, "CreamBelly", 0.52, Vector3(0, 0.9, 0.43), Color("#f4f4ed"))
	belly.scale = Vector3(0.86, 1.0, 0.48)
	_add_sphere(penguin, "Head", 0.43, Vector3(0, 1.78, 0.1), Color("#202b3d"))
	_add_sphere(penguin, "LeftEye", 0.07, Vector3(-0.16, 1.82, 0.49), Color.WHITE)
	_add_sphere(penguin, "RightEye", 0.07, Vector3(0.16, 1.82, 0.49), Color.WHITE)
	_add_sphere(penguin, "LeftPupil", 0.035, Vector3(-0.16, 1.82, 0.55), Color("#18202b"))
	_add_sphere(penguin, "RightPupil", 0.035, Vector3(0.16, 1.82, 0.55), Color("#18202b"))
	var beak := _add_box(penguin, "Beak", Vector3(0.24, 0.13, 0.25), Vector3(0, 1.68, 0.53), Color("#ffad3d"))
	beak.rotation.x = -0.15
	var left_wing := _add_box(penguin, "LeftWing", Vector3(0.22, 0.65, 0.25), Vector3(-0.62, 0.95, 0), Color("#202b3d"))
	var right_wing := _add_box(penguin, "RightWing", Vector3(0.22, 0.65, 0.25), Vector3(0.62, 0.95, 0), Color("#202b3d"))
	left_wing.rotation.z = -0.18
	right_wing.rotation.z = 0.18
	_add_box(penguin, "LeftFoot", Vector3(0.38, 0.13, 0.42), Vector3(-0.28, 0.18, 0.12), Color("#ffad3d"))
	_add_box(penguin, "RightFoot", Vector3(0.38, 0.13, 0.42), Vector3(0.28, 0.18, 0.12), Color("#ffad3d"))
	var icecream_stick := _add_box(penguin, "IceCreamStick", Vector3(0.12, 0.45, 0.1), Vector3(0.7, 0.65, 0.25), Color("#d7a26e"))
	icecream_stick.rotation.z = -0.5
	var scoop := _add_sphere(penguin, "IceCream", 0.24, Vector3(0.78, 0.94, 0.3), Color("#f8e6c6"))
	scoop.scale = Vector3(1.0, 1.25, 0.8)
	var entrance_tween := create_tween()
	penguin.position.x = -3.2
	entrance_tween.tween_property(penguin, "position:x", 0.0, 1.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	entrance_tween.tween_property(penguin, "rotation:y", 0.08, 0.2)
	entrance_tween.tween_property(penguin, "rotation:y", 0.0, 0.2)
	var bob := create_tween().set_loops()
	bob.tween_property(penguin, "position:y", 0.08, 0.35)
	bob.tween_property(penguin, "position:y", 0.0, 0.35)

func _add_overheated_residents() -> void:
	for index in range(5):
		var x := -4.0 + float(index) * 2.0
		var z := -15.0 - float(index % 2) * 3.0
		var person := Node3D.new()
		person.name = "ExhaustedTownsperson"
		person.position = Vector3(x, 0, z)
		_environment_root.add_child(person)
		_add_sphere(person, "Head", 0.35, Vector3(0, 1.45, 0), Color("#f0aa78"))
		_add_box(person, "Body", Vector3(0.65, 1, 0.38), Vector3(0, 0.7, 0), Color("#7f6060"))
		var tween := create_tween().set_loops()
		tween.tween_property(person, "rotation:z", 0.08, 0.7)
		tween.tween_property(person, "rotation:z", -0.08, 0.7)

func _build_subtitles() -> void:
	var layer := CanvasLayer.new()
	layer.name = "IntroSubtitles"
	_main.add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.08
	panel.anchor_right = 0.92
	panel.anchor_top = 0.78
	panel.anchor_bottom = 0.94
	layer.add_child(panel)
	_captions = Label.new()
	_captions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_captions.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_captions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_captions.add_theme_font_size_override("font_size", 26)
	_captions.add_theme_color_override("font_color", Color("#f7fbff"))
	_captions.layout_direction = Control.LAYOUT_DIRECTION_RTL
	panel.add_child(_captions)
	var skip_button := Button.new()
	skip_button.text = "رد کردن معرفی"
	skip_button.anchor_left = 1.0
	skip_button.anchor_right = 1.0
	skip_button.offset_left = -180
	skip_button.offset_right = -24
	skip_button.offset_top = 24
	skip_button.offset_bottom = 72
	skip_button.pressed.connect(_skip_intro)
	layer.add_child(skip_button)

func _play_intro() -> void:
	var config := _load_config()
	var story: Dictionary = config.get("intro", {})
	var durations: Dictionary = story.get("durations", {})
	_cinematic_camera = Camera3D.new()
	_cinematic_camera.name = "IntroCamera"
	_cinematic_camera.current = true
	_cinematic_camera.fov = 52.0
	_main.add_child(_cinematic_camera)
	_cinematic_camera.global_position = Vector3(0, 6.2, 7.5)
	_cinematic_camera.look_at(Vector3(0, 2.4, -15), Vector3.UP)
	_captions.text = str(story.get("city_caption", "آفتاب سوزان شهر را از پا انداخته…"))
	await _wait(float(durations.get("city", 3.2)))
	if not _running: return
	_captions.text = str(story.get("factory_caption", "تنها امید شهر، کارخانه بستنی کاله است."))
	await _move_camera(Vector3(0, 4.3, 1.5), Vector3(0, 3.3, -7.0), float(durations.get("approach", 2.8)))
	if not _running: return
	_captions.text = str(story.get("door_caption", "درهای کارخانه باز می‌شوند…"))
	var door_left := _environment_root.get_node_or_null("FactoryDoorLeft")
	var door_right := _environment_root.get_node_or_null("FactoryDoorRight")
	if door_left and door_right:
		var doors := create_tween().set_parallel(true)
		doors.tween_property(door_left, "position:x", -2.0, 1.0)
		doors.tween_property(door_right, "position:x", 2.0, 1.0)
		await doors.finished
	if not _running: return
	_emit_cold_wave()
	_captions.text = str(story.get("wave_caption", "موج خنک‌کننده به شهر می‌رسد!"))
	await _wait(float(durations.get("cold_wave", 1.6)))
	if not _running: return
	_captions.text = str(story.get("hero_caption", "پنگوئن: بریم شهر رو نجات بدیم!"))
	await _wait(float(durations.get("hero", 2.2)))
	if not _running: return
	_captions.text = str(story.get("start_caption", ""))
	await _move_camera(Vector3(0, 4.0, 7.5), Vector3(0, 1.0, -2.0), float(durations.get("handoff", 1.7)))
	_finish_intro()

func _move_camera(destination: Vector3, target: Vector3, duration: float) -> void:
	var target_node := Node3D.new()
	_main.add_child(target_node)
	target_node.global_position = _cinematic_camera.global_position + -_cinematic_camera.global_basis.z * 10.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_cinematic_camera, "global_position", destination, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var target_tween := create_tween()
	target_tween.tween_property(target_node, "global_position", target, duration)
	while tween.is_running() and _running:
		if is_instance_valid(target_node): _cinematic_camera.look_at(target_node.global_position, Vector3.UP)
		await get_tree().process_frame
	if is_instance_valid(target_node): target_node.queue_free()

func _emit_cold_wave() -> void:
	var wave := _add_box(_environment_root, "CoolingWave", Vector3(10, 4.8, 0.3), Vector3(0, 2.4, -4.7), Color("#78e7f2"))
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.38, 0.88, 1.0, 0.38)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wave.material_override = material
	var tween := create_tween().set_parallel(true)
	tween.tween_property(wave, "position:z", 9.0, 1.7)
	tween.tween_property(wave, "scale", Vector3(1.5, 1.0, 1), 1.7)

func _finish_intro() -> void:
	if not _running and not _skipped: return
	_running = false
	if is_instance_valid(_cinematic_camera): _cinematic_camera.queue_free()
	if is_instance_valid(_environment_root): _environment_root.queue_free()
	var subtitles := _main.get_node_or_null("IntroSubtitles")
	if subtitles: subtitles.queue_free()
	_game_camera.current = true
	_game_camera.set_process(true)
	_game_camera.set_follow_target(_player)
	_player.position = Vector3(0, 0, 0)
	_player.gameplay_active = true
	var game_manager := _main.get_node_or_null("GameManager")
	if game_manager: game_manager.is_game_running = true

func _skip_intro() -> void:
	if not _running: return
	_running = false
	_skipped = true
	_finish_intro()

func _wait(seconds: float) -> void:
	await get_tree().create_timer(maxf(0.0, seconds)).timeout

func _load_config() -> Dictionary:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null: return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}

func _add_box(parent: Node, node_name: String, size: Vector3, position: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh_instance.material_override = material
	mesh_instance.position = position
	parent.add_child(mesh_instance)
	return mesh_instance

func _add_sphere(parent: Node, node_name: String, radius: float, position: Vector3, color: Color, emissive := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if emissive:
		material.emission_enabled = true
		material.emission = color
	mesh_instance.material_override = material
	mesh_instance.position = position
	parent.add_child(mesh_instance)
	return mesh_instance
