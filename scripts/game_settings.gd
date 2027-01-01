class_name GameSettings extends Resource
@export var coins := 0
@export var best_time := 0.0
@export var equipped := "res://styles/rose.tres"
@export var owned: Array = ["res://styles/rose.tres"]
@export_range(0.0, 1.0) var music_volume := 0.6
@export_range(0.0, 1.0) var effects_volume := 0.8
@export_enum("Isometric", "Follow", "Top-down") var camera_view := 0
@export var shadows := true
@export var fullscreen := false
@export var save_path := "user://settings.cfg"
const KEYS := ["best_time", "coins", "equipped", "owned", "music_volume", "effects_volume", "camera_view", "shadows", "fullscreen"]

func load_file() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		for k in KEYS:
			set(k, cfg.get_value("settings", k, get(k)))
	apply()

func save() -> void:
	var cfg := ConfigFile.new()
	for k in KEYS:
		cfg.set_value("settings", k, get(k))
	cfg.save(save_path)

func apply() -> void:
	save()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	emit_changed()
