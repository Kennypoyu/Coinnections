extends Sprite2D
## Drives along `path` (road lane) at a constant speed. When it reaches the end of the
## road it fades out and disappears, waits off-screen, then fades back in at the start,
## so the traffic runs as an endless loop. Vehicles in the same lane share one speed and
## are spaced by `phase`, so they never overlap each other.

@export var path: PackedVector2Array
@export var speed: float = 170.0
@export var phase: float = 0.0            # starting distance along the loop
@export var loop_length: float = 2800.0   # route length + hidden gap before it re-enters
@export var fade_distance: float = 190.0  # fade in / out length at the road ends

var _seg_len := PackedFloat32Array()
var _total := 0.0
var _d := 0.0


func _ready() -> void:
	_total = 0.0
	_seg_len.clear()
	for i in range(path.size() - 1):
		var l := path[i].distance_to(path[i + 1])
		_seg_len.append(l)
		_total += l
	_d = fposmod(phase, loop_length)
	_place()


func _process(delta: float) -> void:
	_d = fposmod(_d + speed * delta, loop_length)
	_place()


func _place() -> void:
	if _seg_len.is_empty():
		return
	if _d >= _total:
		visible = false          # off the road: waiting to come back
		return
	visible = true
	var remaining := _d
	for i in range(_seg_len.size()):
		if remaining <= _seg_len[i] or i == _seg_len.size() - 1:
			var t := 0.0
			if _seg_len[i] > 0.0:
				t = clampf(remaining / _seg_len[i], 0.0, 1.0)
			position = path[i].lerp(path[i + 1], t)
			var dir := path[i + 1] - path[i]
			if absf(dir.x) > 0.01:
				flip_h = dir.x > 0.0   # art faces down-left; mirror it when heading down-right
			break
		remaining -= _seg_len[i]
	modulate.a = clampf(minf(_d / fade_distance, (_total - _d) / fade_distance), 0.0, 1.0)
