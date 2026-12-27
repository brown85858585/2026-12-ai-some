class_name CameraController
extends Camera2D

## Shared camera: follows the average position of all alive players and zooms 
## to keep everyone on screen. Zoom is clamped between min_zoom and max_zoom.

@export_group("Zoom")
@export var max_zoom: float = 2.0
@export var min_zoom: float = 0.15
@export var zoom_padding: float = 0.15
@export var min_spread: Vector2 = Vector2(260.0, 220.0)
@export var zoom_smoothing_speed: float = 4.0

@export_group("Position")
@export var follow_smoothing_speed: float = 6.0


func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = follow_smoothing_speed
	_update_camera(0.0, true)


func _process(delta: float) -> void:
	_update_camera(delta, false)


## Snaps position and zoom to the current target without smoothing.
func snap_to_target() -> void:
	_update_camera(0.0, true)


func _update_camera(delta: float, immediate: bool) -> void:
	var players: Array[Node2D] = _collect_alive_players()
	if players.is_empty():
		return
	var bounds: Rect2 = _players_bounds(players)
	var target_zoom: float = _calculate_target_zoom(bounds.size)
	global_position = bounds.get_center()
	if immediate:
		reset_smoothing()
		zoom = Vector2(target_zoom, target_zoom)
		return
	var zoom_weight: float = 1.0 - exp(-zoom_smoothing_speed * delta)
	zoom = zoom.lerp(Vector2(target_zoom, target_zoom), zoom_weight)


func _collect_alive_players() -> Array[Node2D]:
	var result: Array[Node2D] = []
	for node in get_tree().get_nodes_in_group(&"players"):
		if node is Player:
			var player: Player = node as Player
			if player.is_alive:
				result.append(player)
	return result


func _players_bounds(players: Array[Node2D]) -> Rect2:
	var first: Vector2 = players[0].global_position
	var min_point: Vector2 = first
	var max_point: Vector2 = first
	for i in range(1, players.size()):
		var point: Vector2 = players[i].global_position
		min_point = Vector2(minf(min_point.x, point.x), minf(min_point.y, point.y))
		max_point = Vector2(maxf(max_point.x, point.x), maxf(max_point.y, point.y))
	return Rect2(min_point, max_point - min_point)


func _calculate_target_zoom(spread: Vector2) -> float:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var padded_spread: Vector2 = Vector2(
		maxf(spread.x, min_spread.x) * (1.0 + zoom_padding),
		maxf(spread.y, min_spread.y) * (1.0 + zoom_padding)
	)
	var zoom_x: float = viewport_size.x / padded_spread.x
	var zoom_y: float = viewport_size.y / padded_spread.y
	return clampf(minf(zoom_x, zoom_y), min_zoom, max_zoom)
