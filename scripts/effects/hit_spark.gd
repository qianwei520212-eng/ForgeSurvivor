extends Node2D
class_name HitSpark

@export var lifetime: float = 0.18

var age: float = 0.0
var spark_color: Color = Color(1.0, 0.9, 0.35, 1.0)


func setup(world_position: Vector2, color: Color = Color(1.0, 0.9, 0.35, 1.0)) -> void:
	global_position = world_position
	spark_color = color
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
	var size: float = lerp(4.0, 18.0, t)
	var color: Color = Color(spark_color.r, spark_color.g, spark_color.b, alpha)
	draw_line(Vector2(-size, 0.0), Vector2(size, 0.0), color, 2.0, true)
	draw_line(Vector2(0.0, -size), Vector2(0.0, size), color, 2.0, true)
	draw_arc(Vector2.ZERO, size * 0.7, 0.0, TAU, 24, color, 2.0, true)
