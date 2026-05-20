extends Node2D
class_name DeathBurst

@export var lifetime: float = 0.55
@export var particle_count: int = 18

var age: float = 0.0
var particle_directions: Array[Vector2] = []
var particle_speeds: Array[float] = []
var particle_radii: Array[float] = []
var particle_colors: Array[Color] = []


func _ready() -> void:
	for index: int in range(particle_count):
		var angle: float = randf() * TAU
		var direction: Vector2 = Vector2(cos(angle), sin(angle))
		var speed: float = randf_range(70.0, 170.0)
		var radius: float = randf_range(2.5, 5.5)
		var color: Color = Color(1.0, randf_range(0.25, 0.7), 0.12, 1.0)
		particle_directions.append(direction)
		particle_speeds.append(speed)
		particle_radii.append(radius)
		particle_colors.append(color)


func setup(world_position: Vector2) -> void:
	global_position = world_position
	queue_redraw()


func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t: float = clamp(age / lifetime, 0.0, 1.0)
	var alpha: float = 1.0 - t
	draw_arc(Vector2.ZERO, lerp(6.0, 42.0, t), 0.0, TAU, 48, Color(1.0, 0.62, 0.18, 0.6 * alpha), 3.0, true)
	for index: int in range(particle_directions.size()):
		var direction: Vector2 = particle_directions[index]
		var speed: float = particle_speeds[index]
		var radius: float = particle_radii[index] * alpha
		var color: Color = particle_colors[index]
		color.a = alpha
		draw_circle(direction * speed * age, radius, color)
