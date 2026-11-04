extends CanvasLayer

## Responsive prototype HUD with a Persian shop and an explicitly labelled test-ad flow.
signal rewarded_ad_requested

const CONFIG_PATH := "res://data/game_config.json"
const SAVE_PATH := "user://kalleh_save.cfg"

var _game: Node
var _score_label: Label
var _health_label: Label
var _coins_label: Label
var _notice: Label
var _ad_timer: Timer
var _store_dialog: AcceptDialog
var _config: Dictionary = {}
var _coins: int = 0

func _ready() -> void:
	_config = _load_config()
	_load_save()
	_build_hud()
	_game = get_node_or_null("../GameManager")
	if _game:
		if _game.has_signal("score_updated"):
			_game.score_updated.connect(_on_score_updated)
		if _game.has_signal("health_updated"):
			_game.health_updated.connect(_on_health_updated)
		if _game.has_signal("game_over"):
			_game.game_over.connect(_on_game_over)

func _load_config() -> Dictionary:
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null:
		return {}
	var value: Variant = JSON.parse_string(file.get_as_text())
	return value if value is Dictionary else {}

func _load_save() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		_coins = int(save.get_value("wallet", "coins", 0))

func _save() -> void:
	var save := ConfigFile.new()
	save.set_value("wallet", "coins", _coins)
	save.save(SAVE_PATH)

func _build_hud() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18
	top.offset_top = 18
	top.offset_right = -18
	top.offset_bottom = 76
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	top.add_child(row)
	_score_label = _new_label("امتیاز: ۰")
	_health_label = _new_label("جان: ۲")
	_coins_label = _new_label("")
	row.add_child(_score_label)
	row.add_child(_health_label)
	row.add_child(_coins_label)
	_update_coins()

	var actions := VBoxContainer.new()
	actions.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left = -228
	actions.offset_top = -148
	actions.offset_right = -20
	actions.offset_bottom = -18
	actions.add_theme_constant_override("separation", 10)
	root.add_child(actions)
	var shop_button := _new_button("فروشگاه")
	shop_button.pressed.connect(_open_store)
	actions.add_child(shop_button)
	var ad_button := _new_button("تماشای تبلیغ آزمایشی + سکه")
	ad_button.pressed.connect(_confirm_test_ad)
	actions.add_child(ad_button)

	_notice = _new_label("")
	_notice.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_notice.offset_left = 20
	_notice.offset_top = -58
	_notice.offset_right = -20
	_notice.offset_bottom = -20
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_notice)

	_store_dialog = AcceptDialog.new()
	_store_dialog.title = "فروشگاه شهر"
	_store_dialog.dialog_text = ""
	_store_dialog.get_ok_button().text = "بستن"
	add_child(_store_dialog)
	_ad_timer = Timer.new()
	_ad_timer.one_shot = true
	_ad_timer.timeout.connect(_finish_test_ad)
	add_child(_ad_timer)

func _new_label(copy: String) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_color_override("font_color", Color("#f4fbff"))
	label.add_theme_color_override("font_shadow_color", Color("#07111f"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_font_size_override("font_size", 20)
	label.layout_direction = Control.LAYOUT_DIRECTION_RTL
	return label

func _new_button(copy: String) -> Button:
	var button := Button.new()
	button.text = copy
	button.custom_minimum_size = Vector2(208, 48)
	button.add_theme_font_size_override("font_size", 18)
	button.focus_mode = Control.FOCUS_ALL
	button.layout_direction = Control.LAYOUT_DIRECTION_RTL
	return button

func _confirm_test_ad() -> void:
	var ad: Dictionary = _config.get("rewarded_ad", {})
	if not bool(ad.get("enabled", false)) or str(ad.get("mode", "prototype")) != "prototype":
		_show_notice("تبلیغ در حال حاضر در دسترس نیست.")
		return
	var confirmation := ConfirmationDialog.new()
	confirmation.title = "تبلیغ پاداش‌دار آزمایشی"
	confirmation.dialog_text = "این فقط یک شبیه‌سازی توسعه است، تبلیغ واقعی نیست. با ادامه، پس از چند ثانیه سکه آزمایشی می‌گیرید."
	confirmation.get_ok_button().text = "شروع آزمایش"
	confirmation.confirmed.connect(_start_test_ad)
	add_child(confirmation)
	confirmation.popup_centered()

func _start_test_ad() -> void:
	rewarded_ad_requested.emit()
	var ad: Dictionary = _config.get("rewarded_ad", {})
	_show_notice("تبلیغ آزمایشی در حال اجراست…")
	_ad_timer.start(maxf(1.0, float(ad.get("duration_seconds", 5))))

func _finish_test_ad() -> void:
	var ad: Dictionary = _config.get("rewarded_ad", {})
	_coins += int(ad.get("coin_reward", 25))
	_save()
	_update_coins()
	_show_notice("تبلیغ آزمایشی تمام شد؛ سکه آزمایشی اضافه شد.")

func _open_store() -> void:
	var items: Array = _config.get("store", [])
	var lines := PackedStringArray(["موجودی: %d سکه" % _coins, ""])
	for item_value in items:
		if not item_value is Dictionary:
			continue
		var item: Dictionary = item_value
		lines.append("%s — %d سکه\n%s" % [str(item.get("title", "کالا")), int(item.get("price", 0)), str(item.get("description", ""))])
	_store_dialog.dialog_text = "\n\n".join(lines)
	_store_dialog.get_ok_button().text = "بستن"
	_store_dialog.popup_centered(Vector2i(440, 300))

func purchase_item(item_id: String) -> bool:
	## Public hook for future card-based store buttons and live-ops offers.
	for item_value in _config.get("store", []):
		if not item_value is Dictionary:
			continue
		var item: Dictionary = item_value
		if str(item.get("id", "")) != item_id:
			continue
		var price := int(item.get("price", 0))
		if price > _coins:
			_show_notice("سکه کافی نیست.")
			return false
		_coins -= price
		if str(item.get("kind", "")) == "health" and _game:
			_game.health = int(_game.get("health")) + int(item.get("amount", 1))
			_game.health_updated.emit(_game.health)
		_save()
		_update_coins()
		_show_notice("خرید انجام شد: %s" % str(item.get("title", "کالا")))
		return true
	return false

func _update_coins() -> void:
	if is_instance_valid(_coins_label):
		_coins_label.text = "سکه: %d" % _coins

func _on_score_updated(value: int) -> void:
	_score_label.text = "امتیاز: %d" % value

func _on_health_updated(value: int) -> void:
	_health_label.text = "جان: %d" % value

func _on_game_over() -> void:
	_show_notice("بازی تمام شد — فروشگاه و مسیر را دوباره امتحان کن!")

func _show_notice(copy: String) -> void:
	_notice.text = copy
