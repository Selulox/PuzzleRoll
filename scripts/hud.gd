extends CanvasLayer
@export var settings: GameSettings
@export var panel: Control
@export var title_label: Label
@export var seals_label: Label
@export var shield_label: Label
@export var shield_bar: ProgressBar
@export var help_label: Label
@export var timer_label: Label
@export var show_timer := true
@export var timer_format := "Time left %s"
@export var warning_color := Color(1.0, 0.35, 0.3)
@export var best_format := "   Best %s"
@export_group("Texts")
@export var cozy_title := "Cozy"
@export var cozy_goal := "Find the golden tile"
@export var level_format := "Level %d / %d"
@export var seals_format := "Orbs left: %d"

func set_shown(on: bool) -> void:
	panel.visible = on
	help_label.visible = on

func _clock(seconds: float) -> String:
	var total := ceili(seconds)
	return "%02d:%02d" % [total / 60, total % 60]

func update_timer(shown: bool, seconds: float, warning: int) -> void:
	timer_label.visible = shown and show_timer
	timer_label.text = timer_format % _clock(seconds)
	timer_label.modulate = warning_color if seconds <= warning else Color.WHITE
	if settings.best_time > 0.0 and title_label.text.begins_with(cozy_title):
		timer_label.text += best_format % _clock(settings.best_time)

func update_status(adventure: bool, level: int, total: int, orbs: int, cooldown: float, max_cooldown: float) -> void:
	title_label.text = level_format % [level, total] if adventure else cozy_title
	if settings:
		title_label.text += "   |   %d coins" % settings.coins
	seals_label.text = seals_format % orbs if adventure else cozy_goal
	shield_label.visible = adventure
	shield_bar.visible = adventure
	shield_label.text = "Shield ready (Space)" if cooldown == 0.0 else "Shield in %ds" % ceili(cooldown)
	shield_bar.value = 1.0 - cooldown / max_cooldown
