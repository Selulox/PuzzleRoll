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
@export var effects: CanvasLayer
@export var audio: Node
@export var shop: Control
@export_group("Spawnable scenes")
@export var seal_scene: PackedScene
@export var exit_scene: PackedScene
@export var guardian_scene: PackedScene
@export var trap_scene: PackedScene
@export var hint_scene: PackedScene
@export_group("Mood")
@export var sun_color := Color("ffd9b0")
@export var shadow_distance := 80.0
@export_group("Impact")
@export var hit_shake := 0.45
@export var orb_shake := 0.1
@export var win_pause := 1.0
@export_group("Rules")
@export var coins_per_win := 1
@export var time_limit := 60.0
@export var countdown_in_adventure := false
@export var warning_seconds := 10
@export var cozy_size := 17
@export var total_levels := 50
@export var seal_count := 3
@export var progress_path := "user://save.cfg"

var mode := "cozy"
var level_no := 1
var playing := false
var maze_time := 0.0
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
	ball.shield_started.connect(audio.play.bind("shield"))
	ball.shield_ready.connect(audio.play.bind("ready"))
	ball.bumped.connect(audio.play.bind("bump"))
	shop.bought.connect(audio.play.bind("buy"))
	shop.denied.connect(audio.play.bind("denied"))
	shop.closed.connect(menu.open_menu)
	menu.shop_requested.connect(func():
		menu.hide()
		shop.open_shop())
	settings.load_file()
	menu.mode_chosen.connect(_start)
	menu.resume_requested.connect(_resume)
	menu.settings_requested.connect(func():
		menu.hide()
		settings_panel.open_panel())
	settings_panel.closed.connect(menu.open_menu)
	_build()
	hud.set_shown(false)
	menu.open_menu()

func _apply_settings() -> void:
	sun.shadow_enabled = settings.shadows
	ball.set_style(load(settings.equipped))
	audio.set_volumes(settings.music_volume, settings.effects_volume)

func _start(chosen: String) -> void:
	mode = chosen
	menu.hide()
	get_viewport().gui_release_focus()
	_build()
	_resume()

func _resume() -> void:
	menu.hide()
	get_viewport().gui_release_focus()
	hud.set_shown(true)
	playing = true

func _pause() -> void:
	playing = false
	audio.roll(0.0)
	hud.set_shown(false)
	menu.can_resume = true
	menu.open_menu()

func _spawn(scene: PackedScene, t: Vector2i, y: float) -> Node3D:
	var node: Node3D = scene.instantiate()
	node.position = Vector3(t.x, y, t.y)
	items.add_child(node)
	return node

func _build() -> void:
	maze_time = 0.0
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
	elif menu.visible and menu.can_resume and Input.is_action_just_pressed("menu"):
		_resume()
	camera_rig.track(ball.position, maze.size)

func _play(delta: float) -> void:
	if Input.is_action_just_pressed("menu"):
		_pause()
		return
	if Input.is_action_just_pressed("view"):
		settings.camera_view = (settings.camera_view + 1) % 3
		settings.apply()
		audio.play("camera")
	var adv := mode == "adventure"
	ball.tick(delta, maze, camera_rig.yaw(), adv)
	var timed := not adv or countdown_in_adventure
	if timed:
		var before := ceili(time_limit - maze_time)
		maze_time += delta
		var left := ceili(time_limit - maze_time)
		if left < before and left <= warning_seconds and left > 0:
			audio.play("click")
	var here := ball.tile()
	audio.roll(ball.velocity.length() / ball.speed)
	if seals.has(here):
		seals[here].queue_free()
		seals.erase(here)
		checkpoint = here
		effects.orb()
		audio.play("orb")
		if seals.is_empty():
			audio.play("unlock")
		camera_rig.shake(orb_shake)
		_clear_hints()

	var hurt := false
	for t in traps:
		var was_armed: bool = traps[t].visible
		traps[t].tick(delta)
		if traps[t].visible and not was_armed and t == traps.keys()[0]:
			audio.play("trap")
		hurt = hurt or (traps[t].visible and t == here)
	for g in guards:
		g.tick(delta, maze)
		hurt = hurt or g.position.distance_to(ball.position) < g.hit_radius
	if hurt and ball.shield == 0.0:
		ball.reset(checkpoint)
		ball.shield = ball.shield_time
		effects.hit()
		audio.play("hit")
		camera_rig.shake(hit_shake)

	if Input.is_action_just_pressed("hint"):
		audio.play("hint")
		if hints.is_empty():
			for t in maze.path(here, [goal] if seals.is_empty() else seals.keys()):
				hints.append(_spawn(hint_scene, t, 0.1))
		else:
			_clear_hints()

	exit_node.visible = seals.is_empty()
	if seals.is_empty() and here == goal:
		_win()
		return
	if timed and maze_time >= time_limit:
		audio.play("hit")
		effects.hit()
		camera_rig.shake(hit_shake)
		_build()
		return
	hud.update_timer(timed, maxf(time_limit - maze_time, 0.0), warning_seconds)
	hud.update_status(adv, level_no, total_levels, seals.size(), ball.cooldown, ball.shield_cooldown)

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
	playing = false
	settings.coins += coins_per_win
	if mode == "cozy" and (settings.best_time == 0.0 or maze_time < settings.best_time):
		settings.best_time = maze_time
	settings.save()
	audio.roll(0.0)
	audio.play("win")
	effects.win()
	camera_rig.shake(orb_shake)
	await get_tree().create_timer(win_pause).timeout
	_build()
	playing = true
