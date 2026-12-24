extends CanvasLayer

# A short lesson banner. The fight stays visible under it.

signal skip_pressed
signal ack_pressed

const UiSkin = preload("res://scripts/ui_skin.gd")

var root: Control
var card: PanelContainer
var body: Label
var ack: Button
var skip: Button
var aim := Rect2()
var hole := false
var block := false
var shades: Array = []


func _ready() -> void:
	layer = 80
	var shade := Shade.new()
	shade.host = self
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root = shade
	add_child(root)
	var i := 0
	while i < 4:
		var panel := ColorRect.new()
		panel.color = Color(0.05, 0.03, 0.02, 0.38)
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.visible = false
		root.add_child(panel)
		shades.append(panel)
		i += 1
	card = PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", UiSkin.card())
	root.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	body = UiSkin.label("", 15, Color("3a2a22"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(body)
	skip = Button.new()
	skip.focus_mode = Control.FOCUS_NONE
	skip.text = Tr.t("Skip lesson")
	skip.custom_minimum_size = Vector2(108, 32)
	skip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiSkin.apply(skip, Color("f3e6c8"), 13, Color("6b5344"))
	skip.pressed.connect(func() -> void: skip_pressed.emit())
	row.add_child(skip)
	ack = Button.new()
	ack.focus_mode = Control.FOCUS_NONE
	ack.custom_minimum_size = Vector2(0, 34)
	UiSkin.apply(ack, Color("c44536"), 16, Color("fff8ea"))
	ack.pressed.connect(func() -> void: ack_pressed.emit())
	box.add_child(ack)
	visible = false


func _process(_delta: float) -> void:
	if not visible:
		return
	_place()
	_layout_block()
	if root != null:
		root.queue_redraw()


func show_lesson(text: String, ack_label: String, target: Rect2, use_hole: bool, block_others: bool = false) -> void:
	var shown := Tr.t(text)
	if body.text != shown:
		body.text = shown
	var ack_shown := Tr.t(ack_label) if ack_label != "" else ""
	ack.visible = ack_shown != ""
	if ack.text != ack_shown:
		ack.text = ack_shown
	var skip_shown := Tr.t("Skip lesson")
	if skip.text != skip_shown:
		skip.text = skip_shown
	aim = target
	hole = use_hole and target.size.x > 2.0 and target.size.y > 2.0
	block = block_others and hole
	visible = true
	_place()
	_layout_block()
	root.queue_redraw()


func hide_lesson() -> void:
	if visible:
		visible = false
	_hide_block()


func _place() -> void:
	var view := get_viewport().get_visible_rect().size
	var wide := minf(520.0, maxf(280.0, view.x - 24.0))
	body.custom_minimum_size = Vector2(maxf(120.0, wide - 168.0), 0)
	card.custom_minimum_size = Vector2(wide, 0)
	card.reset_size()
	var tall := card.get_combined_minimum_size().y
	if tall < 48.0:
		tall = 48.0
	card.size = Vector2(wide, tall)
	var at := Vector2((view.x - wide) * 0.5, 58.0)
	if hole and Rect2(at, card.size).intersects(aim.grow(8.0)):
		at.y = maxf(8.0, view.y - tall - 92.0)
	if hole and Rect2(at, card.size).intersects(aim.grow(8.0)):
		at.y = 8.0
	card.position = at


func _hide_block() -> void:
	for raw in shades:
		var panel := raw as ColorRect
		if panel != null:
			panel.visible = false


func _layout_block() -> void:
	if not block or not hole or root == null:
		_hide_block()
		return
	var view := root.get_viewport_rect().size
	var spot := Rect2(root.make_canvas_position_local(aim.position), aim.size).grow(6.0)
	var dim := Color(0.05, 0.03, 0.02, 0.34)
	var rects: Array = [
		Rect2(0, 0, view.x, maxf(0.0, spot.position.y)),
		Rect2(0, spot.end.y, view.x, maxf(0.0, view.y - spot.end.y)),
		Rect2(0, spot.position.y, maxf(0.0, spot.position.x), spot.size.y),
		Rect2(spot.end.x, spot.position.y, maxf(0.0, view.x - spot.end.x), spot.size.y),
	]
	var i := 0
	while i < shades.size():
		var panel := shades[i] as ColorRect
		var rect: Rect2 = rects[i]
		panel.color = dim
		panel.position = rect.position
		panel.size = rect.size
		panel.visible = rect.size.x > 0.5 and rect.size.y > 0.5
		i += 1


func _paint_on(shade: Control) -> void:
	if not hole:
		return
	var spot := Rect2(shade.make_canvas_position_local(aim.position), aim.size).grow(6.0)
	var glow := 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() / 180.0))
	shade.draw_rect(spot, Color(1.0, 0.86, 0.35, glow), false, 3.0)


class Shade extends Control:
	var host: Node = null

	func _draw() -> void:
		if host != null and host.has_method("_paint_on"):
			host.call("_paint_on", self)
