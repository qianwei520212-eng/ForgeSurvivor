extends RefCounted
class_name UpgradeEffectApplier


static func apply_upgrade(player: Player, upgrade: Dictionary) -> void:
	_apply_effect_id(player, str(upgrade.get("effect_id", "")), float(upgrade.get("value", 0.0)))
	var extra_effects: Array = upgrade.get("extra_effects", []) as Array
	for extra_effect: Dictionary in extra_effects:
		_apply_effect_id(player, str(extra_effect.get("effect_id", "")), float(extra_effect.get("value", 0.0)))
	var effects: Array = upgrade.get("effects", []) as Array
	for effect: Dictionary in effects:
		_apply_effect(player, effect)


static func _apply_effect_id(player: Player, effect_id: String, value: float) -> void:
	if effect_id.is_empty():
		return
	match effect_id:
		"player_damage_multiplier":
			player.damage_multiplier *= value
		"player_max_health":
			player.max_health += value
			player.health = min(player.max_health, player.health + value)
		"player_heal":
			player.health = min(player.max_health, player.health + value)
		"player_move_speed":
			player.move_speed += value
		"player_pickup_radius":
			player.pickup_radius += value
		"red_laser_level":
			_level_weapon(player.weapon_controller.get_upgrade_target("red_laser"), int(max(1.0, value)))
		"blue_shock_level":
			_level_weapon(player.weapon_controller.get_upgrade_target("blue_shock"), int(max(1.0, value)))
		"stress_field_level":
			_level_weapon(player.weapon_controller.get_upgrade_target("stress_field"), int(max(1.0, value)))
		"all_weapon_levels":
			var level_amount: int = int(max(1.0, value))
			_level_weapon(player.weapon_controller.get_upgrade_target("red_laser"), level_amount)
			_level_weapon(player.weapon_controller.get_upgrade_target("blue_shock"), level_amount)
			_level_weapon(player.weapon_controller.get_upgrade_target("stress_field"), level_amount)
		"red_laser_damage_multiplier":
			_multiply_weapon_stat(player, "red_laser", "damage", value)
		"red_laser_range":
			_add_weapon_stat(player, "red_laser", "range", value)
		"blue_shock_radius":
			_add_weapon_stat(player, "blue_shock", "explosion_radius", value)
		"blue_shock_cooldown_multiplier":
			_multiply_weapon_stat(player, "blue_shock", "cooldown", value, 0.75)
		"stress_field_range":
			_add_weapon_stat(player, "stress_field", "range", value)
		_:
			push_warning("Unknown upgrade effect id: %s" % effect_id)


static func _add_weapon_stat(player: Player, weapon_id: String, stat: String, value: float) -> void:
	var weapon: Object = player.weapon_controller.get_upgrade_target(weapon_id)
	if weapon == null:
		return
	weapon.set(stat, float(weapon.get(stat)) + value)


static func _multiply_weapon_stat(player: Player, weapon_id: String, stat: String, value: float, minimum: float = -1000000000.0) -> void:
	var weapon: Object = player.weapon_controller.get_upgrade_target(weapon_id)
	if weapon == null:
		return
	var next_value: float = float(weapon.get(stat)) * value
	if minimum > -1000000000.0:
		next_value = max(minimum, next_value)
	weapon.set(stat, next_value)


static func _apply_effect(player: Player, effect: Dictionary) -> void:
	var target_id: String = str(effect.get("target", "player"))
	var target: Object = _get_target(player, target_id)
	if target == null:
		push_warning("Upgrade target not found: %s" % target_id)
		return
	var operation: String = str(effect.get("operation", "add"))
	var value: float = float(effect.get("value", 0.0))
	if operation == "level_weapon":
		_level_weapon(target, int(max(1.0, value)))
		return
	var stat: String = str(effect.get("stat", ""))
	if stat.is_empty():
		push_warning("Upgrade effect is missing a stat.")
		return
	match operation:
		"add":
			_set_numeric_stat(target, stat, _get_numeric_stat(target, stat) + value, effect)
		"multiply":
			_set_numeric_stat(target, stat, _get_numeric_stat(target, stat) * value, effect)
		"set":
			_set_numeric_stat(target, stat, value, effect)
		"heal":
			_apply_heal(target, stat, value)
		_:
			push_warning("Unknown upgrade operation: %s" % operation)


static func _get_target(player: Player, target_id: String) -> Object:
	match target_id:
		"player":
			return player
		_:
			if player.weapon_controller == null:
				return null
			return player.weapon_controller.get_upgrade_target(target_id)


static func _get_numeric_stat(target: Object, stat: String) -> float:
	return float(target.get(stat))


static func _set_numeric_stat(target: Object, stat: String, value: float, effect: Dictionary) -> void:
	var next_value: float = value
	if effect.has("min"):
		next_value = max(next_value, float(effect.get("min", next_value)))
	if effect.has("max"):
		next_value = min(next_value, float(effect.get("max", next_value)))
	target.set(stat, next_value)


static func _apply_heal(target: Object, stat: String, value: float) -> void:
	var current: float = _get_numeric_stat(target, stat)
	var max_health: float = current + value
	var player: Player = target as Player
	if player != null:
		max_health = player.max_health
	target.set(stat, min(max_health, current + value))


static func _level_weapon(target: Object, amount: int) -> void:
	var weapon: WeaponBase = target as WeaponBase
	if weapon == null:
		push_warning("Upgrade target is not a weapon.")
		return
	weapon.level_up(amount)
