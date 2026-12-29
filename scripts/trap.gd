extends MeshInstance3D

@export var safe_time := 2.0
@export var armed_time := 2.0
var clock := 0.0

func tick(delta: float) -> void:
	clock = fmod(clock + delta, safe_time + armed_time)
	visible = clock > safe_time
