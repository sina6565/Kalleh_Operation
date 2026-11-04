extends Node3D

## Procedural, data-driven city dressing. All geometry is generated in-engine;
## no third-party art assets are bundled by this prototype.

var _config: Dictionary = {}

func _ready() -> void:
	_config = _load_config()
	_build_roadside()

func _load_config() -> Dictionary:
	var file := FileAccess.open("res://data/game_config.json", FileAccess.READ)
	if file == null:
		push_warning("Missing data/game_config.json; using city defaults.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}

func _build_roadside() -> void:
	var city: Dictionary = _config.get("city", {})
	var road_width: float = float(city.get("road_width", 8.0))
	var spacing: float = float(city.get("block_spacing", 12.0))
	var blocks: int = int(city.get("blocks_per_side", 5))
	var colors: Array = city.get("building_colors", ["#263B61", "#314B70"])
	var messages: Array = city.get("sign_messages", ["KALLEH • پیشنهاد ویژه"])

	_add_box("CityRoad", Vector3(road_width, 0.12, 120.0), Vector3(0, -0.08, -30), Color("#25334b"))
	for lane_x in [-1.0, 1.0]:
		_add_box("LaneMarker", Vector3(0.06, 0.015, 120.0), Vector3(lane_x, -0.005, -30), Color("#87d9e8"))

	for side in [-1.0, 1.0]:
		for index in range(blocks):
			var z: float = -9.0 - float(index) * spacing
			var palette_value: Variant = colors[index % colors.size()] if not colors.is_empty() else "#263B61"
			var building_color := Color.from_string(str(palette_value), Color("#263B61"))
			var height: float = 4.0 + float((index * 7) % 4)
			var x: float = side * (road_width * 0.5 + 3.2)
			_add_box("ShopBlock", Vector3(4.4, height, 7.0), Vector3(x, height * 0.5 - 0.08, z), building_color)
			_add_sign(Vector3(x - side * 0.25, 2.2, z - 3.56), str(messages[index % messages.size()]) if not messages.is_empty() else "KALLEH", side)

func _add_box(node_name: String, dimensions: Vector3, position: Vector3, tint: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	mesh_instance.material_override = material
	mesh_instance.position = position
	add_child(mesh_instance)

func _add_sign(position: Vector3, message: String, side: float) -> void:
	var sign := Node3D.new()
	sign.name = "Animated2DAdBoard"
	sign.set_script(load("res://scripts/Billboard.gd"))
	add_child(sign)
	sign.position = position
	sign.rotation.y = -side * PI * 0.5
	sign.call("configure", message, Color("#36d9d2"))
