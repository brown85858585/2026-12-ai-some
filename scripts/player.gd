class_name Player
extends CharacterBody2D

## One player prefab shared by all 4 local players.
## Movement uses acceleration and friction, so velocity ramps up and slows down smoothly.

@export var player_index: int = 1
@export var max_speed: float = 320.0
@export var acceleration: float = 2000.0
@export var friction: float = 2600.0

var p_move_up: StringName = &""
var p_move_down: StringName = &""
var p_move_left: StringName = &""
var p_move_right: StringName = &""
var p_action_1: StringName = &""
var p_action_2: StringName = &""


func _ready() -> void:
	var prefix: String = "p%d_" % player_index
	p_move_up = StringName(prefix + "move_up")
	p_move_down = StringName(prefix + "move_down")
	p_move_left = StringName(prefix + "move_left")
	p_move_right = StringName(prefix + "move_right")
	p_action_1 = StringName(prefix + "action_1")
	p_action_2 = StringName(prefix + "action_2")
	_validate_actions()


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(p_move_left, p_move_right, p_move_up, p_move_down)
	if direction.length_squared() > 0.0:
		velocity = velocity.move_toward(direction * max_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()


func _validate_actions() -> void:
	var actions: Array[StringName] = [
		p_move_up, p_move_down, p_move_left, p_move_right, p_action_1, p_action_2
	]
	for action in actions:
		if not InputMap.has_action(action):
			push_warning("Player %d: input action '%s' is not defined in InputMap." % [player_index, String(action)])