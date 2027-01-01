extends Control
@export var settings: GameSettings
@export var styles: Array[BallStyle] = []
@export var coins_label: Label
@export var list: VBoxContainer
@export var back_button: Button
@export var button_height := 52.0
signal closed
signal bought
signal denied
var buttons: Array[Button] = []

func _ready() -> void:
	for style in styles:
		var button := Button.new()
		button.custom_minimum_size.y = button_height
		button.add_theme_color_override("font_color", style.color.lightened(0.3))
		button.pressed.connect(_choose.bind(style))
		list.add_child(button)
		buttons.append(button)
	back_button.pressed.connect(func():
		hide()
		closed.emit())

func open_shop() -> void:
	_refresh()
	show()
	back_button.grab_focus()

func _refresh() -> void:
	coins_label.text = "Coins: %d" % settings.coins
	for i in styles.size():
		var path := styles[i].resource_path
		var state := "%d coins" % styles[i].price
		if path == settings.equipped:
			state = "Equipped"
		elif path in settings.owned:
			state = "Equip"
		buttons[i].text = "%s  -  %s" % [styles[i].title, state]

func _choose(style: BallStyle) -> void:
	var path := style.resource_path
	if not path in settings.owned:
		if settings.coins < style.price:
			denied.emit()
			return
		settings.coins -= style.price
		settings.owned.append(path)
		bought.emit()
	settings.equipped = path
	settings.apply()
	_refresh()
