class_name Crate
extends Area2D

## Ящик-склад команды в хабе: когда игрок с ягодами входит в зону,
## его ягоды перекладываются в общий склад. Счётчик склада — над ящиком.

@onready var p_counter: Label = $Counter


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	Inventory.storage_changed.connect(_on_storage_changed)
	_on_storage_changed(Inventory.team_storage)


func _on_body_entered(body: Node2D) -> void:
	if not (body is Player):
		return
	var player: Player = body as Player
	var moved: int = Inventory.transfer_player_to_storage(player.player_index)
	if moved > 0:
		player.show_pickup("-%d" % moved)


func _on_storage_changed(total: int) -> void:
	if p_counter != null:
		p_counter.text = str(total)
