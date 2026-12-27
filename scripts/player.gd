class_name Player
extends RigidBody2D

## Один префаб для всех 4 игроков.
## Тело — RigidBody2D: физика сама вращает персонажа от ударов и толчков,
## а мы только прикладываем силу в направлении нажатых клавиш.

@export var player_index: int = 1
@export var move_force: float = 200.0    # Сила движения (нужно подобрать под массу тела)
@export var pickup_rise: float = 32.0
@export var pickup_duration: float = 1.0
@export var rotation_return_speed: float = 10.0  # Жёсткость: как сильно тянет к нулю
@export var rotation_damping: float = 1.0       # Гасит колебания, чтобы не болталось туда-сюда

var is_alive: bool = true

var p_move_up: StringName = &""
var p_move_down: StringName = &""
var p_move_left: StringName = &""
var p_move_right: StringName = &""

@onready var p_pickup_label: Label = $PickupLabel

var p_pickup_tween: Tween
var p_pickup_base_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	var prefix: String = "p%d_" % player_index
	p_move_up = StringName(prefix + "move_up")
	p_move_down = StringName(prefix + "move_down")
	p_move_left = StringName(prefix + "move_left")
	p_move_right = StringName(prefix + "move_right")

	p_pickup_base_position = p_pickup_label.position
	p_pickup_label.visible = false


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(p_move_left, p_move_right, p_move_up, p_move_down)
	if direction.length_squared() > 0.0:
		# Прикладываем силу: физика сама разгоняет тело с учётом массы,
		# трения и столкновений — и раскручивает его при ударах
		apply_force(direction * move_force)
	# Если ничего не нажато — силу не прикладываем, тело тормозит
	# естественным линейным демпфированием (Linear Damp в инспекторе)
	# Пружина: тянем угол к нулю и гасим вращение
	apply_torque(-wrapf(rotation, -PI, PI) * rotation_return_speed * mass
			- angular_velocity * rotation_damping * mass)

func show_pickup(text: String = "+1") -> void:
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
