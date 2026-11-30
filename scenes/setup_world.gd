@tool
extends EditorScript

const IGNORE_KEYWORDS := [
	"tree", "bananatree", "flowers", "park", "drainage", "trash",
	"sinampay", "hydrant", "waterfill", "concretebench", "bench",
	"angkas", "grab", "ebike", "car", "jeep", "ejeep", "van", "tricycle"
]

func _run() -> void:
	var root := get_editor_interface().get_edited_scene_root()
	if root == null:
		push_error("Open world.tscn first before running this script.")
		return

	var count := _add_collisions_recursive(root, root)
	print("Added ground collision to %d buildings." % count)

func _add_collisions_recursive(node: Node, scene_root: Node) -> int:
	var added := 0
	for child in node.get_children():
		added += _add_collisions_recursive(child, scene_root)

	if node is Sprite2D and node.texture != null:
		if _is_building(node) and not node.has_node("GroundCollision"):
			_create_ground_collision(node, scene_root)
			added += 1

	return added

func _is_building(sprite: Sprite2D) -> bool:
	var n := sprite.name.to_lower()
	var tex_path := sprite.texture.resource_path.to_lower()
	for kw in IGNORE_KEYWORDS:
		if n.contains(kw) or tex_path.contains(kw):
			return false
	return true

func _create_ground_collision(sprite: Sprite2D, scene_root: Node) -> void:
	var body := StaticBody2D.new()
	body.name = "GroundCollision"
	sprite.add_child(body)
	body.owner = scene_root

	var poly := CollisionPolygon2D.new()
	poly.name = "CollisionPolygon2D"

	var tex_size := sprite.texture.get_size()
	var top_left := sprite.offset - (tex_size * 0.5 if sprite.centered else Vector2.ZERO)
	var bottom_y := top_left.y + tex_size.y
	var center_x := top_left.x + tex_size.x * 0.5

	# Isometric diamond base at the bottom of the building sprite
	var half_w := tex_size.x * 0.42
	var diamond_h := tex_size.x * 0.21
	var base_y := bottom_y - diamond_h * 0.45

	poly.polygon = PackedVector2Array([
		Vector2(center_x, base_y - diamond_h),
		Vector2(center_x + half_w, base_y),
		Vector2(center_x, base_y + diamond_h),
		Vector2(center_x - half_w, base_y)
	])

	body.add_child(poly)
	poly.owner = scene_root
