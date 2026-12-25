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
	var stage_w := size.x * 0.58
	var ground := size.y * 0.86
	var i := 0
	while i < cast.size():
		_paint_one(cast[i] as Dictionary, i, ground, stage_w)
		i += 1


func _paint_one(row: Dictionary, index: int, ground: float, stage_w: float) -> void:
	var kind := str(row.get("id", "sword"))
	var sheet := bool(row.get("sheet", false))
	var dress := str(row.get("dress", ""))
	var featured := index == 0
	var phase := "model"
	var along := 0.0
	var beat := 0
	var face := 1.0
	var travel := 0.0
	if featured:
		var cycle := fmod(clock, 5.2)
		if cycle < 2.6:
			phase = "model"
			along = 0.0
		elif cycle < 3.3:
			phase = "march"
			along = (cycle - 2.6) / 0.7
		else:
			phase = "act"
			var act := (cycle - 3.3) / 1.9
			beat = mini(3, int(act * 4.0))
			along = clampf(act * 4.0 - float(beat), 0.0, 1.0)
	else:
		phase = "march"
		along = fmod(clock * 0.85 + float(index) * 0.18, 1.0)
		var span := maxf(48.0, stage_w * 0.10)
		var raw := clock * 26.0 + float(index) * 48.0
		var walk := fmod(raw, span)
		if int(raw / span) % 2 == 1:
			travel = span - walk
			face = -1.0
		else:
			travel = walk
	var base_x := stage_w * 0.40
	if not featured:
		base_x = 48.0 + float(index - 1) * (stage_w * 0.20)
	var zoom := 4.8 if featured else 2.9
	var foot := ground
	if not featured:
		foot = ground + 18.0
	if kind == "horse":
		zoom *= 0.86
	var hop := sin(clock * 2.15 + float(index) * 0.7) * (3.2 if featured else 1.6)
	var origin := Vector2(base_x + travel, foot - hop)
	draw_circle(Vector2(origin.x, foot + 6.0), 42.0 if featured else 26.0, Color(0.02, 0.02, 0.04, 0.34))
	draw_set_transform(origin, 0.0, Vector2(zoom * face, zoom))
	var look: Dictionary = Painter.look_as(kind, sheet, false, dress)
	Painter.paint_local(self, look, {"phase": phase, "t": along, "clock": clock + float(index) * 0.2, "beat": beat, "flash": 0.0})
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
