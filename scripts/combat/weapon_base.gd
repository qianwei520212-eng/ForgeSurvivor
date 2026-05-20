extends Node2D
class_name WeaponBase

signal weapon_changed

@export var weapon_id: String = "weapon"
@export var display_name_key: String = "WEAPON_GENERIC"
@export var level: int = 1
@export var damage: float = 10.0
@export var cooldown: float = 1.0
@export var range: float = 240.0

var controller: WeaponController


func level_up(amount: int = 1) -> void:
	for index: int in range(max(0, amount)):
		level += 1
		_apply_level_bonus()
	weapon_changed.emit()
	queue_redraw()


func get_hud_data() -> Dictionary:
	return {
		"id": weapon_id,
		"name_key": display_name_key,
		"level": level,
	}


func _apply_level_bonus() -> void:
	damage *= 1.15
	range += 12.0
	cooldown = max(0.1, cooldown * 0.96)
