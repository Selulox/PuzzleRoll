extends CanvasLayer
@export var flash: ColorRect
@export var hit_color := Color(1.0, 0.1, 0.1, 0.9)
@export var orb_color := Color(0.3, 0.95, 1.0, 0.6)
@export var win_color := Color(1.0, 0.82, 0.3, 0.8)
@export var fade_time := 0.6
var tween: Tween

func hit() -> void:
	_play(hit_color)

func orb() -> void:
	_play(orb_color)

func win() -> void:
	_play(win_color)

func _play(color: Color) -> void:
	if tween:
		tween.kill()
	flash.color = color
	flash.modulate.a = 1.0
	tween = create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, fade_time)
