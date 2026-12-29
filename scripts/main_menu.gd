extends Control

@export var cozy_button: Button
@export var adventure_button: Button
@export var settings_button: Button
signal mode_chosen(mode: String)
signal settings_requested

func _ready() -> void:
	cozy_button.pressed.connect(func(): mode_chosen.emit("cozy"))
	adventure_button.pressed.connect(func(): mode_chosen.emit("adventure"))
	settings_button.pressed.connect(func(): settings_requested.emit())

func open_menu() -> void:
	show()
	cozy_button.grab_focus()
