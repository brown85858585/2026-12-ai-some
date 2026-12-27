class_name Portal
extends Area2D

## Единая сущность портала/точки возврата для всех локаций.
## - В зоне стоит >= 1 игрок -> играет волна (расширяющиеся кольца), цикл.
## - В зоне одновременно >= required_players -> идёт отсчёт с анимацией часов,
##   по завершении все игроки переносятся в целевую локацию.
## «Одновременно» = текущее число игроков в зоне >= required_players, без таймера/кулдауна.

signal transition_requested(target_scene_path: String, target_location: StringName,
		target_surface: StringName, spawn_group: StringName)

@export_group("Target")
@export_file("*.tscn") var target_scene_path: String = ""
@export var target_location: StringName = &"hub"
@export var target_surface: StringName = &"stone"
@export var spawn_group: StringName = &"spawn_points"

@export_group("Rules")
@export var required_players: int = 3
@export var countdown_seconds: float = 3.0

@export_group("Wave")
@export var ring_interval: float = 0.55
@export var ring_life: float = 1.4
@export var ring_start_scale: float = 0.3
@export var ring_end_scale: float = 1.7
@export var ring_color: Color = Color(0.55, 0.85, 1.0, 0.9)

@onready var p_waves: Node2D = $Waves
@onready var p_countdown_label: Label = $Countdown
@onready var p_clock: Sprite2D = $Clock

var p_ring_texture: ImageTexture
var p_ring_accum: float = 0.0
var p_wave_active: bool = false
var p_countdown_active: bool = false
var p_countdown_left: float = 0.0


func _ready() -> void:
	p_ring_texture = _make_ring_texture()
	p_countdown_label.visible = false
	p_clock.visible = false


func _physics_process(delta: float) -> void:
	var count: int = _players_in_zone()
	_set_wave_active(count >= 1)
	if count >= required_players:
		if not p_countdown_active:
			_start_countdown()
		p_countdown_left -= delta
		_update_countdown_display()
		if p_countdown_left <= 0.0:
			_finish_countdown()
	elif p_countdown_active:
		_cancel_countdown()


func _process(delta: float) -> void:
	if not p_wave_active:
		return
	p_ring_accum += delta
	if p_ring_accum >= ring_interval:
		p_ring_accum -= ring_interval
		_spawn_ring()


func _players_in_zone() -> int:
	var count: int = 0
	for body in get_overlapping_bodies():
		if body is Player and (body as Player).is_alive:
			count += 1
	return count


func _set_wave_active(active: bool) -> void:
	if active == p_wave_active:
		return
	p_wave_active = active
	if not active:
		p_ring_accum = 0.0
		for child in p_waves.get_children():
			child.queue_free()


func _spawn_ring() -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = p_ring_texture
	sprite.modulate = ring_color
	sprite.scale = Vector2(ring_start_scale, ring_start_scale)
	p_waves.add_child(sprite)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(ring_end_scale, ring_end_scale), ring_life)
	tween.tween_property(sprite, "modulate:a", 0.0, ring_life)
	tween.chain().tween_callback(sprite.queue_free)


func _start_countdown() -> void:
	p_countdown_active = true
	p_countdown_left = countdown_seconds
	p_countdown_label.visible = true
	p_clock.visible = true
	_update_countdown_display()


func _update_countdown_display() -> void:
	var shown: int = maxi(1, int(ceil(p_countdown_left)))
	p_countdown_label.text = str(shown)
	var progress: float = 1.0 - clampf(p_countdown_left / countdown_seconds, 0.0, 1.0)
	p_clock.rotation = TAU * progress


func _cancel_countdown() -> void:
	p_countdown_active = false
	p_countdown_left = 0.0
	p_countdown_label.visible = false
	p_clock.visible = false


func _finish_countdown() -> void:
	p_countdown_active = false
	p_countdown_label.visible = false
	p_clock.visible = false
	transition_requested.emit(target_scene_path, target_location, target_surface, spawn_group)


## Кольцо-плейсхолдер (белая окружность), генерируется в рантайме.
func _make_ring_texture() -> ImageTexture:
	var size: int = 128
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(size * 0.5, size * 0.5)
	var outer: float = size * 0.5 - 2.0
	var inner: float = outer - 8.0
	for y in range(size):
		for x in range(size):
			var d: float = Vector2(x, y).distance_to(center)
			var alpha: float = 1.0 if (d <= outer and d >= inner) else 0.0
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(img)
