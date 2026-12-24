extends CanvasLayer

# The first-lesson card. It points at a real button and does not cover it.

signal skip_pressed
signal ack_pressed

const UiSkin = preload("res://scripts/ui_skin.gd")

var root: Control
var card: PanelContainer
var title: Label
var body: Label
var ack: Button
var skip: Button
var aim := Rect2()
var hole := false


func _ready() -> void:
	layer = 80
	var shade := Shade.new()
	shade.host = self
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root = shade
	add_child(root)
	card = PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", UiSkin.card())
	card.position = Vector2(24, 76)
	card.size = Vector2(460, 280)
	root.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	title = UiSkin.label("Lesson", 22, Color("7a4a16"))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title)
	body = UiSkin.label("", 16, Color("3a2a22"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(412, 0)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(body)
	ack = Button.new()
	ack.focus_mode = Control.FOCUS_NONE
	UiSkin.apply(ack, Color("c44536"), 18, Color("fff8ea"))
	ack.pressed.connect(func() -> void: ack_pressed.emit())
	box.add_child(ack)
	skip = Button.new()
	skip.focus_mode = Control.FOCUS_NONE
	skip.text = Tr.t("Skip lesson")
	UiSkin.apply(skip, Color("f3e6c8"), 14, Color("6b5344"))
	skip.pressed.connect(func() -> void: skip_pressed.emit())
	box.add_child(skip)
	visible = false


func show_lesson(text: String, ack_label: String, target: Rect2, use_hole: bool) -> void:
	var heading := Tr.t("Lesson")
	if title.text != heading:
		title.text = heading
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
	visible = true
	_place()
	root.queue_redraw()


func hide_lesson() -> void:
	if visible:
		visible = false


func _place() -> void:
	var view := get_viewport().get_visible_rect().size
	var wide := minf(460.0, maxf(280.0, view.x - 48.0))
	var tall := 300.0 if view.y >= 640.0 else 240.0
	card.size = Vector2(wide, tall)
	card.custom_minimum_size = card.size
	var at := Vector2(24, 76)
	if hole and Rect2(at, card.size).intersects(aim.grow(10.0)):
		at = Vector2(24, maxf(16.0, view.y - card.size.y - 20.0))
	if hole and Rect2(at, card.size).intersects(aim.grow(10.0)):
		at = Vector2(maxf(16.0, (view.x - card.size.x) * 0.5), 16.0)
	card.position = at


func _paint_on(shade: Control) -> void:
	if not hole:
		return
	var view := shade.get_viewport_rect().size
	var spot := Rect2(shade.make_canvas_position_local(aim.position), aim.size).grow(8.0)
	var dim := Color(0.08, 0.05, 0.03, 0.58)
	shade.draw_rect(Rect2(0, 0, view.x, maxf(0.0, spot.position.y)), dim)
	shade.draw_rect(Rect2(0, spot.end.y, view.x, maxf(0.0, view.y - spot.end.y)), dim)
	shade.draw_rect(Rect2(0, spot.position.y, maxf(0.0, spot.position.x), spot.size.y), dim)
	shade.draw_rect(Rect2(spot.end.x, spot.position.y, maxf(0.0, view.x - spot.end.x), spot.size.y), dim)
	shade.draw_rect(spot, Color("f2c14e"), false, 4.0)


class Shade extends Control:
	var host: Node = null

	func _draw() -> void:
		if host != null and host.has_method("_paint_on"):
			host.call("_paint_on", self)
