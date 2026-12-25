extends Control

var kind: String = "star"
var ink: Color = Color("1c140e")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var mid := size * 0.5
	var s := minf(size.x, size.y)
	if s < 8.0:
		s = 22.0
		mid = Vector2(s * 0.5, s * 0.5)
	if kind == "back":
		draw_line(mid + Vector2(6, -10), mid + Vector2(-6, 0), ink, 3.0)
		draw_line(mid + Vector2(-6, 0), mid + Vector2(6, 10), ink, 3.0)
	elif kind == "play":
		draw_colored_polygon(PackedVector2Array([
			mid + Vector2(-7, -10),
			mid + Vector2(10, 0),
			mid + Vector2(-7, 10),
		]), ink)
	elif kind == "pause":
		draw_rect(Rect2(mid + Vector2(-8, -10), Vector2(5, 20)), ink)
		draw_rect(Rect2(mid + Vector2(3, -10), Vector2(5, 20)), ink)
	elif kind == "home":
		draw_colored_polygon(PackedVector2Array([
			mid + Vector2(0, -11),
			mid + Vector2(12, 0),
			mid + Vector2(8, 0),
			mid + Vector2(8, 10),
			mid + Vector2(-8, 10),
			mid + Vector2(-8, 0),
			mid + Vector2(-12, 0),
		]), ink)
	elif kind == "skull":
		draw_circle(mid + Vector2(0, -2), 8.0, ink)
		draw_rect(Rect2(mid + Vector2(-5, 4), Vector2(10, 6)), ink)
		draw_circle(mid + Vector2(-3, -3), 1.8, Color("1c140e"))
		draw_circle(mid + Vector2(3, -3), 1.8, Color("1c140e"))
	elif kind == "lock":
		draw_arc(mid + Vector2(0, -4), 6.0, PI, TAU, 12, ink, 2.2)
		draw_rect(Rect2(mid + Vector2(-8, -2), Vector2(16, 12)), ink)
	elif kind == "star":
		draw_colored_polygon(_star(mid, 10.0, 4.4), ink)
	elif kind == "value":
		draw_colored_polygon(PackedVector2Array([
			mid + Vector2(0, -10),
			mid + Vector2(8, 0),
			mid + Vector2(0, 10),
			mid + Vector2(-8, 0),
		]), ink)
	elif kind == "swap":
		draw_line(mid + Vector2(-10, -4), mid + Vector2(8, -4), ink, 2.2)
		draw_line(mid + Vector2(8, -4), mid + Vector2(3, -8), ink, 2.2)
		draw_line(mid + Vector2(10, 4), mid + Vector2(-8, 4), ink, 2.2)
		draw_line(mid + Vector2(-8, 4), mid + Vector2(-3, 8), ink, 2.2)
	elif kind == "face":
		draw_arc(mid, 9.0, 0.0, TAU, 16, ink, 2.0)
		draw_circle(mid + Vector2(-3, -2), 1.4, ink)
		draw_circle(mid + Vector2(3, -2), 1.4, ink)
		draw_arc(mid + Vector2(0, 1), 4.0, 0.2, PI - 0.2, 8, ink, 1.6)
	elif kind == "code":
		draw_rect(Rect2(mid + Vector2(-9, -7), Vector2(18, 14)), ink, false, 2.0)
		draw_line(mid + Vector2(-4, -2), mid + Vector2(-7, 1), ink, 2.0)
		draw_line(mid + Vector2(-7, 1), mid + Vector2(-4, 4), ink, 2.0)
		draw_line(mid + Vector2(4, -2), mid + Vector2(7, 1), ink, 2.0)
		draw_line(mid + Vector2(7, 1), mid + Vector2(4, 4), ink, 2.0)
	elif kind == "up":
		draw_line(mid + Vector2(0, 9), mid + Vector2(0, -8), ink, 2.4)
		draw_line(mid + Vector2(0, -8), mid + Vector2(-6, -1), ink, 2.4)
		draw_line(mid + Vector2(0, -8), mid + Vector2(6, -1), ink, 2.4)
	elif kind == "sword":
		draw_line(mid + Vector2(-8, 9), mid + Vector2(8, -9), ink, 2.6)
		draw_line(mid + Vector2(-9, 3), mid + Vector2(-2, 8), ink, 2.2)
	elif kind == "list":
		draw_line(mid + Vector2(-9, -7), mid + Vector2(9, -7), ink, 2.2)
		draw_line(mid + Vector2(-9, 0), mid + Vector2(9, 0), ink, 2.2)
		draw_line(mid + Vector2(-9, 7), mid + Vector2(9, 7), ink, 2.2)
	elif kind == "gem":
		draw_colored_polygon(PackedVector2Array([
			mid + Vector2(0, -9),
			mid + Vector2(8, 0),
			mid + Vector2(0, 9),
			mid + Vector2(-8, 0),
		]), ink)
	else:
		draw_circle(mid, 6.0, ink)


func _star(mid: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var i := 0
	while i < 10:
		var ang := -PI * 0.5 + float(i) * PI / 5.0
		var rad := outer if i % 2 == 0 else inner
		pts.append(mid + Vector2(cos(ang), sin(ang)) * rad)
		i += 1
	return pts
