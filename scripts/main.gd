extends Node2D

## Main scene controller: pause (P) and restart ({) hotkeys, plus wiring
## between the world, the players and the UI.
## This node runs while the tree is paused; World and Players are pausable.

const ACTION_PAUSE: StringName = &"game_pause"
const ACTION_RESTART: StringName = &"game_restart"

@onready var p_forest: Forest = $World/Forest
@onready var p_inventory: Inventory = $Inventory
@onready var p_camera: CameraController = $Camera
@onready var p_controls_panel: ControlsPanel = $UI/ControlsPanel
@onready var p_pause_overlay: Control = $UI/PauseOverlay


func _ready() -> void:
	_center_players()
	p_camera.snap_to_target()
	_wire_bushes()
	p_inventory.berries_changed.connect(p_controls_panel.set_berry_count)
	p_pause_overlay.visible = get_tree().paused


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION_PAUSE):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(ACTION_RESTART):
		get_tree().paused = false
		get_tree().reload_current_scene()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	var paused: bool = not get_tree().paused
	get_tree().paused = paused
	p_pause_overlay.visible = paused


## Moves the players so they start around the center of the generated world.
func _center_players() -> void:
	var players: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		if node is Node2D:
			players.append(node as Node2D)
	if players.is_empty():
		return
	var average: Vector2 = Vector2.ZERO
	for player in players:
		average += player.position
	average /= float(players.size())
	var offset: Vector2 = p_forest.world_size * 0.5 - average
	for player in players:
		player.position += offset


func _wire_bushes() -> void:
	for node in get_tree().get_nodes_in_group(&"bushes"):
		if node is Bush:
			var bush: Bush = node as Bush
			bush.berries_harvested.connect(_on_berries_harvested)


func _on_berries_harvested(player: Player) -> void:
	p_inventory.add_berry(player.player_index)
	player.show_pickup("+1")