class_name Hub
extends Node2D

## Локация «Хаб»: ровная площадка со стенами, костёр, ящики-склад и портал в лес.
## Объекты расставляются в рантайме относительно центра мира.

const TILE_SIZE: Vector2i = Vector2i(64, 64)
const GROUND_TILE_SOURCE_ID: int = 0
const GROUND_TILE_ATLAS_COORDS: Vector2i = Vector2i.ZERO

@export_group("World size")
@export var viewport_coverage: Vector2 = Vector2(1.7, 1.5)
@export var min_size: Vector2 = Vector2(1600.0, 1200.0)
@export var wall_thickness: float = 100.0

@export_group("Objects")
@export var ground_tile_texture: Texture2D = preload("res://assets/placeholders/hub_ground.svg")

var world_size: Vector2 = Vector2.ZERO

@onready var p_ground: TileMapLayer = $Ground
@onready var p_bounds: Node2D = $Bounds
@onready var p_spawn_points: Node2D = $SpawnPoints
@onready var p_campfire: Node2D = $Campfire
@onready var p_crates: Node2D = $Crates
@onready var p_portal: Portal = $PortalToForest


func _ready() -> void:
	var coverage: Vector2 = get_viewport().get_visible_rect().size * viewport_coverage
	world_size = Vector2(maxf(coverage.x, min_size.x), maxf(coverage.y, min_size.y))
	_build_ground()
	_build_bounds()
	_arrange()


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
	var columns: int = int(ceil(world_size.x / float(TILE_SIZE.x)))
	var rows: int = int(ceil(world_size.y / float(TILE_SIZE.y)))
	for y in range(rows):
		for x in range(columns):
			p_ground.set_cell(Vector2i(x, y), GROUND_TILE_SOURCE_ID, GROUND_TILE_ATLAS_COORDS)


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


## Расставляет костёр, ящики, портал и точки появления относительно центра.
func _arrange() -> void:
	var center: Vector2 = world_size * 0.5
	p_portal.position = center + Vector2(-460.0, 0.0)
	var spawn_base: Vector2 = center + Vector2(-300.0, 0.0)
	var spawn_offsets: Array[Vector2] = [
		Vector2(0.0, -70.0), Vector2(0.0, 70.0),
		Vector2(120.0, -70.0), Vector2(120.0, 70.0),
	]
	var markers: Array[Node] = p_spawn_points.get_children()
	for i in range(markers.size()):
		var marker: Node2D = markers[i] as Node2D
		marker.position = spawn_base + spawn_offsets[i % spawn_offsets.size()]
	p_campfire.position = center + Vector2(120.0, -140.0)
	var crate_positions: Array[Vector2] = [center + Vector2(320.0, 160.0), center + Vector2(460.0, 160.0)]
	var crates: Array[Node] = p_crates.get_children()
	for i in range(crates.size()):
		var crate: Node2D = crates[i] as Node2D
		crate.position = crate_positions[i % crate_positions.size()]
