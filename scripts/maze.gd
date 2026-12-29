class_name Maze extends Node3D

@export var wall_scene: PackedScene
@export var floor_scene: PackedScene
@export var wall_material: ShaderMaterial
@export var wall_colors: Array[Color] = [Color("5fb8a5"), Color("d98c5f"), Color("7f8fe0"), Color("c46fa8"), Color("8fae58")]
const DIRS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
var open := {}
var size := 17

func generate(new_size: int, loops: float, region: int) -> void:
	for c in get_children():
		c.queue_free()
	size = new_size
	open = {Vector2i.ONE: true}
	var stack: Array[Vector2i] = [Vector2i.ONE]
	while not stack.is_empty():
		var c: Vector2i = stack.back()
		var next: Array[Vector2i] = []
		for d in DIRS:
			var n: Vector2i = c + d * 2
			if n.x > 0 and n.y > 0 and n.x < size and n.y < size and not open.has(n):
				next.append(n)
		if next.is_empty():
			stack.pop_back()
			continue
		var pick: Vector2i = next.pick_random()
		open[(c + pick) / 2] = true
		open[pick] = true
		stack.append(pick)
	for x in range(1, size - 1):
		for y in range(1, size - 1):
			if (x + y) % 2 == 1 and randf() < loops:
				open[Vector2i(x, y)] = true
	var mat: ShaderMaterial = wall_material.duplicate()
	mat.set_shader_parameter("base_color", wall_colors[region % wall_colors.size()])
	for x in size:
		for y in size:
			var t := Vector2i(x, y)
			if open.has(t):
				var tile: Node3D = floor_scene.instantiate()
				tile.position = Vector3(x, -0.05, y)
				add_child(tile)
			else:
				var wall := wall_scene.instantiate()
				add_child(wall)
				wall.place(t, mat)

func path(start: Vector2i, targets: Array) -> Array[Vector2i]:
	var came := {start: start}
	var queue: Array[Vector2i] = [start]
	var result: Array[Vector2i] = []
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c in targets:
			while c != start:
				result.append(c)
				c = came[c]
			break
		for d in DIRS:
			var n: Vector2i = c + d
			if open.has(n) and not came.has(n):
				came[n] = c
				queue.append(n)
	return result
