extends MeshInstance3D

@export var pulse := 0.1

func _process(_delta: float) -> void:
	scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() / 200.0) * pulse)
