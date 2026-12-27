extends Node2D

## Main scene controller: pause (P) and restart ({) hotkeys.
## This node runs while the tree is paused; World and Players are pausable.

const ACTION_PAUSE: StringName = &"game_pause"
const ACTION_RESTART: StringName = &"game_restart"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION_PAUSE):
		get_tree().paused = not get_tree().paused
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(ACTION_RESTART):
		get_tree().paused = false
		get_tree().reload_current_scene()
		get_viewport().set_input_as_handled()