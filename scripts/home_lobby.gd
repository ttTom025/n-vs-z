extends Control

var cast: Array = []
var clock: float = 0.0
var back: Control = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 2
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var view := get_viewport_rect().size
	if view.x > 40.0 and (absf(size.x - view.x) > 1.0 or absf(size.y - view.y) > 1.0):
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		size = view
	clock += delta
	if back != null and is_instance_valid(back):
		# Slow lobby idle motion: the painted hero gently zooms and
		# drifts with the scene, so the picture feels alive.
		back.pivot_offset = back.size * 0.5
		var zoom := 1.035 + 0.025 * sin(clock * 0.45)
		back.scale = Vector2(zoom, zoom)
		back.position = Vector2(sin(clock * 0.30) * 10.0, cos(clock * 0.37) * 6.0)
	queue_redraw()


func set_back(node: Control) -> void:
	back = node


func set_cast(rows: Array) -> void:
	cast = rows
	queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	# The hero is painted into the lobby art itself, like a mobile
	# game splash screen. Only light moves here: lantern flicker and
	# drifting sparkles over the still picture.
	_lantern_glow(Vector2(size.x * 0.159, size.y * 0.302), 0.0)
	_lantern_glow(Vector2(size.x * 0.636, size.y * 0.243), 2.1)
	_lantern_glow(Vector2(size.x * 0.638, size.y * 0.551), 4.0)
	_draw_sparkles()


func _lantern_glow(pos: Vector2, phase: float) -> void:
	var flicker := 0.75 + 0.25 * sin(clock * 3.1 + phase) * sin(clock * 7.3 + phase * 1.7)
	draw_circle(pos, size.x * 0.075, Color(1.0, 0.72, 0.34, 0.055 * flicker))
	draw_circle(pos, size.x * 0.042, Color(1.0, 0.80, 0.44, 0.075 * flicker))


func _draw_sparkles() -> void:
	var i := 0
	while i < 26:
		var seed_x := fmod(float(i) * 0.6180339887, 1.0)
		var seed_y := fmod(float(i) * 0.3819660113 + 0.17, 1.0)
		var drift := fmod(clock * 0.014 + seed_y, 1.0)
		var pos := Vector2(size.x * (0.06 + seed_x * 0.88), size.y * (0.92 - drift * 0.78))
		var twinkle := 0.35 + 0.65 * absf(sin(clock * 1.6 + float(i) * 1.7))
		var radius := 1.6 + fmod(float(i) * 0.37, 2.2)
		draw_circle(pos, radius, Color(1.0, 0.90, 0.62, 0.40 * twinkle))
		i += 1
