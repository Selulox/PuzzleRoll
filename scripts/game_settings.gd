class_name GameSettings extends Resource

@export var ball_color := Color("ff7a90")
@export_enum("Isometric", "Follow", "Top-down") var camera_view := 0
@export var shadows := true
@export var fullscreen := false
@export var save_path := "user://settings.cfg"

const KEYS := ["ball_color", "camera_view", "shadows", "fullscreen"]

func load_file() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		for k in KEYS:
			set(k, cfg.get_value("settings", k, get(k)))
	apply()

func apply() -> void:
	var cfg := ConfigFile.new()
	for k in KEYS:
		cfg.set_value("settings", k, get(k))
	cfg.save(save_path)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	emit_changed()
