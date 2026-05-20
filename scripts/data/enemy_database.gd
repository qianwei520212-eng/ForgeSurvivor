extends RefCounted
class_name EnemyDatabase

const DEFAULT_PATH: String = "res://data/enemies.json"

var wave_config: Dictionary = {}
var enemy_defs: Array[Dictionary] = []
var affix_defs: Array[Dictionary] = []


func load_from_file(path: String = DEFAULT_PATH) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("Enemy data file not found: %s" % path)
		_load_fallback_data()
		return
	var text: String = file.get_as_text()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("Enemy data file is invalid JSON: %s" % path)
		_load_fallback_data()
		return
	var root: Dictionary = parsed as Dictionary
	wave_config = root.get("wave", {}) as Dictionary
	enemy_defs.clear()
	affix_defs.clear()
	var raw_affixes: Array = root.get("affixes", []) as Array
	for affix_item: Variant in raw_affixes:
		if affix_item is Dictionary:
			affix_defs.append(affix_item as Dictionary)
	var raw_enemies: Array = root.get("enemies", []) as Array
	for item: Variant in raw_enemies:
		if item is Dictionary:
			enemy_defs.append(item as Dictionary)
	if enemy_defs.is_empty():
		_load_fallback_data()


func get_wave_duration() -> float:
	return float(wave_config.get("duration", 60.0))


func get_spawn_interval(wave_number: int) -> float:
	var base: float = float(wave_config.get("base_spawn_interval", 1.15))
	var reduction: float = float(wave_config.get("spawn_interval_reduction_per_wave", 0.09))
	var minimum: float = float(wave_config.get("min_spawn_interval", 0.28))
	return max(minimum, base - reduction * float(max(0, wave_number - 1)))


func get_max_enemies(wave_number: int) -> int:
	var base: int = int(wave_config.get("base_max_enemies", 45))
	var per_wave: int = int(wave_config.get("max_enemies_per_wave", 10))
	return base + max(0, wave_number - 1) * per_wave


func should_spawn_boss(wave_number: int) -> bool:
	var boss_waves: Array = wave_config.get("boss_waves", [int(wave_config.get("boss_wave", 5))]) as Array
	for value: Variant in boss_waves:
		if int(value) == wave_number:
			return true
	return false


func get_elite_chance(wave_number: int) -> float:
	var min_wave: int = int(wave_config.get("elite_min_wave", 3))
	if wave_number < min_wave:
		return 0.0
	var base: float = float(wave_config.get("elite_chance_base", 0.05))
	var per_wave: float = float(wave_config.get("elite_chance_per_wave", 0.01))
	var maximum: float = float(wave_config.get("elite_chance_max", 0.22))
	return min(maximum, base + per_wave * float(wave_number - min_wave))


func should_make_elite(wave_number: int) -> bool:
	if affix_defs.is_empty():
		return false
	return randf() <= get_elite_chance(wave_number)


func pick_enemy_for_wave(wave_number: int) -> Dictionary:
	var choices: Array[Dictionary] = _get_available_enemies(wave_number, false)
	if choices.is_empty():
		return _scaled_enemy_data(enemy_defs[0], wave_number)
	var total_weight: float = 0.0
	for enemy_def: Dictionary in choices:
		total_weight += _get_spawn_weight(enemy_def)
	var roll: float = randf() * max(0.001, total_weight)
	var cursor: float = 0.0
	for enemy_def: Dictionary in choices:
		cursor += _get_spawn_weight(enemy_def)
		if roll <= cursor:
			return _scaled_enemy_data(enemy_def, wave_number)
	return _scaled_enemy_data(choices[0], wave_number)


func get_boss_for_wave(wave_number: int) -> Dictionary:
	var exact_matches: Array[Dictionary] = []
	var available: Array[Dictionary] = _get_available_enemies(wave_number, true)
	for boss_def: Dictionary in available:
		if int(boss_def.get("boss_wave", -1)) == wave_number:
			exact_matches.append(boss_def)
	if not exact_matches.is_empty():
		return _scaled_enemy_data(exact_matches[0], wave_number)
	if available.is_empty():
		return {}
	return _scaled_enemy_data(available[available.size() - 1], wave_number)


func make_elite(enemy_data: Dictionary, wave_number: int) -> Dictionary:
	if affix_defs.is_empty() or bool(enemy_data.get("boss", false)):
		return enemy_data
	var elite_data: Dictionary = enemy_data.duplicate(true)
	var affix: Dictionary = affix_defs[randi() % affix_defs.size()]
	elite_data["elite"] = true
	elite_data["affix_id"] = str(affix.get("id", "elite"))
	elite_data["affix_name_key"] = str(affix.get("name_key", "AFFIX_GIANT"))
	elite_data["health"] = round(float(elite_data.get("health", 10.0)) * float(affix.get("hp_multiplier", 1.4)))
	elite_data["speed"] = float(elite_data.get("speed", 90.0)) * float(affix.get("speed_multiplier", 1.0))
	elite_data["contact_damage"] = float(elite_data.get("contact_damage", 8.0)) * float(affix.get("damage_multiplier", 1.0))
	elite_data["radius"] = float(elite_data.get("radius", 15.0)) * float(affix.get("radius_multiplier", 1.0))
	elite_data["xp"] = int(ceil(float(elite_data.get("xp", 1)) * float(affix.get("xp_multiplier", 1.8))))
	elite_data["gold"] = int(ceil(float(elite_data.get("gold", 1)) * float(affix.get("gold_multiplier", 1.8))))
	elite_data["wave"] = wave_number
	if affix.has("death_explosion_radius"):
		elite_data["death_explosion_radius"] = float(affix.get("death_explosion_radius", 90.0))
		elite_data["death_explosion_damage"] = float(affix.get("death_explosion_damage", 18.0))
	if affix.has("regen_per_second"):
		elite_data["regen_per_second"] = float(affix.get("regen_per_second", 0.0))
	return elite_data


func _get_available_enemies(wave_number: int, boss_only: bool) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for enemy_def: Dictionary in enemy_defs:
		var is_boss: bool = bool(enemy_def.get("boss", false))
		var min_wave: int = int(enemy_def.get("min_wave", 1))
		var weight: float = _get_spawn_weight(enemy_def)
		if is_boss != boss_only:
			continue
		if wave_number < min_wave:
			continue
		if not boss_only and weight <= 0.0:
			continue
		result.append(enemy_def)
	return result


func _scaled_enemy_data(enemy_def: Dictionary, wave_number: int) -> Dictionary:
	var data: Dictionary = enemy_def.duplicate(true)
	var wave_index: int = max(0, wave_number - 1)
	var health_growth: float = float(wave_config.get("health_growth_per_wave", 0.16))
	var speed_growth: float = float(wave_config.get("speed_growth_per_wave", 0.035))
	var contact_growth: float = float(wave_config.get("contact_damage_growth_per_wave", 0.08))
	data["health"] = round(_get_base_health(enemy_def) * (1.0 + health_growth * float(wave_index)))
	data["speed"] = float(enemy_def.get("speed", 90.0)) * (1.0 + speed_growth * float(wave_index))
	data["contact_damage"] = _get_base_damage(enemy_def) * (1.0 + contact_growth * float(wave_index))
	data["xp"] = int(enemy_def.get("xp", 1))
	data["gold"] = int(enemy_def.get("gold", 1))
	data["wave"] = wave_number
	return data


func _get_spawn_weight(enemy_def: Dictionary) -> float:
	return float(enemy_def.get("spawn_weight", enemy_def.get("weight", 1.0)))


func _get_base_health(enemy_def: Dictionary) -> float:
	return float(enemy_def.get("hp", enemy_def.get("health", 10.0)))


func _get_base_damage(enemy_def: Dictionary) -> float:
	return float(enemy_def.get("damage", enemy_def.get("contact_damage", 8.0)))


func _load_fallback_data() -> void:
	wave_config = {
		"duration": 60.0,
		"base_spawn_interval": 1.15,
		"spawn_interval_reduction_per_wave": 0.09,
		"min_spawn_interval": 0.28,
		"base_max_enemies": 45,
		"max_enemies_per_wave": 10,
		"health_growth_per_wave": 0.16,
		"speed_growth_per_wave": 0.035,
		"contact_damage_growth_per_wave": 0.08,
		"boss_waves": [5, 10],
		"elite_min_wave": 3,
	}
	affix_defs = [
		{
			"id": "giant",
			"name_key": "AFFIX_GIANT",
			"hp_multiplier": 1.65,
			"speed_multiplier": 0.86,
			"damage_multiplier": 1.22,
			"radius_multiplier": 1.35,
			"xp_multiplier": 2.0,
			"gold_multiplier": 2.0,
		},
	]
	enemy_defs = [
		{
			"id": "slag_worker",
			"enemy_type": "normal",
			"name_key": "ENEMY_SLAG_WORKER",
			"min_wave": 1,
			"spawn_weight": 100,
			"hp": 14.0,
			"speed": 95.0,
			"damage": 8.0,
			"xp": 1,
			"gold": 1,
			"radius": 15.0,
			"body_color": [0.92, 0.31, 0.13],
			"core_color": [0.35, 0.09, 0.05],
		},
	]
