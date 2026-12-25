extends Node

const PATH := "user://prefs.cfg"

var shake: float = 1.0
var sfx: float = 1.0
var music: float = 1.0
var voice: float = 1.0
var numbers: bool = true


func _ready() -> void:
	load_prefs()


func load_prefs() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	shake = clampf(float(cfg.get_value("feel", "shake", 1.0)), 0.0, 1.0)
	sfx = clampf(float(cfg.get_value("feel", "sfx", 1.0)), 0.0, 1.0)
	music = clampf(float(cfg.get_value("feel", "music", 1.0)), 0.0, 1.0)
	voice = clampf(float(cfg.get_value("feel", "voice", 1.0)), 0.0, 1.0)
	numbers = bool(cfg.get_value("feel", "numbers", true))


func save_prefs() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("feel", "shake", shake)
	cfg.set_value("feel", "sfx", sfx)
	cfg.set_value("feel", "music", music)
	cfg.set_value("feel", "voice", voice)
	cfg.set_value("feel", "numbers", numbers)
	cfg.save(PATH)


func scaled_db(base: float, amount: float) -> float:
	if amount <= 0.001:
		return -80.0
	return base + linear_to_db(amount)


func sfx_db(base: float) -> float:
	return scaled_db(base, sfx)


func music_db(base: float) -> float:
	return scaled_db(base, music)


func voice_db(base: float) -> float:
	return scaled_db(base, voice)
