extends CharacterBody2D

@export var sprite: AnimatedSprite2D
@export var collision_shape: CollisionShape2D
@export var collision_polygon: CollisionPolygon2D

var _physics: Dictionary = {}
var _roles: Dictionary = {}
var _hit_sensor: Area2D

func _ready() -> void:
    var file := FileAccess.open(get_script().resource_path.get_base_dir() + "/animation_physics.json", FileAccess.READ)
    if file:
        _physics = JSON.parse_string(file.get_as_text()) as Dictionary
    if sprite:
        sprite.frame_changed.connect(_update_hitbox)

func play(animation_name: StringName) -> void:
    if sprite:
        sprite.play(animation_name)
    var entries: Dictionary = _physics.get("animationPhysics", {})
    var entry: Dictionary = entries.get(String(animation_name), {})
    _roles = entry.get("collisionRoles", _physics.get("collisionRoles", {}))
    _apply_collision(_roles.get("movement", entry.get("collisionBody", _physics.get("collisionBody"))))
    _build_sensor("hurtbox", _roles.get("hurtbox"))
    _hit_sensor = _build_sensor("hitbox", _roles.get("hitbox"))
    _update_hitbox()

func _process(_delta: float) -> void:
    if not sprite:
        return
    for role in ["hurtbox", "hitbox"]:
        var sensor := get_node_or_null(NodePath(role)) as Area2D
        if sensor:
            sensor.scale = Vector2(-1.0 if sprite.flip_h else 1.0, -1.0 if sprite.flip_v else 1.0)

func _update_hitbox() -> void:
    if not is_instance_valid(_hit_sensor) or not sprite:
        return
    var active: bool = not _roles.has("hitboxFrames")
    for window in _roles.get("hitboxFrames", []):
        if sprite.frame >= int(window.from) and sprite.frame <= int(window.to):
            active = true
    _hit_sensor.set_deferred("monitoring", active)
    _hit_sensor.set_deferred("monitorable", active)
    _hit_sensor.set_deferred("collision_layer", 4 if active else 0)

func _build_sensor(role: String, body: Variant) -> Area2D:
    var previous := get_node_or_null(NodePath(role))
    if previous:
        remove_child(previous)
        previous.queue_free()
    if body == null or body.get("kind", "") == "none":
        return null
    var area := Area2D.new()
    area.name = role
    area.set_meta("collisionRole", role)
    area.collision_layer = 2 if role == "hurtbox" else 4
    area.collision_mask = 4 if role == "hurtbox" else 2
    add_child(area)
    var frame_size: float = float(_physics.get("frameSize", 256.0))
    var parts: Array = body.get("bodies", []) if body.get("kind") == "compound" else [body]
    for part in parts:
        var kind: String = part.get("kind", "")
        if kind == "polygon":
            var polygon := CollisionPolygon2D.new()
            var points := PackedVector2Array()
            var center := Vector2.ZERO
            for point in part.get("points", []):
                points.append(_point(float(point.x), float(point.y), frame_size))
                center += points[-1]
            if points.size() < 3:
                continue
            center /= points.size()
            for i in points.size():
                points[i] = center + (points[i] - center).rotated(float(part.get("rot", 0.0)))
            polygon.polygon = points
            area.add_child(polygon)
        elif kind == "circle" or kind == "rect":
            var collider := CollisionShape2D.new()
            if kind == "circle":
                var shape := CircleShape2D.new()
                shape.radius = float(part.r) * frame_size
                collider.shape = shape
            else:
                var shape := RectangleShape2D.new()
                shape.size = Vector2(float(part.hw), float(part.hh)) * frame_size * 2.0
                collider.shape = shape
            collider.position = _point(float(part.cx), float(part.cy), frame_size)
            collider.rotation = float(part.get("rot", 0.0))
            area.add_child(collider)
    return area

func _point(x: float, y: float, frame_size: float) -> Vector2:
    return Vector2((x - 0.5) * frame_size, (y - 0.5) * frame_size)

func _apply_collision(body: Variant) -> void:
    if collision_shape:
        collision_shape.set_deferred("disabled", true)
    if collision_polygon:
        collision_polygon.set_deferred("disabled", true)
    if body == null:
        return
    var frame_size: float = float(_physics.get("frameSize", 256.0))
    var kind: String = body.get("kind", "")
    if kind == "circle" and collision_shape:
        var shape := CircleShape2D.new()
        shape.radius = float(body.r) * frame_size
        collision_shape.shape = shape
        collision_shape.position = _point(float(body.cx), float(body.cy), frame_size)
        collision_shape.rotation = 0.0
        collision_shape.set_deferred("disabled", false)
    elif kind == "rect" and collision_shape:
        var shape := RectangleShape2D.new()
        shape.size = Vector2(float(body.hw), float(body.hh)) * frame_size * 2.0
        collision_shape.shape = shape
        collision_shape.position = _point(float(body.cx), float(body.cy), frame_size)
        collision_shape.rotation = float(body.get("rot", 0.0))
        collision_shape.set_deferred("disabled", false)
    elif kind == "polygon" and collision_polygon:
        var points := PackedVector2Array()
        for point in body.get("points", []):
            points.append(_point(float(point.x), float(point.y), frame_size))
        collision_polygon.polygon = points
        collision_polygon.set_deferred("disabled", false)
