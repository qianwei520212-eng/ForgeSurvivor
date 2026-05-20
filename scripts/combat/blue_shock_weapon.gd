extends WeaponBase
class_name BlueShockWeapon

@export var explosion_radius: float = 78.0

var cooldown_left: float = 0.8
var impact_time: float = 0.0
var impact_duration: float = 0.24
var impact_global_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	weapon_id = "blue_shock"
	display_name_key = "WEAPON_BLUE_SHOCK"
	damage = 18.0
	cooldown = 2.6
	range = 360.0


func _process(delta: float) -> void:
	if controller == null:
		return
	cooldown_left -= delta
	if cooldown_left <= 0.0:
		var target: Enemy = controller.get_nearest_enemy(range)
		if target != null:
			_strike(target.global_position)
			cooldown_left = cooldown
	impact_time = max(0.0, impact_time - delta)
	queue_redraw()


func _strike(center: Vector2) -> void:
	impact_global_position = center
	impact_time = impact_duration
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Enemy = node as Enemy
		if enemy == null or not is_instance_valid(enemy):
			continue
		if enemy.global_position.distance_to(center) <= explosion_radius:
			enemy.take_damage(damage * controller.get_damage_multiplier())


func _apply_level_bonus() -> void:
	damage *= 1.22
	cooldown = max(0.75, cooldown * 0.90)
	range += 26.0
	explosion_radius += 12.0


func _draw() -> void:
	if impact_time <= 0.0:
		return
	var alpha: float = impact_time / impact_duration
	var center: Vector2 = to_local(impact_global_position)
	draw_circle(center, explosion_radius * (1.2 - alpha * 0.2), Color(0.12, 0.58, 1.0, 0.16 * alpha))
	draw_arc(center, explosion_radius, 0.0, TAU, 64, Color(0.42, 0.82, 1.0, 0.9 * alpha), 4.0, true)
	draw_circle(center, 10.0, Color(0.78, 0.94, 1.0, 0.8 * alpha))
