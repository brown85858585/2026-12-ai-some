extends Node2D

## Корневой контроллер игры: постоянный корень (Players/UI/Camera),
## меняет локацию в узле World между forest.tscn и hub.tscn.
## Пауза (P), рестарт ({). Ноды World/Players — pausable, сам Main — всегда.

const ACTION_PAUSE: StringName = &"game_pause"
const ACTION_RESTART: StringName = &"game_restart"

@export_file("*.tscn") var initial_scene_path: String = "res://scenes/world/forest.tscn"
@export var initial_location: StringName = &"forest"
@export var initial_surface: StringName = &"grass"

@onready var p_world: Node2D = $World
@onready var p_pause_overlay: Control = $UI/PauseOverlay
@onready var p_camera: CameraController = $Camera


func _ready() -> void:
	_load_location(initial_scene_path, initial_location, initial_surface)
	p_pause_overlay.visible = get_tree().paused

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION_PAUSE):
		_set_input_handled()
		_toggle_pause()
	elif event.is_action_pressed(ACTION_RESTART):
		_set_input_handled()
		_restart()


func _set_input_handled() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()

func _toggle_pause() -> void:
	var paused: bool = not get_tree().paused
	get_tree().paused = paused
	p_pause_overlay.visible = paused
	MusicPlayer.set_dimmed(paused)


func _restart() -> void:
	get_tree().paused = false
	Inventory.reset()
	GameState.reset()
	MusicPlayer.set_dimmed(false)
	get_tree().reload_current_scene()


## Загружает локацию в узел World, размещает игроков и связывает объекты.
func _load_location(scene_path: String, location: StringName, surface: StringName) -> void:
	for child in p_world.get_children():
		p_world.remove_child(child)
		child.queue_free()
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("Не удалось загрузить локацию: %s" % scene_path)
		return
	var loc: Node2D = packed.instantiate() as Node2D
	p_world.add_child(loc)
	GameState.set_location(location, surface)
	MusicPlayer.dim_for(0.8)
	_place_players()
	_wire_bushes()
	_wire_portals()
	p_camera.snap_to_target()


func _place_players() -> void:
	var markers: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"spawn_points"):
		if node is Node2D:
			markers.append(node as Node2D)
	markers.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.name < b.name)
	if markers.is_empty():
		return
	var players: Array[Player] = _collect_players()
	for i in range(players.size()):
		var marker: Node2D = markers[i % markers.size()]
		players[i].global_position = marker.global_position
		players[i].linear_velocity = Vector2.ZERO
		players[i].rotation = 0.0


func _collect_players() -> Array[Player]:
	var result: Array[Player] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		if node is Player:
			result.append(node as Player)
	result.sort_custom(func(a: Player, b: Player) -> bool: return a.player_index < b.player_index)
	return result


func _wire_bushes() -> void:
	for node in get_tree().get_nodes_in_group(&"bushes"):
		if node is Bush:
			var bush: Bush = node as Bush
			if not bush.berries_harvested.is_connected(_on_berries_harvested):
				bush.berries_harvested.connect(_on_berries_harvested)


func _wire_portals() -> void:
	for node in get_tree().get_nodes_in_group(&"portals"):
		if node is Portal:
			var portal: Portal = node as Portal
			if not portal.transition_requested.is_connected(_on_transition):
				portal.transition_requested.connect(_on_transition)


func _on_transition(target_scene_path: String, target_location: StringName,
		target_surface: StringName, _spawn_group: StringName) -> void:
	_load_location(target_scene_path, target_location, target_surface)


func _on_berries_harvested(player: Player) -> void:
	Inventory.add_berry(player.player_index)
	player.show_pickup("+1")
