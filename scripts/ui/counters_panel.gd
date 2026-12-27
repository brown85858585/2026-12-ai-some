class_name CountersPanel
extends PanelContainer

## Панель счётчиков: ягоды каждого игрока + общий склад команды.
## Живёт отдельно от панели клавиш и подписывается на сигналы Inventory.

const FONT_SIZE: int = 13
const ROW_SEPARATION: int = 6
const SWATCH_SIZE: float = 10.0
const BACKGROUND_COLOR: Color = Color(0.08, 0.07, 0.05, 0.55)

var p_berry_labels: Dictionary[int, Label] = {}
var p_storage_label: Label


func _ready() -> void:
	_apply_style()
	_build_rows()
	call_deferred(&"reset_size")
	Inventory.berries_changed.connect(_on_berries_changed)
	Inventory.storage_changed.connect(_on_storage_changed)
	for player in _collect_players():
		_on_berries_changed(player.player_index, Inventory.get_berries(player.player_index))
	_on_storage_changed(Inventory.team_storage)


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
	p_storage_label = _make_label("Склад: 0", Color(1.0, 0.85, 0.5, 1.0))
	root.add_child(p_storage_label)


func _collect_players() -> Array[Player]:
	var result: Array[Player] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		if node is Player:
			result.append(node as Player)
	result.sort_custom(func(a: Player, b: Player) -> bool: return a.player_index < b.player_index)
	return result


func _build_player_row(player: Player) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Player%d" % player.player_index
	row.add_theme_constant_override(&"separation", ROW_SEPARATION)
	row.add_child(_make_color_swatch(player.body_color))
	row.add_child(_make_label("P%d" % player.player_index, player.body_color))
	var berry_label: Label = _make_label("Ягоды: 0", Color(1.0, 0.9, 0.6, 1.0))
	row.add_child(berry_label)
	p_berry_labels[player.player_index] = berry_label
	return row


func _on_berries_changed(player_index: int, count: int) -> void:
	if p_berry_labels.has(player_index):
		var label: Label = p_berry_labels[player_index]
		label.text = "Ягоды: %d" % count


func _on_storage_changed(total: int) -> void:
	if p_storage_label != null:
		p_storage_label.text = "Склад: %d" % total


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
