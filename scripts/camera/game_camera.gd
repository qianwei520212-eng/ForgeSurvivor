extends Camera2D
class_name GameCamera

var shake_time: float = 0.0
var shake_duration: float = 0.0
var shake_strength: float = 0.0


func shake(strength: float, duration: float) -> void:
	shake_strength = max(shake_strength, strength)
	shake_duration = max(shake_duration, duration)
	shake_time = max(shake_time, duration)


func _process(delta: float) -> void:
	if shake_time <= 0.0:
		offset = Vector2.ZERO
		return
	shake_time = max(0.0, shake_time - delta)
	var falloff: float = shake_time / max(0.001, shake_duration)
	var amount: float = shake_strength * falloff
	offset = Vector2(
		randf_range(-amount, amount),
		randf_range(-amount, amount)
	)
	if shake_time <= 0.0:
		offset = Vector2.ZERO
