extends CharacterBody2D
## Controllable student. Move with WASD or the arrow keys.
## Collides with every building and prop (collision mask 1) and with the students (mask 2).

@export var speed: float = 230.0

@onready var sprite: Sprite2D = $Sprite2D

var _anim := 0.0


func _physics_process(delta: float) -> void:
	var d := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if Input.is_physical_key_pressed(KEY_A):
		d.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		d.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		d.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		d.y += 1.0
	d = d.limit_length(1.0)
	velocity = d * speed * Vector2(1.0, 0.6)   # slower up/down to suit the isometric view
	move_and_slide()
	if d.length() > 0.1:
		if absf(d.x) > 0.1:
			sprite.flip_h = d.x > 0.0
		_anim += delta * 8.0
		sprite.frame = int(_anim) % 4
	else:
		sprite.frame = 0
