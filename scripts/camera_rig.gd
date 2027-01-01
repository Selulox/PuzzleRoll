class_name CameraRig extends Node3D
@export var camera: Camera3D
@export var settings: GameSettings
@export var angles: Array[Vector3] = [Vector3(-50, 45, 0), Vector3(-60, 0, 0), Vector3(-90, 0, 0)]
@export var zooms: Array[float] = [1.25, 1.0, 1.15]
@export var follow_distance := 9.0
@export var shake_fade := 3.0
var shake_power := 0.0

func shake(power: float) -> void:
	shake_power = power

func _process(delta: float) -> void:
	shake_power = move_toward(shake_power, 0.0, shake_fade * delta)
	camera.h_offset = randf_range(-shake_power, shake_power)
	camera.v_offset = randf_range(-shake_power, shake_power)

func yaw() -> float:
	return deg_to_rad(angles[settings.camera_view].y)

func track(ball_position: Vector3, maze_size: int) -> void:
	var v := settings.camera_view
	var mid := Vector3((maze_size - 1) / 2.0, 0, (maze_size - 1) / 2.0)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE if v == 1 else Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees = angles[v]
	camera.size = maze_size * zooms[v]
	camera.position = (ball_position if v == 1 else mid) + camera.basis.z * (follow_distance if v == 1 else 40.0)
