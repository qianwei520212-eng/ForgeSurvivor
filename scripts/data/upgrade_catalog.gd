extends RefCounted
class_name UpgradeCatalog

const RARITY_WEIGHTS: Dictionary = {
	"Common": 64.0,
	"Rare": 25.0,
	"Epic": 9.0,
	"Legendary": 2.0,
}

const POOL: Array[Dictionary] = [
	{
		"id": "thermal_calibration",
		"name_key": "UPGRADE_THERMAL_CALIBRATION_NAME",
		"desc_key": "UPGRADE_THERMAL_CALIBRATION_DESC",
		"category": "CATEGORY_ATTACK",
		"rarity": "Common",
		"effect_id": "player_damage_multiplier",
		"value": 1.08,
	},
	{
		"id": "focused_melt_cycle",
		"name_key": "UPGRADE_FOCUSED_MELT_CYCLE_NAME",
		"desc_key": "UPGRADE_FOCUSED_MELT_CYCLE_DESC",
		"category": "CATEGORY_ATTACK",
		"rarity": "Rare",
		"effect_id": "red_laser_level",
		"value": 1,
	},
	{
		"id": "twin_beam_pressure",
		"name_key": "UPGRADE_TWIN_BEAM_PRESSURE_NAME",
		"desc_key": "UPGRADE_TWIN_BEAM_PRESSURE_DESC",
		"category": "CATEGORY_ATTACK",
		"rarity": "Epic",
		"effect_id": "red_laser_level",
		"value": 1,
		"extra_effects": [
			{"effect_id": "blue_shock_level", "value": 1},
		],
	},
	{
		"id": "reinforced_core",
		"name_key": "UPGRADE_REINFORCED_CORE_NAME",
		"desc_key": "UPGRADE_REINFORCED_CORE_DESC",
		"category": "CATEGORY_SURVIVAL",
		"rarity": "Common",
		"effect_id": "player_max_health",
		"value": 20.0,
		"extra_effects": [
			{"effect_id": "player_heal", "value": 20.0},
		],
	},
	{
		"id": "cooling_plating",
		"name_key": "UPGRADE_COOLING_PLATING_NAME",
		"desc_key": "UPGRADE_COOLING_PLATING_DESC",
		"category": "CATEGORY_SURVIVAL",
		"rarity": "Rare",
		"effect_id": "player_max_health",
		"value": 35.0,
		"extra_effects": [
			{"effect_id": "player_heal", "value": 15.0},
		],
	},
	{
		"id": "emergency_anneal",
		"name_key": "UPGRADE_EMERGENCY_ANNEAL_NAME",
		"desc_key": "UPGRADE_EMERGENCY_ANNEAL_DESC",
		"category": "CATEGORY_SURVIVAL",
		"rarity": "Epic",
		"effect_id": "player_max_health",
		"value": 15.0,
		"extra_effects": [
			{"effect_id": "player_heal", "value": 60.0},
		],
	},
	{
		"id": "servo_tuning",
		"name_key": "UPGRADE_SERVO_TUNING_NAME",
		"desc_key": "UPGRADE_SERVO_TUNING_DESC",
		"category": "CATEGORY_MOBILITY",
		"rarity": "Common",
		"effect_id": "player_move_speed",
		"value": 24.0,
	},
	{
		"id": "magnetic_skids",
		"name_key": "UPGRADE_MAGNETIC_SKIDS_NAME",
		"desc_key": "UPGRADE_MAGNETIC_SKIDS_DESC",
		"category": "CATEGORY_MOBILITY",
		"rarity": "Rare",
		"effect_id": "player_move_speed",
		"value": 35.0,
		"extra_effects": [
			{"effect_id": "player_pickup_radius", "value": 16.0},
		],
	},
	{
		"id": "phase_step_rails",
		"name_key": "UPGRADE_PHASE_STEP_RAILS_NAME",
		"desc_key": "UPGRADE_PHASE_STEP_RAILS_DESC",
		"category": "CATEGORY_MOBILITY",
		"rarity": "Epic",
		"effect_id": "player_move_speed",
		"value": 50.0,
	},
	{
		"id": "longer_melt_line",
		"name_key": "UPGRADE_LONGER_MELT_LINE_NAME",
		"desc_key": "UPGRADE_LONGER_MELT_LINE_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Common",
		"effect_id": "red_laser_level",
		"value": 1,
	},
	{
		"id": "blue_impact_mass",
		"name_key": "UPGRADE_BLUE_SHOCK_MASS_NAME",
		"desc_key": "UPGRADE_BLUE_SHOCK_MASS_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Common",
		"effect_id": "blue_shock_level",
		"value": 1,
	},
	{
		"id": "wide_forging_ring",
		"name_key": "UPGRADE_WIDE_FORGING_RING_NAME",
		"desc_key": "UPGRADE_WIDE_FORGING_RING_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Common",
		"effect_id": "blue_shock_radius",
		"value": 18.0,
	},
	{
		"id": "rapid_hammer_cycle",
		"name_key": "UPGRADE_RAPID_HAMMER_CYCLE_NAME",
		"desc_key": "UPGRADE_RAPID_HAMMER_CYCLE_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Rare",
		"effect_id": "blue_shock_level",
		"value": 1,
	},
	{
		"id": "piercing_heat",
		"name_key": "UPGRADE_PIERCING_HEAT_NAME",
		"desc_key": "UPGRADE_PIERCING_HEAT_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Rare",
		"effect_id": "red_laser_damage_multiplier",
		"value": 1.18,
		"extra_effects": [
			{"effect_id": "red_laser_range", "value": 40.0},
		],
	},
	{
		"id": "stress_field_tuning",
		"name_key": "UPGRADE_STRESS_FIELD_TUNING_NAME",
		"desc_key": "UPGRADE_STRESS_FIELD_TUNING_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Common",
		"effect_id": "stress_field_level",
		"value": 1,
	},
	{
		"id": "compressed_stress_ring",
		"name_key": "UPGRADE_COMPRESSED_STRESS_RING_NAME",
		"desc_key": "UPGRADE_COMPRESSED_STRESS_RING_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Rare",
		"effect_id": "stress_field_level",
		"value": 1,
		"extra_effects": [
			{"effect_id": "stress_field_range", "value": 18.0},
		],
	},
	{
		"id": "magnetized_collector",
		"name_key": "UPGRADE_MAGNETIZED_COLLECTOR_NAME",
		"desc_key": "UPGRADE_MAGNETIZED_COLLECTOR_DESC",
		"category": "CATEGORY_SPECIAL",
		"rarity": "Common",
		"effect_id": "player_pickup_radius",
		"value": 30.0,
	},
	{
		"id": "forge_synchronizer",
		"name_key": "UPGRADE_FORGE_SYNCHRONIZER_NAME",
		"desc_key": "UPGRADE_FORGE_SYNCHRONIZER_DESC",
		"category": "CATEGORY_SPECIAL",
		"rarity": "Rare",
		"effect_id": "red_laser_damage_multiplier",
		"value": 1.12,
		"extra_effects": [
			{"effect_id": "blue_shock_cooldown_multiplier", "value": 0.90},
		],
	},
	{
		"id": "tri_weapon_protocol",
		"name_key": "UPGRADE_TRI_WEAPON_PROTOCOL_NAME",
		"desc_key": "UPGRADE_TRI_WEAPON_PROTOCOL_DESC",
		"category": "CATEGORY_SPECIAL",
		"rarity": "Epic",
		"effect_id": "all_weapon_levels",
		"value": 1,
	},
	{
		"id": "crystal_resonator",
		"name_key": "UPGRADE_CRYSTAL_RESONATOR_NAME",
		"desc_key": "UPGRADE_CRYSTAL_RESONATOR_DESC",
		"category": "CATEGORY_SPECIAL",
		"rarity": "Rare",
		"effect_id": "player_pickup_radius",
		"value": 45.0,
		"extra_effects": [
			{"effect_id": "player_damage_multiplier", "value": 1.05},
		],
	},
	{
		"id": "prototype_overdrive",
		"name_key": "UPGRADE_PROTOTYPE_OVERDRIVE_NAME",
		"desc_key": "UPGRADE_PROTOTYPE_OVERDRIVE_DESC",
		"category": "CATEGORY_SPECIAL",
		"rarity": "Epic",
		"effect_id": "player_damage_multiplier",
		"value": 1.18,
		"extra_effects": [
			{"effect_id": "player_move_speed", "value": 20.0},
		],
	},
	{
		"id": "solar_forge_core",
		"name_key": "UPGRADE_SOLAR_FORGE_CORE_NAME",
		"desc_key": "UPGRADE_SOLAR_FORGE_CORE_DESC",
		"category": "CATEGORY_ATTACK",
		"rarity": "Legendary",
		"effect_id": "player_damage_multiplier",
		"value": 1.32,
	},
	{
		"id": "total_weapon_sync",
		"name_key": "UPGRADE_TOTAL_WEAPON_SYNC_NAME",
		"desc_key": "UPGRADE_TOTAL_WEAPON_SYNC_DESC",
		"category": "CATEGORY_WEAPON",
		"rarity": "Legendary",
		"effect_id": "all_weapon_levels",
		"value": 2,
	},
	{
		"id": "phoenix_cooling_loop",
		"name_key": "UPGRADE_PHOENIX_COOLING_LOOP_NAME",
		"desc_key": "UPGRADE_PHOENIX_COOLING_LOOP_DESC",
		"category": "CATEGORY_SURVIVAL",
		"rarity": "Legendary",
		"effect_id": "player_max_health",
		"value": 60.0,
		"extra_effects": [
			{"effect_id": "player_heal", "value": 120.0},
		],
	},
]


static func draw_choices(count: int) -> Array[Dictionary]:
	var target_count: int = min(count, POOL.size())
	var chosen: Array[Dictionary] = []
	var used_ids: Dictionary = {}
	var attempts: int = 0
	while chosen.size() < target_count and attempts < 120:
		attempts += 1
		var upgrade: Dictionary = _pick_upgrade_by_rarity()
		var id: String = str(upgrade.get("id", ""))
		if used_ids.has(id):
			continue
		used_ids[id] = true
		chosen.append(upgrade.duplicate(true))
	if chosen.size() < target_count:
		_fill_missing_choices(chosen, used_ids, target_count)
	return chosen


static func _fill_missing_choices(chosen: Array[Dictionary], used_ids: Dictionary, target_count: int) -> void:
	var pool: Array[Dictionary] = []
	for upgrade: Dictionary in POOL:
		pool.append(upgrade.duplicate(true))
	pool.shuffle()
	for upgrade: Dictionary in pool:
		var id: String = str(upgrade.get("id", ""))
		if used_ids.has(id):
			continue
		used_ids[id] = true
		chosen.append(upgrade)
		if chosen.size() >= target_count:
			break


static func _pick_upgrade_by_rarity() -> Dictionary:
	var rarity: String = _pick_rarity()
	var pool: Array[Dictionary] = _get_pool_for_rarity(rarity)
	if pool.is_empty():
		pool = POOL
	return pool[randi() % pool.size()]


static func _pick_rarity() -> String:
	var total_weight: float = 0.0
	for rarity_key: Variant in RARITY_WEIGHTS.keys():
		total_weight += float(RARITY_WEIGHTS[rarity_key])
	var roll: float = randf() * total_weight
	var cursor: float = 0.0
	for rarity_key: Variant in RARITY_WEIGHTS.keys():
		cursor += float(RARITY_WEIGHTS[rarity_key])
		if roll <= cursor:
			return str(rarity_key)
	return "Common"


static func _get_pool_for_rarity(rarity: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for upgrade: Dictionary in POOL:
		if str(upgrade.get("rarity", "Common")) == rarity:
			result.append(upgrade)
	return result
