class_name KeysPanel
extends PanelContainer

## Панель клавиш управления: раскладка каждого игрока + пауза/рестарт.
## Данные берутся из фактических привязок InputMap. Панель полупрозрачная.

const FONT_SIZE: int = 12
const ROW_SEPARATION: int = 6
const SWATCH_SIZE: float = 10.0
const BACKGROUND_COLOR: Color = Color(0.06, 0.08, 0.07, 0.30)


func _ready() -> void:
	_apply_style()
	_build_rows()
	call_deferred(&"reset_size")


func _apply_style() -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = BACKGROUND_COLOR
	style.set_corner_radius_all(6)
	style.set_content_margin_all(6.0)
	add_theme_stylebox_override(&"panel", style)


func _build_rows() -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.name = &"Rows"
	root.add_theme_constant_override(&"separation", ROW_SEPARATION)
	add_child(root)
	for player in _collect_players():
		root.add_child(_build_player_row(player))
	root.add_child(_build_global_row())


func _collect_players() -> Array[Player]:
	var result: Array[Player] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		if node is Player:
			result.append(node as Player)
	result.sort_custom(func(a: Player, b: Player) -> bool: return a.player_index < b.player_index)
	return result


func _build_player_row(player: Player) -> HBoxContainer:
	var prefix: String = "p%d_" % player.player_index
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Player%d" % player.player_index
	row.add_theme_constant_override(&"separation", ROW_SEPARATION)
	row.add_child(_make_color_swatch(player.body_color))
	row.add_child(_make_label("P%d" % player.player_index, player.body_color))
	row.add_child(_make_label("Move: %s" % _movement_keys_text(prefix)))
	row.add_child(_make_label("A1: %s" % _action_keys_text(StringName(prefix + "action_1"))))
	row.add_child(_make_label("A2: %s" % _action_keys_text(StringName(prefix + "action_2"))))
	return row


func _build_global_row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = &"Global"
	row.add_theme_constant_override(&"separation", ROW_SEPARATION)
	row.add_child(_make_label("Пауза: %s" % _action_keys_text(&"game_pause"), Color(0.85, 0.9, 1.0, 0.95)))
	row.add_child(_make_label("Рестарт: %s" % _action_keys_text(&"game_restart"), Color(0.85, 0.9, 1.0, 0.95)))
	return row


func _movement_keys_text(prefix: String) -> String:
	var up: String = _action_keys_text(StringName(prefix + "move_up"))
	var left: String = _action_keys_text(StringName(prefix + "move_left"))
	var down: String = _action_keys_text(StringName(prefix + "move_down"))
	var right: String = _action_keys_text(StringName(prefix + "move_right"))
	return "%s / %s / %s / %s" % [up, left, down, right]


func _action_keys_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "?"
	var keys: PackedStringArray = PackedStringArray()
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key_text: String = _key_event_text(event as InputEventKey)
			if not key_text.is_empty() and not keys.has(key_text):
				keys.append(key_text)
	if keys.is_empty():
		return "?"
	return " / ".join(keys)


func _key_event_text(event: InputEventKey) -> String:
	if event.physical_keycode != KEY_NONE:
		return OS.get_keycode_string(event.physical_keycode)
	if event.keycode != KEY_NONE:
		return OS.get_keycode_string(event.keycode)
	return ""


func _make_label(text: String, color: Color = Color(1.0, 1.0, 1.0, 0.95)) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", FONT_SIZE)
	label.add_theme_color_override(&"font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _make_color_swatch(color: Color) -> ColorRect:
	var swatch: ColorRect = ColorRect.new()
	swatch.color = color
	swatch.custom_minimum_size = Vector2(SWATCH_SIZE, SWATCH_SIZE)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return swatch
