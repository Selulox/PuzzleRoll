extends Control
@export var main_box: Control
@export var modes_box: Control
@export var resume_button: Button
@export var play_button: Button
@export var shop_button: Button
@export var settings_button: Button
@export var quit_button: Button
@export var cozy_button: Button
@export var adventure_button: Button
@export var back_button: Button
signal mode_chosen(mode: String)
signal settings_requested
signal shop_requested
signal resume_requested
var can_resume := false

func _ready() -> void:
	resume_button.pressed.connect(func(): resume_requested.emit())
	play_button.pressed.connect(_show_modes)
	shop_button.pressed.connect(func(): shop_requested.emit())
	settings_button.pressed.connect(func(): settings_requested.emit())
	quit_button.pressed.connect(func(): get_tree().quit())
	cozy_button.pressed.connect(func(): mode_chosen.emit("cozy"))
	adventure_button.pressed.connect(func(): mode_chosen.emit("adventure"))
	back_button.pressed.connect(open_menu)

func open_menu() -> void:
	show()
	main_box.show()
	modes_box.hide()
	resume_button.visible = can_resume
	(resume_button if can_resume else play_button).grab_focus()

func _show_modes() -> void:
	main_box.hide()
	modes_box.show()
	cozy_button.grab_focus()
