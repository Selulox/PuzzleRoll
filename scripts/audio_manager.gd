extends Node
@export var music_name := "music"
@export var roll_name := "roll"
@export var roll_volume_db := -8.0

func _ready() -> void:
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for player in get_children():
		player.bus = "Music" if player.name == music_name else "SFX"
	get_node(music_name).finished.connect(get_node(music_name).play)
	get_node(music_name).play()
	get_tree().node_added.connect(_hook)
	for button in get_tree().root.find_children("*", "BaseButton", true, false):
		_hook(button)

func _hook(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(play.bind("click"))
		node.focus_entered.connect(play.bind("focus"))
		node.mouse_entered.connect(play.bind("focus"))

func play(sound: String) -> void:
	get_node(sound).play()

func roll(amount: float) -> void:
	var player: AudioStreamPlayer = get_node(roll_name)
	if amount < 0.1:
		player.stop()
		return
	player.volume_db = roll_volume_db + linear_to_db(amount)
	if not player.playing:
		player.play()

func set_volumes(music: float, effects: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(music))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(effects))
