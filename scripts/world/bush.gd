class_name Bush
extends Area2D

## Berry bush: gives one berry to the first Player that touches it. 
## Berries do not regrow until the game is restarted.

signal berries_harvested(player: Player)

@export var has_berries: bool = true
@export var berries_texture: Texture2D
@export var empty_texture: Texture2D

@onready var p_sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_refresh_texture()
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not has_berries:
		return
	if not (body is Player):
		return
	var player: Player = body as Player
	has_berries = false
	_refresh_texture()
	berries_harvested.emit(player)


func _refresh_texture() -> void:
	if p_sprite == null:
		return
	p_sprite.texture = berries_texture if has_berries else empty_texture
