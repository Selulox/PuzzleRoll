extends MeshInstance3D

@export var height := 0.35

func place(tile: Vector2i, material: Material) -> void:
	position = Vector3(tile.x, height, tile.y)
	material_override = material
