extends WeaponBase
class_name RedLaserWeapon

var current_target: Enemy


func _ready() -> void:
	weapon_id = "red_laser"
	display_name_key = "WEAPON_RED_LASER"
	damage = 18.0
	cooldown = 0.1
	range = 430.0


func _process(delta: float) -> void:
	if controller == null:
		return
	current_target = controller.get_nearest_enemy(range)
	if current_target != null and is_instance_valid(current_target):
		current_target.take_damage(damage * controller.get_damage_multiplier() * delta)
	queue_redraw()


func _apply_level_bonus() -> void:
	damage *= 1.22
	range += 42.0
	cooldown = max(0.05, cooldown * 0.96)


func _draw() -> void:
	if current_target == null or not is_instance_valid(current_target):
		return
	var target_position: Vector2 = to_local(current_target.global_position)
	draw_line(Vector2.ZERO, target_position, Color(1.0, 0.08, 0.02, 0.88), 5.0, true)
	draw_line(Vector2.ZERO, target_position, Color(1.0, 0.72, 0.18, 0.92), 1.5, true)
