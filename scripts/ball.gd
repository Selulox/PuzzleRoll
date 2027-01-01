class_name Ball extends Node3D
@export var visual: MeshInstance3D
@export var bubble: MeshInstance3D
@export var outlined := true
@export var outline: Material
@export var ring: MeshInstance3D
@export var bump_speed := 2.0
signal shield_started
signal shield_ready
signal bumped
@export var speed := 5.0
@export var acceleration := 8.0
@export var radius := 0.3
@export var shield_time := 2.0
@export var shield_cooldown := 7.0
var velocity := Vector3.ZERO
var shield := 0.0
var cooldown := 0.0

func _ready() -> void:
	visual.material_overlay = outline if outlined else null

func set_style(style: BallStyle) -> void:
	for part in [[visual, style.color], [ring, style.ring_color]]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = part[1]
		mat.metallic = style.metallic
		mat.roughness = style.roughness
		mat.emission_enabled = style.glow > 0.0
		mat.emission = part[1]
		mat.emission_energy_multiplier = style.glow
		part[0].material_override = mat

func tile() -> Vector2i:
	return Vector2i(roundi(position.x), roundi(position.z))

func reset(at: Vector2i) -> void:
	position = Vector3(at.x, radius, at.y)
	velocity = Vector3.ZERO

func tick(delta: float, maze: Maze, yaw: float, can_shield: bool) -> void:
	var was_cooling := cooldown > 0.0
	cooldown = maxf(cooldown - delta, 0.0)
	if was_cooling and cooldown == 0.0 and can_shield:
		shield_ready.emit()
	shield = maxf(shield - delta, 0.0)
	if can_shield and cooldown == 0.0 and Input.is_action_just_pressed("shield"):
		shield = shield_time
		cooldown = shield_cooldown
		shield_started.emit()
	bubble.visible = shield > 0.0
	var stick := Input.get_vector("left", "right", "up", "down")
	velocity = velocity.lerp(Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, yaw) * speed, 1.0 - exp(-acceleration * delta))
	var p := Vector2(position.x, position.z) + Vector2(velocity.x, velocity.z) * delta
	var base := Vector2i(p.round())
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			var t := base + Vector2i(dx, dy)
			if maze.open.has(t):
				continue
			var near := p.clamp(Vector2(t) - Vector2(0.5, 0.5), Vector2(t) + Vector2(0.5, 0.5))
			var diff := p - near
			if diff.length() < radius and diff.length() > 0.0001:
				var n := diff.normalized()
				p = near + n * radius
				var into := Vector2(velocity.x, velocity.z).dot(n)
				if into < 0.0:
					if into < -bump_speed:
						bumped.emit()
					velocity -= Vector3(n.x, 0, n.y) * into
	var moved := Vector3(p.x, radius, p.y) - position
	position += moved
	if moved.length() > 0.001:
		visual.global_rotate(Vector3.UP.cross(moved).normalized(), moved.length() / radius)
