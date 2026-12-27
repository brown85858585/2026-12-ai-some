extends Node2D

## Костёр в хабе: простая анимация огня (мерцание масштаба и прозрачности).

@export var flicker_speed: float = 9.0
@export var flicker_amount: float = 0.08

@onready var p_sprite: Sprite2D = $Sprite2D

var p_time: float = 0.0


func _process(delta: float) -> void:
	p_time += delta
	var s: float = 1.0 + sin(p_time * flicker_speed) * flicker_amount
	p_sprite.scale = Vector2(s, 2.0 - s)
	p_sprite.modulate.a = 0.88 + 0.12 * sin(p_time * 13.0)
