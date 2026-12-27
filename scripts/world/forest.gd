class_name Forest
extends Node2D

## Процедурный лес: земля, невидимые границы, камни, кусты и враги.
## Размер мира кратен вьюпорту; сетка тайлов земли продлена (×ground_coverage_multiplier),
## а невидимые границы остаются на прежнем (базовом) размере.

const TILE_SIZE: Vector2i = Vector2i(64, 64)
const GROUND_TILE_SOURCE_ID: int = 0
const GROUND_TILE_ATLAS_COORDS: Vector2i = Vector2i.ZERO

@export_group("World size")
@export var viewport_coverage: Vector2 = Vector2(5.0, 5.0)
@export var ground_coverage_multiplier: float = 2.0
@export var wall_thickness: float = 100.0
@export var debug_show_bounds: bool = false

@export_group("Objects")
@export var stone_scene: PackedScene = preload("res://scenes/world/stone.tscn")
@export var bush_scene: PackedScene = preload("res://scenes/world/bush.tscn")
@export var enemy_scene: PackedScene = preload("res://scenes/world/enemy.tscn")
@export var ground_tile_texture: Texture2D = preload("res://assets/placeholders/ground_tile.svg")
@export_range(15, 18) var stone_count: int = 16
@export_range(10, 15) var bush_count: int = 12
@export_range(3, 5) var enemy_min_count: int = 3
@export_range(3, 5) var enemy_max_count: int = 5
@export var spawn_margin: float = 200.0
@export var min_object_spacing: float = 140.0
@export var enemy_spacing: float = 220.0
@export var center_clear_radius: float = 360.0
@export var spawn_attempts: int = 400
@export var random_seed: int = 20261227

var world_size: Vector2 = Vector2.ZERO

@onready var p_ground: TileMapLayer = $Ground
@onready var p_bounds: Node2D = $Bounds
@onready var p_bounds_debug: Node2D = $BoundsDebug
@onready var p_stones: Node2D = $Stones
@onready var p_bushes: Node2D = $Bushes
@onready var p_enemies: Node2D = $Enemies
@onready var p_spawn_points: Node2D = $SpawnPoints
@onready var p_portal: Portal = $PortalReturn

var p_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var p_occupied: Array[Vector2] = []


func _ready() -> void:
	world_size = get_viewport().get_visible_rect().size * viewport_coverage
	_build_ground()
	_build_bounds()
	_build_bounds_debug()
	_arrange()
	_spawn_objects()


func _build_ground() -> void:
	var tile_set: TileSet = TileSet.new()
	tile_set.tile_size = TILE_SIZE
	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = ground_tile_texture
	atlas.texture_region_size = TILE_SIZE
	atlas.create_tile(Vector2i.ZERO)
	tile_set.add_source(atlas, GROUND_TILE_SOURCE_ID)
	p_ground.tile_set = tile_set
	p_ground.clear()
	# Земля продлена: рисуем сетку в ground_coverage_multiplier раз больше базового мира,
	# центрируя её по центру мира (часть тайлов уходит за невидимые границы).
	var ground_size: Vector2 = world_size * ground_coverage_multiplier
	var origin: Vector2 = (world_size - ground_size) * 0.5
	var start_cell: Vector2i = Vector2i(
		floori(origin.x / float(TILE_SIZE.x)), floori(origin.y / float(TILE_SIZE.y)))
	var columns: int = int(ceil(ground_size.x / float(TILE_SIZE.x)))
	var rows: int = int(ceil(ground_size.y / float(TILE_SIZE.y)))
	for y in range(rows):
		for x in range(columns):
			p_ground.set_cell(start_cell + Vector2i(x, y), GROUND_TILE_SOURCE_ID, GROUND_TILE_ATLAS_COORDS)


func _build_bounds() -> void:
	for child in p_bounds.get_children():
		child.queue_free()
	var half_wall: float = wall_thickness * 0.5
	_add_wall(&"WallTop", Vector2(world_size.x * 0.5, -half_wall), Vector2(world_size.x + wall_thickness * 2.0, wall_thickness))
	_add_wall(&"WallBottom", Vector2(world_size.x * 0.5, world_size.y + half_wall), Vector2(world_size.x + wall_thickness * 2.0, wall_thickness))
	_add_wall(&"WallLeft", Vector2(-half_wall, world_size.y * 0.5), Vector2(wall_thickness, world_size.y))
	_add_wall(&"WallRight", Vector2(world_size.x + half_wall, world_size.y * 0.5), Vector2(wall_thickness, world_size.y))


func _add_wall(wall_name: StringName, wall_position: Vector2, wall_size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.name = wall_name
	body.position = wall_position
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = wall_size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = &"CollisionShape2D"
	collision.shape = shape
	body.add_child(collision)
	p_bounds.add_child(body)


func _build_bounds_debug() -> void:
	p_bounds_debug.visible = debug_show_bounds
	for child in p_bounds_debug.get_children():
		child.queue_free()
	if not debug_show_bounds:
		return
	var wall: float = wall_thickness
	_add_debug_wall(Rect2(-wall, -wall, world_size.x + wall * 2.0, wall))
	_add_debug_wall(Rect2(-wall, world_size.y, world_size.x + wall * 2.0, wall))
	_add_debug_wall(Rect2(-wall, 0.0, wall, world_size.y))
	_add_debug_wall(Rect2(world_size.x, 0.0, wall, world_size.y))


func _add_debug_wall(rect: Rect2) -> void:
	var polygon: Polygon2D = Polygon2D.new()
	polygon.color = Color(1.0, 0.25, 0.25, 0.35)
	polygon.polygon = PackedVector2Array([
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y),
	])
	p_bounds_debug.add_child(polygon)


## Ставит точку возврата и точки появления игроков рядом с центром мира.
func _arrange() -> void:
	var center: Vector2 = world_size * 0.5
	p_portal.position = center
	var spawn_offsets: Array[Vector2] = [
		Vector2(-170.0, 0.0), Vector2(0.0, 170.0),
		Vector2(170.0, 0.0), Vector2(0.0, -170.0),
	]
	var markers: Array[Node] = p_spawn_points.get_children()
	for i in range(markers.size()):
		var marker: Node2D = markers[i] as Node2D
		marker.position = center + spawn_offsets[i % spawn_offsets.size()]


func _spawn_objects() -> void:
	p_rng.seed = random_seed
	p_occupied.clear()
	for child in p_stones.get_children():
		child.queue_free()
	for child in p_bushes.get_children():
		child.queue_free()
	for child in p_enemies.get_children():
		child.queue_free()
	for i in range(stone_count):
		_spawn_object(stone_scene, p_stones, "Stone%d" % (i + 1), min_object_spacing)
	for i in range(bush_count):
		_spawn_object(bush_scene, p_bushes, "Bush%d" % (i + 1), min_object_spacing)
	var enemy_count: int = p_rng.randi_range(enemy_min_count, enemy_max_count)
	for i in range(enemy_count):
		_spawn_object(enemy_scene, p_enemies, "Enemy%d" % (i + 1), enemy_spacing)


func _spawn_object(scene: PackedScene, parent: Node2D, node_name: String, spacing: float) -> void:
	var spawn_position: Vector2 = _find_free_position(spacing)
	var instance: Node2D = scene.instantiate() as Node2D
	instance.name = node_name
	instance.position = spawn_position
	parent.add_child(instance)
	p_occupied.append(spawn_position)


func _find_free_position(spacing: float) -> Vector2:
	var min_x: float = spawn_margin
	var max_x: float = world_size.x - spawn_margin
	var min_y: float = spawn_margin
	var max_y: float = world_size.y - spawn_margin
	var world_center: Vector2 = world_size * 0.5
	var fallback: Vector2 = world_center
	var fallback_distance: float = -1.0
	for attempt in range(spawn_attempts):
		var candidate: Vector2 = Vector2(p_rng.randf_range(min_x, max_x), p_rng.randf_range(min_y, max_y))
		if candidate.distance_to(world_center) < center_clear_radius:
			continue
		var nearest: float = _nearest_distance(candidate)
		if nearest >= spacing:
			return candidate
		if nearest > fallback_distance:
			fallback_distance = nearest
			fallback = candidate
	return fallback


func _nearest_distance(point: Vector2) -> float:
	if p_occupied.is_empty():
		return INF
	var nearest: float = INF
	for occupied_point in p_occupied:
		nearest = minf(nearest, point.distance_to(occupied_point))
	return nearest
