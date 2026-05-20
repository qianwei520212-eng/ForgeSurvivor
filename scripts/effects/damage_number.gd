extends Node2D
class_name DamageNumber

@export var lifetime: float = 0.68
@export var rise_distance: float = 46.0

@onready var label: Label = $Label

var age: float = 0.0
var start_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	start_position = position


func setup(world_position: Vector2, amount: float) -> void:
	global_position = world_position
	start_position = position
	var shown_amount: int = max(1, int(ceil(amount)))
	label.text = str(shown_amount)
	modulate = Color.WHITE


func _process(delta: float) -> void:
	age += delta
	var t: float = clamp(age / lifetime, 0.0, 1.0)
	position = start_position + Vector2(sin(t * PI) * 10.0, -rise_distance * t)
	modulate.a = 1.0 - t
	if age >= lifetime:
		queue_free()
