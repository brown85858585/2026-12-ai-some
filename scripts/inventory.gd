class_name Inventory
extends Node

## Team inventory: berry counters per player. 
## Lives in the main scene, so it resets when the scene is reloaded on restart.

signal berries_changed(player_index: int, count: int)

var p_berries: Dictionary[int, int] = {}


func add_berry(player_index: int) -> void:
	var count: int = get_berries(player_index) + 1
	p_berries[player_index] = count
	berries_changed.emit(player_index, count)


func get_berries(player_index: int) -> int:
	return int(p_berries.get(player_index, 0))
