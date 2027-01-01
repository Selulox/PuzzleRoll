extends Control
@export var settings: GameSettings
@export var music_slider: HSlider
@export var effects_slider: HSlider
@export var view_option: OptionButton
@export var shadows_check: CheckButton
@export var fullscreen_check: CheckButton
@export var back_button: Button
signal closed

func _ready() -> void:
	for n in ["Isometric", "Follow", "Top-down"]:
		view_option.add_item(n)
	music_slider.value_changed.connect(func(v): _change("music_volume", v))
	effects_slider.value_changed.connect(func(v): _change("effects_volume", v))
	view_option.item_selected.connect(func(i): _change("camera_view", i))
	shadows_check.toggled.connect(func(on): _change("shadows", on))
	fullscreen_check.toggled.connect(func(on): _change("fullscreen", on))
	back_button.pressed.connect(func():
		hide()
		closed.emit())

func open_panel() -> void:
	music_slider.set_value_no_signal(settings.music_volume)
	effects_slider.set_value_no_signal(settings.effects_volume)
	view_option.select(settings.camera_view)
	shadows_check.set_pressed_no_signal(settings.shadows)
	fullscreen_check.set_pressed_no_signal(settings.fullscreen)
	show()
	back_button.grab_focus()

func _change(key: String, value: Variant) -> void:
	settings.set(key, value)
	settings.apply()
