extends Control

const Painter = preload("res://scripts/painter.gd")

var cast: Array = []
var clock: float = 0.0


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
	queue_redraw()


func set_cast(rows: Array) -> void:
	cast = rows
	queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0 or cast.is_empty():
		return
	# Warm light on the left, cool shade on the right, like painted
	# lobby key art. The hero stands still in the middle; only the
	# sparkles drift, so the screen feels calm to look at.
	draw_circle(Vector2(size.x * 0.30, size.y * 0.42), size.x * 0.34, Color(1.0, 0.72, 0.32, 0.10))
	draw_circle(Vector2(size.x * 0.30, size.y * 0.42), size.x * 0.22, Color(1.0, 0.80, 0.42, 0.10))
	draw_circle(Vector2(size.x * 0.86, size.y * 0.30), size.x * 0.26, Color(0.10, 0.35, 0.55, 0.12))
	_draw_sparkles()
	var ground := size.y * 0.90
	_paint_hero(cast[0] as Dictionary, ground)
	if cast.size() > 1:
		_paint_mascot(cast[1] as Dictionary, ground)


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


func _paint_hero(row: Dictionary, ground: float) -> void:
	var kind := str(row.get("id", "hero"))
	var sheet := bool(row.get("sheet", false))
	var dress := str(row.get("dress", ""))
	var bob := sin(clock * 1.35) * 2.5
	var origin := Vector2(size.x * 0.43, ground - bob)
	draw_set_transform(Vector2(origin.x, ground + 10.0), 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 150.0, Color(0.02, 0.02, 0.05, 0.38))
	draw_set_transform(origin, 0.0, Vector2(7.0, 7.0))
	var look: Dictionary = Painter.look_as(kind, sheet, false, dress)
	Painter.paint_local(self, look, {"phase": "model", "t": 0.0, "clock": clock, "beat": 0, "flash": 0.0})
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _paint_mascot(row: Dictionary, ground: float) -> void:
	var kind := str(row.get("id", "sword"))
	var sheet := bool(row.get("sheet", false))
	var dress := str(row.get("dress", ""))
	var bob := sin(clock * 1.35 + 0.9) * 1.6
	var origin := Vector2(size.x * 0.185, ground + 6.0 - bob)
	draw_set_transform(Vector2(origin.x, ground + 14.0), 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 52.0, Color(0.02, 0.02, 0.05, 0.34))
	draw_set_transform(origin, 0.0, Vector2(2.6, 2.6))
	var look: Dictionary = Painter.look_as(kind, sheet, false, dress)
	Painter.paint_local(self, look, {"phase": "model", "t": 0.0, "clock": clock + 0.4, "beat": 0, "flash": 0.0})
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
