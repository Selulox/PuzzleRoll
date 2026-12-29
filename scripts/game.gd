extends Node3D

@export var settings: GameSettings
@export_group("Parts in this scene")
@export var maze: Maze
@export var ball: Ball
@export var camera_rig: CameraRig
@export var hud: CanvasLayer
@export var menu: Control
@export var settings_panel: Control
@export var items: Node3D
@export var sun: DirectionalLight3D
@export_group("Spawnable scenes")
@export var seal_scene: PackedScene
@export var exit_scene: PackedScene
@export var guardian_scene: PackedScene
@export var trap_scene: PackedScene
@export var hint_scene: PackedScene
@export_group("Mood")
@export var sun_color := Color("ffd9b0")
@export var shadow_distance := 80.0
@export_group("Rules")
@export var cozy_size := 17
@export var total_levels := 50
@export var seal_count := 3
@export var progress_path := "user://save.cfg"

var mode := "cozy"
var level_no := 1
var playing := false
var seals := {}
var traps := {}
var guards: Array = []
var hints: Array = []
var goal := Vector2i.ZERO
var checkpoint := Vector2i.ONE
var exit_node: Node3D

func _ready() -> void:
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_color = sun_color
	sun.directional_shadow_max_distance = shadow_distance
	var cfg := ConfigFile.new()
	if cfg.load(progress_path) == OK:
		level_no = cfg.get_value("game", "level", 1)
	settings.changed.connect(_apply_settings)
	settings.load_file()
	menu.mode_chosen.connect(_start)
	menu.settings_requested.connect(func():
		menu.hide()
		settings_panel.open_panel())
	settings_panel.closed.connect(menu.open_menu)
	_build()
	menu.open_menu()

func _apply_settings() -> void:
	sun.shadow_enabled = settings.shadows
	ball.set_color(settings.ball_color)

func _start(chosen: String) -> void:
	mode = chosen
	menu.hide()
	get_viewport().gui_release_focus()
	_build()
	playing = true

func _spawn(scene: PackedScene, t: Vector2i, y: float) -> Node3D:
	var node: Node3D = scene.instantiate()
	node.position = Vector3(t.x, y, t.y)
	items.add_child(node)
	return node

func _build() -> void:
	for c in items.get_children():
		c.queue_free()
	seals.clear()
	traps.clear()
	guards.clear()
	hints.clear()
	var adv := mode == "adventure"
	var size := 11 + 2 * int((level_no - 1) / 5.0) if adv else cozy_size
	maze.generate(size, 0.12 if adv else 0.03, int((level_no - 1) / 10.0) if adv else 0)
	goal = Vector2i(size - 2, size - 2)
	checkpoint = Vector2i.ONE
	ball.reset(checkpoint)
	ball.shield = 0.0
	ball.cooldown = 0.0
	exit_node = _spawn(exit_scene, goal, 0.06)
	if not adv:
		return
	var far: Array = maze.open.keys().filter(func(t): return t.x + t.y > 8 and t != goal)
	far.shuffle()
	for i in seal_count:
		var t: Vector2i = far.pop_back()
		seals[t] = _spawn(seal_scene, t, 0.35)
	for i in mini(1 + int(level_no / 6.0), 7):
		var guard := _spawn(guardian_scene, Vector2i.ZERO, 0.35)
		guard.start(far.pop_back())
		guard.speed += level_no * 0.02
		guards.append(guard)
	if level_no > 3:
		for i in mini(int(level_no / 3.0), 10):
			var t: Vector2i = far.pop_back()
			traps[t] = _spawn(trap_scene, t, 0.02)

func _process(delta: float) -> void:
	delta = minf(delta, 1.0 / 30.0)
	if playing:
		_play(delta)
	camera_rig.track(ball.position, maze.size)

func _play(delta: float) -> void:
	if Input.is_action_just_pressed("menu"):
		playing = false
		hud.show_text("")
		menu.open_menu()
		return
	if Input.is_action_just_pressed("view"):
		settings.camera_view = (settings.camera_view + 1) % 3
		settings.apply()
	var adv := mode == "adventure"
	ball.tick(delta, maze, camera_rig.yaw(), adv)
	var here := ball.tile()
	if seals.has(here):
		seals[here].queue_free()
		seals.erase(here)
		checkpoint = here
		_clear_hints()

	var hurt := false
	for t in traps:
		traps[t].tick(delta)
		hurt = hurt or (traps[t].visible and t == here)
	for g in guards:
		g.tick(delta, maze)
		hurt = hurt or g.position.distance_to(ball.position) < g.hit_radius
	if hurt and ball.shield == 0.0:
		ball.reset(checkpoint)
		ball.shield = ball.shield_time

	if Input.is_action_just_pressed("hint"):
		if hints.is_empty():
			for t in maze.path(here, [goal] if seals.is_empty() else seals.keys()):
				hints.append(_spawn(hint_scene, t, 0.1))
		else:
			_clear_hints()

	exit_node.visible = seals.is_empty()
	if seals.is_empty() and here == goal:
		_win()
		return
	var text := "Cozy  |  Find the golden tile"
	if adv:
		text = "Level %d  |  Seals left: %d  |  Shield: %s" % [level_no, seals.size(), "ready" if ball.cooldown == 0.0 else "%ds" % ceili(ball.cooldown)]
	hud.show_text(text + "  |  H: hint  C: camera  Esc: menu")

func _clear_hints() -> void:
	for h in hints:
		h.queue_free()
	hints.clear()

func _win() -> void:
	if mode == "adventure":
		level_no = level_no % total_levels + 1
		var cfg := ConfigFile.new()
		cfg.set_value("game", "level", level_no)
		cfg.save(progress_path)
	_build()
