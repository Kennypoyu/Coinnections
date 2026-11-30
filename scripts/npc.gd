extends CharacterBody2D
## Student that walks between `waypoints` (positions in the parent node's space).
## Collides with buildings/props (collision mask 1). `loop` = go round in a circuit,
## otherwise walk back and forth.

@export var waypoints: PackedVector2Array
@export var speed: float = 55.0
@export var loop: bool = false
@export var pause_time: float = 1.2

@onready var sprite: Sprite2D = $Sprite2D

var _i := 1
var _dir := 1
var _wait := 0.0
var _anim := 0.0
var _stuck := 0.0


func _ready() -> void:
	_anim = randf() * 4.0
	_wait = randf() * 1.5
	if waypoints.size() < 2:
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		sprite.frame = 0
		return
	var target: Vector2 = get_parent().to_global(waypoints[_i])
	var to_target := target - global_position
	if to_target.length() < 8.0:
		_advance()
		_wait = pause_time
		return
	velocity = Vector2(to_target.x, to_target.y).normalized() * speed * Vector2(1.0, 0.6)
	move_and_slide()
	if absf(velocity.x) > 1.0:
		sprite.flip_h = velocity.x > 0.0
	_anim += delta * 6.0
	sprite.frame = int(_anim) % 4
	# if something blocks the way for a while, just head for the next waypoint
	if get_real_velocity().length() < 5.0:
		_stuck += delta
		if _stuck > 1.5:
			_stuck = 0.0
			_advance()
	else:
		_stuck = 0.0


func _advance() -> void:
	if loop:
		_i = (_i + 1) % waypoints.size()
		return
	_i += _dir
	if _i >= waypoints.size():
		_dir = -1
		_i = waypoints.size() - 2
	elif _i < 0:
		_dir = 1
		_i = 1
