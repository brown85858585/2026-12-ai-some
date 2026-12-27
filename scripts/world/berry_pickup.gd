class_name BerryPickup
extends Area2D

## Подбираемая ягода на земле (выпадает из игрока при касании врага).
## Летит в заданном направлении, тормозит и подбирается игроком.

@export var friction: float = 4.0
@export var min_speed: float = 25.0
@export var lifetime: float = 20.0

var p_velocity: Vector2 = Vector2.ZERO
var p_collected: bool = false
var p_life_left: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	p_life_left = lifetime


## Задаёт начальную скорость разлёта.
func scatter(velocity: Vector2) -> void:
	p_velocity = velocity


func _physics_process(delta: float) -> void:
	if p_collected:
		return
	p_life_left -= delta
	if p_life_left <= 0.0:
		queue_free()
		return
	position += p_velocity * delta
	p_velocity = p_velocity.move_toward(Vector2.ZERO, friction * 60.0 * delta)
	if p_velocity.length() < min_speed:
		p_velocity = Vector2.ZERO
	for body in get_overlapping_bodies():
		if body is Player:
			_collect(body as Player)
			return


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_collect(body as Player)


func _collect(player: Player) -> void:
	if p_collected:
		return
	p_collected = true
	Inventory.add_berry(player.player_index)
	player.show_pickup("+1")
	queue_free()
