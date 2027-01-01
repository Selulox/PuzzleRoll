extends MeshInstance3D
@export var outlined := true
@export var outline: Material

func _ready() -> void:
	material_overlay = outline if outlined else null

@export var speed := 1.4
@export var hit_radius := 0.55
var from := Vector2i.ZERO
var to := Vector2i.ZERO
var progress := 1.0

func start(at: Vector2i) -> void:
	from = at
	to = at
	position = Vector3(at.x, 0.35, at.y)

func tick(delta: float, maze: Maze) -> void:
	progress += delta * speed
	if progress >= 1.0:
		var options: Array[Vector2i] = []
		for d in Maze.DIRS:
			if maze.open.has(to + d):
				options.append(to + d)
		if options.size() > 1:
			options.erase(from)
		from = to
		to = options.pick_random()
		progress = 0.0
	position = Vector3(from.x, 0.35, from.y).lerp(Vector3(to.x, 0.35, to.y), progress)
