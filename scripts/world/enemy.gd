class_name Enemy
extends RigidBody2D

## Враг в лесу. Патрулирует вокруг точки спавна в радиусе patrol_radius,
## чередует состояния «стоит» и «бежит к точке» по 3-5 с.
## Касание игрока: раскидывает его ягоды и замедляет его (с кулдауном).

@export var patrol_radius: float = 220.0
@export var move_speed: float = 130.0
@export var idle_min_time: float = 3.0
@export var idle_max_time: float = 5.0
@export var run_min_time: float = 3.0
@export var run_max_time: float = 5.0

@export_group("Touch")
@export var scatter_radius: float = 170.0
@export var scatter_speed: float = 240.0
@export var slow_multiplier: float = 0.5
@export var slow_duration: float = 5.0
@export var touch_cooldown: float = 1.0
@export var berry_pickup_scene: PackedScene

var p_spawn_center: Vector2 = Vector2.ZERO
var p_run_state: bool = false
var p_state_timer: float = 0.0
var p_target: Vector2 = Vector2.ZERO
var p_touch_timer: float = 0.0
var p_rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	p_spawn_center = global_position
	p_target = p_spawn_center
	p_rng.randomize()
	_choose_state()


func _physics_process(delta: float) -> void:
	if p_touch_timer > 0.0:
		p_touch_timer -= delta

	p_state_timer -= delta
	if p_state_timer <= 0.0:
		_choose_state()

	if global_position.distance_to(p_spawn_center) > patrol_radius:
		p_target = p_spawn_center
		p_run_state = true

	if p_run_state:
		var to_target: Vector2 = p_target - global_position
		if to_target.length() > 6.0:
			linear_velocity = to_target.normalized() * move_speed
		else:
			linear_velocity = linear_velocity.move_toward(Vector2.ZERO, move_speed)
	else:
		linear_velocity = linear_velocity.move_toward(Vector2.ZERO, move_speed)

	_check_touch()


func _choose_state() -> void:
	p_run_state = p_rng.randf() < 0.5
	if p_run_state:
		p_state_timer = p_rng.randf_range(run_min_time, run_max_time)
		p_target = _random_point_in_radius()
	else:
		p_state_timer = p_rng.randf_range(idle_min_time, idle_max_time)


func _random_point_in_radius() -> Vector2:
	var angle: float = p_rng.randf_range(0.0, TAU)
	var dist: float = p_rng.randf_range(0.0, patrol_radius)
	return p_spawn_center + Vector2(cos(angle), sin(angle)) * dist


func _check_touch() -> void:
	if p_touch_timer > 0.0:
		return
	for body in get_colliding_bodies():
		if body is Player:
			_touch(body as Player)
			return


func _touch(player: Player) -> void:
	p_touch_timer = touch_cooldown
	player.apply_slow(slow_multiplier, slow_duration)
	_scatter_player_berries(player)


func _scatter_player_berries(player: Player) -> void:
	if berry_pickup_scene == null:
		return
	var amount: int = Inventory.take_berries(player.player_index)
	if amount <= 0:
		return
	for i in range(amount):
		var pickup: BerryPickup = berry_pickup_scene.instantiate() as BerryPickup
		get_parent().add_child(pickup)
		pickup.global_position = player.global_position
		var angle: float = p_rng.randf_range(0.0, TAU)
		var dist: float = p_rng.randf_range(scatter_radius * 0.4, scatter_radius)
		var dir: Vector2 = Vector2(cos(angle), sin(angle))
		pickup.scatter(dir * scatter_speed * p_rng.randf_range(0.6, 1.0))
		pickup.global_position += dir * 8.0
