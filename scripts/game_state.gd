extends Node

## Глобальное состояние игры (autoload): текущая локация и тип поверхности.
## Поверхность нужна звуку шагов (трава в лесу, камень/дерево в хабе).

signal location_changed(location: StringName, surface: StringName)

var current_location: StringName = &"forest"
var current_surface: StringName = &"grass"


func set_location(location: StringName, surface: StringName) -> void:
	current_location = location
	current_surface = surface
	location_changed.emit(location, surface)


func reset() -> void:
	set_location(&"forest", &"grass")
