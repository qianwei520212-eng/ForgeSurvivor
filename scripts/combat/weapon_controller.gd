extends Node2D
class_name WeaponController

@onready var red_laser: RedLaserWeapon = $RedLaserWeapon
@onready var blue_shock: BlueShockWeapon = $BlueShockWeapon
@onready var stress_field: StressFieldWeapon = $StressFieldWeapon

var player: Player
var weapons: Array[WeaponBase] = []


func _ready() -> void:
	player = get_parent() as Player
	weapons = [red_laser, blue_shock, stress_field]
	for weapon: WeaponBase in weapons:
		weapon.controller = self


func get_damage_multiplier() -> float:
	if player == null:
		return 1.0
	return player.damage_multiplier


func get_nearest_enemy(max_range: float) -> Enemy:
	var best_enemy: Enemy
	var best_distance_sq: float = max_range * max_range
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Enemy = node as Enemy
		if enemy == null or not is_instance_valid(enemy):
			continue
		var distance_sq: float = global_position.distance_squared_to(enemy.global_position)
		if distance_sq <= best_distance_sq:
			best_distance_sq = distance_sq
			best_enemy = enemy
	return best_enemy


func get_upgrade_target(target_id: String) -> Object:
	match target_id:
		"red_laser":
			return red_laser
		"blue_shock":
			return blue_shock
		"stress_field":
			return stress_field
		_:
			return null


func get_weapon_stats() -> Array[Dictionary]:
	var stats: Array[Dictionary] = []
	for weapon: WeaponBase in weapons:
		stats.append(weapon.get_hud_data())
	return stats
