extends CharacterBody2D

@export var walk_speed: float = 65.0
@export var patrol_distance: float = 180.0
@export var idle_time_min: float = 0.8
@export var idle_time_max: float = 2.0
@export var walk_direction: Vector2 = Vector2(2, 1)
@export var auto_patrol: bool = true
@export var is_stationary_npc: bool = false

@onready var sprite: Sprite2D = $Sprite2D

var _start_pos: Vector2
var _base_sprite_pos: Vector2
var _base_sprite_scale: Vector2
var _base_rotation: float = 0.0
var _time: float = 0.0
var _walk_phase: float = 0.0
var _is_idling: bool = false
var _idle_timer: float = 0.0

func _ready() -> void:
	_start_pos = global_position
	walk_direction = walk_direction.normalized()
	if sprite:
		_base_sprite_pos = sprite.position
		_base_sprite_scale = sprite.scale
		_base_rotation = sprite.rotation
		_update_facing()
	_idle_timer = randf_range(idle_time_min, idle_time_max)

func _physics_process(delta: float) -> void:
	_time += delta

	if is_stationary_npc:
		velocity = Vector2.ZERO
		_animate_idle(delta)
		return

	if auto_patrol:
		if _is_idling:
			velocity = Vector2.ZERO
			_idle_timer -= delta
			_animate_idle(delta)
			if _idle_timer <= 0.0:
				_is_idling = false
			return

		velocity = walk_direction * walk_speed
		move_and_slide()

		if get_slide_collision_count() > 0 or global_position.distance_to(_start_pos) >= patrol_distance:
			walk_direction = -walk_direction
			_start_pos = global_position
			_update_facing()
			_is_idling = true
			_idle_timer = randf_range(idle_time_min, idle_time_max)
			return
	else:
		move_and_slide()
		if velocity.length() > 1.0:
			walk_direction = velocity.normalized()
			_update_facing()

	if velocity.length() > 1.0:
		_animate_walk(delta)
	else:
		_animate_idle(delta)

func _update_facing() -> void:
	if not sprite:
		return
	sprite.flip_h = walk_direction.x > 0.0

func _animate_idle(delta: float) -> void:
	if not sprite:
		return
	var breath := sin(_time * 3.2)
	sprite.position.x = _base_sprite_pos.x
	sprite.position.y = _base_sprite_pos.y + breath * 1.4
	sprite.rotation = _base_rotation
	sprite.scale = Vector2(
		_base_sprite_scale.x * (1.0 + breath * 0.012),
		_base_sprite_scale.y * (1.0 - breath * 0.012)
	)

func _animate_walk(delta: float) -> void:
	if not sprite:
		return
	_walk_phase += delta * (walk_speed * 0.18)

	var step_bob := absf(sin(_walk_phase)) * 3.2
	var sway_x := cos(_walk_phase) * 1.6
	var sway_y := sin(_walk_phase * 2.0) * 0.7
	var tilt := cos(_walk_phase) * 0.045

	sprite.position = Vector2(
		_base_sprite_pos.x + sway_x,
		_base_sprite_pos.y - step_bob + sway_y
	)
	sprite.rotation = _base_rotation + tilt
	sprite.scale = Vector2(
		_base_sprite_scale.x * (1.0 + cos(_walk_phase * 2.0) * 0.02),
		_base_sprite_scale.y * (1.0 - cos(_walk_phase * 2.0) * 0.02)
	)
