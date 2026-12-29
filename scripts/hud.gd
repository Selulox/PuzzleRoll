extends CanvasLayer

@export var label: Label

func show_text(text: String) -> void:
	label.text = text
