extends MeshInstance3D
@export var outlined := true
@export var outline: Material

func _ready() -> void:
	material_overlay = outline if outlined else null

@export var spin_speed := 2.0

func _process(delta: float) -> void:
	rotate_y(spin_speed * delta)
