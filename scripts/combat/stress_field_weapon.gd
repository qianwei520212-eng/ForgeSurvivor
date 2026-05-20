extends WeaponBase
class_name StressFieldWeapon

@export var inner_radius: float = 34.0

var tick_timer: float = 0.0
var pulse_time: float = 0.0
var pulse_duration: float = 0.18


func _ready() -> void:
	weapon_id = "stress_field"
	display_name_key = "WEAPON_STRESS_FIELD"
	damage = 5.0
	cooldown = 0.35
	range = 115.0


func _process(delta: float) -> void:
	if controller == null:
		return
	tick_timer -= delta
	if tick_timer <= 0.0:
		_apply_field_damage()
		tick_timer = cooldown
	pulse_time = max(0.0, pulse_time - delta)
	queue_redraw()


func _apply_field_damage() -> void:
	pulse_time = pulse_duration
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Enemy = node as Enemy
		if enemy == null or not is_instance_valid(enemy):
			continue
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance <= range and distance >= inner_radius:
			enemy.take_damage(damage * controller.get_damage_multiplier())


func _apply_level_bonus() -> void:
	damage *= 1.18
	cooldown = max(0.16, cooldown * 0.94)
	range += 16.0
	inner_radius = max(18.0, inner_radius - 1.5)


func _draw() -> void:
	var alpha: float = 0.18
	if pulse_time > 0.0:
		alpha = 0.34 * (pulse_time / pulse_duration)
	draw_arc(Vector2.ZERO, range, 0.0, TAU, 96, Color(0.35, 1.0, 0.62, 0.9), 2.0, true)
	draw_circle(Vector2.ZERO, range, Color(0.16, 0.95, 0.50, alpha))
	draw_arc(Vector2.ZERO, inner_radius, 0.0, TAU, 64, Color(0.12, 0.72, 0.34, 0.65), 1.5, true)
