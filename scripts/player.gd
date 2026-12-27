class_name Player
extends RigidBody2D

## Один префаб для всех 4 игроков.
## Тело — RigidBody2D: физика сама вращает персонажа от ударов и толчков,
## а мы только прикладываем силу в направлении нажатых клавиш.

@export var player_index: int = 1
@export var body_color: Color = Color(0.3, 0.6, 0.85, 1.0)
@export var move_force: float = 200.0    # Сила движения (нужно подобрать под массу тела)
@export var pickup_rise: float = 32.0
@export var pickup_duration: float = 1.0
@export var rotation_return_speed: float = 10.0  # Жёсткость: как сильно тянет к нулю
@export var rotation_damping: float = 1.0       # Гасит колебания, чтобы не болталось туда-сюда

@export_group("SFX")
@export var step_interval: float = 0.32          # Интервал между шагами (не каждый кадр)
@export var step_volume_db: float = -18.0
@export var pickup_volume_db: float = -10.0
@export var step_grass_stream: AudioStream
@export var step_stone_stream: AudioStream
@export var pickup_stream: AudioStream

var is_alive: bool = true

var p_move_up: StringName = &""
var p_move_down: StringName = &""
var p_move_left: StringName = &""
var p_move_right: StringName = &""

var p_speed_scale: float = 1.0
var p_slow_timer: float = 0.0
var p_step_accum: float = 0.0

@onready var p_body: Sprite2D = $Body
@onready var p_step_player: AudioStreamPlayer2D = $StepPlayer
@onready var p_pickup_player: AudioStreamPlayer2D = $PickupPlayer
@onready var p_pickup_label: Label = $PickupLabel

var p_pickup_tween: Tween
var p_pickup_base_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	var prefix: String = "p%d_" % player_index
	p_move_up = StringName(prefix + "move_up")
	p_move_down = StringName(prefix + "move_down")
	p_move_left = StringName(prefix + "move_left")
	p_move_right = StringName(prefix + "move_right")

	p_body.modulate = body_color
	p_step_player.volume_db = step_volume_db
	p_pickup_player.volume_db = pickup_volume_db

	p_pickup_base_position = p_pickup_label.position
	p_pickup_label.visible = false


func _physics_process(delta: float) -> void:
	if p_slow_timer > 0.0:
		p_slow_timer -= delta
		if p_slow_timer <= 0.0:
			p_speed_scale = 1.0

	var direction: Vector2 = Input.get_vector(p_move_left, p_move_right, p_move_up, p_move_down)
	if direction.length_squared() > 0.0:
		# Прикладываем силу: физика сама разгоняет тело с учётом массы,
		# трения и столкновений — и раскручивает его при ударах
		apply_force(direction * move_force * p_speed_scale)
		_update_steps(delta)
	else:
		p_step_accum = 0.0
	# Пружина: тянем угол к нулю и гасим вращение
	apply_torque(-wrapf(rotation, -PI, PI) * rotation_return_speed * mass
			- angular_velocity * rotation_damping * mass)


## Замедляет игрока на время (например, от касания врага).
func apply_slow(multiplier: float, duration: float) -> void:
	p_speed_scale = multiplier
	p_slow_timer = duration


func show_pickup(text: String = "+1") -> void:
	_play_pickup_sound()
	if p_pickup_tween != null and p_pickup_tween.is_valid():
		p_pickup_tween.kill()
	p_pickup_label.text = text
	p_pickup_label.visible = true
	p_pickup_label.position = p_pickup_base_position
	p_pickup_label.modulate.a = 1.0
	p_pickup_tween = create_tween()
	p_pickup_tween.tween_property(p_pickup_label, "position:y", p_pickup_base_position.y - pickup_rise, pickup_duration)
	p_pickup_tween.parallel().tween_property(p_pickup_label, "modulate:a", 0.0, pickup_duration)
	p_pickup_tween.tween_callback(_hide_pickup_label)


func _hide_pickup_label() -> void:
	p_pickup_label.visible = false


## Шаг: играем не каждый кадр, а с интервалом step_interval, пока игрок движется.
func _update_steps(delta: float) -> void:
	p_step_accum += delta
	if p_step_accum < step_interval:
		return
	p_step_accum = 0.0
	var stream: AudioStream = _surface_step_stream()
	if stream == null:
		return
	p_step_player.stream = stream
	p_step_player.play()


func _surface_step_stream() -> AudioStream:
	if GameState.current_surface == &"stone" and step_stone_stream != null:
		return step_stone_stream
	return step_grass_stream


func _play_pickup_sound() -> void:
	if pickup_stream == null:
		return
	p_pickup_player.stream = pickup_stream
	p_pickup_player.play()
