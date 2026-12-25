extends Node2D

const FirePuff = preload("res://scripts/fire_puff.gd")
const SPIKES := 18

var progress := 0.0
var sink := 0.0
var keep_ground := false
var _spikes: Array[Node2D] = []
var _grounds: Array[GPUParticles2D] = []
var _embers: Array[GPUParticles2D] = []
var _popped: Array[bool] = []


func _ready() -> void:
	_build()


func _build() -> void:
	if not _spikes.is_empty():
		return
	var i := 0
	while i < SPIKES:
		var spike := Node2D.new()
		spike.z_as_relative = false
		spike.z_index = 480
		var flame := FirePuff.flame(14, 1.15, 14.0)
		flame.position = Vector2(0, -10)
		spike.add_child(flame)
		spike.add_child(FirePuff.sparks(4))
		spike.add_child(FirePuff.smoke(6))
		var bits := FirePuff.embers(5)
		bits.set_meta("ember", true)
		spike.add_child(bits)
		add_child(spike)
		_spikes.append(spike)
		_embers.append(bits)
		_popped.append(false)
		var coal := FirePuff.flame(12, 1.25, 22.0)
		coal.z_as_relative = false
		coal.z_index = 460
		coal.scale = Vector2(1.15, 0.72)
		coal.emitting = false
		add_child(coal)
		_grounds.append(coal)
		i += 1


func place(from_x: float, to_x: float, y: float) -> void:
	_build()
	var i := 0
	while i < SPIKES:
		var t := float(i) / float(SPIKES - 1)
		var at := Vector2(lerpf(from_x, to_x, t), y)
		_spikes[i].position = at
		_grounds[i].position = at + Vector2(0, 6)
		i += 1
	queue_redraw()


func show_state(wave: float, drop: float, ground: bool) -> void:
	progress = clampf(wave, 0.0, 1.0)
	sink = clampf(drop, 0.0, 1.0)
	keep_ground = ground


func _process(_delta: float) -> void:
	var i := 0
	while i < SPIKES:
		var h := _height(i)
		var spike := _spikes[i]
		var rise := _rise(i) * h
		spike.scale = Vector2(lerpf(0.72, 1.05, h), maxf(rise, 0.001) * 2.35)
		spike.position.y = _grounds[i].position.y - 8.0 + (1.0 - h) * 22.0
		spike.visible = h > 0.04
		var flame_on := h > 0.16
		for child in spike.get_children():
			if child is GPUParticles2D and not bool(child.get_meta("ember", false)):
				child.emitting = flame_on
		if h > 0.28 and not _popped[i]:
			_popped[i] = true
			_embers[i].restart()
			_embers[i].emitting = true
		if h < 0.05:
			_popped[i] = false
		var coal := _grounds[i]
		coal.emitting = keep_ground or h > 0.4
		i += 1
	queue_redraw()


func _rise(i: int) -> float:
	var wave := 0.82 + 0.38 * absf(sin(float(i) * 1.7))
	if i % 3 == 0:
		wave += 0.22
	return wave


func _height(i: int) -> float:
	var order := float(i) / float(SPIKES - 1)
	var local := progress * 1.22 - order * 0.92
	if sink > 0.0:
		var back := float(SPIKES - 1 - i) / float(SPIKES - 1)
		var down := sink * 1.25 - back * 0.9
		if down > 0.0:
			local = 1.0 - down
	local = clampf(local, 0.0, 1.0)
	if local <= 0.0:
		return 0.0
	if local < 0.36:
		return local / 0.36 * 1.18
	return lerpf(1.18, 1.0, (local - 0.36) / 0.64)


func _draw() -> void:
	if _spikes.is_empty():
		return
	var i := 0
	var shown := 0.0
	var first := -1
	var last := -1
	while i < SPIKES:
		var h := _height(i)
		shown = maxf(shown, h)
		if h > 0.08 or keep_ground:
			if first < 0:
				first = i
			last = i
			var at := _grounds[i].position
			var a := 0.72 if keep_ground else h
			_tongue(at, h if h > 0.08 else 0.45, a, i)
		i += 1
	if shown < 0.05 and not keep_ground:
		return
	if first < 0 or last < 0:
		return
	var a0 := _grounds[first].position
	var a1 := _grounds[last].position
	var band := 0.62 if keep_ground else shown * 0.55
	draw_line(a0 + Vector2(0, 10), a1 + Vector2(0, 10), Color(0.08, 0.02, 0.01, band), 22.0)
	draw_line(a0 + Vector2(0, 6), a1 + Vector2(0, 6), Color(0.72, 0.18, 0.04, band * 0.85), 12.0)
	draw_line(a0 + Vector2(0, 2), a1 + Vector2(0, 2), Color(1.0, 0.62, 0.16, band * 0.7), 5.0)


func _tongue(at: Vector2, h: float, a: float, i: int) -> void:
	var tall := (38.0 + 26.0 * _rise(i)) * clampf(h, 0.2, 1.2)
	var wide := 16.0 + 6.0 * absf(sin(float(i) * 0.9))
	var lean := sin(float(i) * 1.3) * 8.0
	var tip := at + Vector2(lean, -tall)
	var left := at + Vector2(-wide, 4.0)
	var right := at + Vector2(wide, 4.0)
	draw_colored_polygon(PackedVector2Array([left, tip, right]), Color(0.85, 0.18, 0.04, 0.55 * a))
	var mid := at + Vector2(lean * 0.4, -tall * 0.62)
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-wide * 0.45, 2.0),
		mid,
		at + Vector2(wide * 0.45, 2.0),
	]), Color(1.0, 0.72, 0.18, 0.7 * a))
	draw_circle(at + Vector2(lean * 0.2, -tall * 0.28), 5.0, Color(1.0, 0.92, 0.55, 0.55 * a))
	draw_circle(at + Vector2(lean + 6.0, -tall - 10.0), 11.0, Color(0.08, 0.07, 0.07, 0.42 * a))
	draw_circle(at + Vector2(lean - 8.0, -tall - 22.0), 8.0, Color(0.1, 0.09, 0.09, 0.32 * a))
	draw_line(at + Vector2(-18, 3), at + Vector2(20, 6), Color(0.18, 0.03, 0.01, 0.8 * a), 3.0)
