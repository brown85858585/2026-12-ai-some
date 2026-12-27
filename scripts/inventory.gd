extends Node

## Инвентарь команды (autoload): ягоды по игрокам + общий склад.
## Autoload, поэтому данные не сбрасываются при смене локации.
## Сброс на рестарт выполняет main.gd через reset().

signal berries_changed(player_index: int, count: int)
signal storage_changed(total: int)

var p_berries: Dictionary[int, int] = {}
var team_storage: int = 0


func add_berry(player_index: int) -> void:
	var count: int = get_berries(player_index) + 1
	p_berries[player_index] = count
	berries_changed.emit(player_index, count)


func get_berries(player_index: int) -> int:
	return int(p_berries.get(player_index, 0))


## Перекладывает все ягоды игрока в общий склад. Возвращает, сколько переложено.
func transfer_player_to_storage(player_index: int) -> int:
	var amount: int = get_berries(player_index)
	if amount <= 0:
		return 0
	p_berries[player_index] = 0
	berries_changed.emit(player_index, 0)
	team_storage += amount
	storage_changed.emit(team_storage)
	return amount


## Забирает все ягоды игрока (например, враг раскидывает их). Возвращает число.
func take_berries(player_index: int) -> int:
	var amount: int = get_berries(player_index)
	if amount <= 0:
		return 0
	p_berries[player_index] = 0
	berries_changed.emit(player_index, 0)
	return amount


func reset() -> void:
	p_berries.clear()
	team_storage = 0
	storage_changed.emit(team_storage)
