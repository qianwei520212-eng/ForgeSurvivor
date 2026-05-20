extends Node
class_name WaveManager

signal wave_started(stats: Dictionary)
signal wave_updated(stats: Dictionary)
signal wave_ended(wave_number: int)

@export var wave_duration: float = 60.0

var current_wave: int = 0
var time_left: float = 60.0
var kill_count: int = 0
var is_wave_active: bool = false


func start_first_wave() -> void:
	start_wave(1)


func start_next_wave() -> void:
	start_wave(current_wave + 1)


func start_wave(wave_number: int) -> void:
	current_wave = max(1, wave_number)
	time_left = wave_duration
	kill_count = 0
	is_wave_active = true
	var stats: Dictionary = get_stats()
	wave_started.emit(stats)
	wave_updated.emit(stats)


func register_kill() -> void:
	if not is_wave_active:
		return
	kill_count += 1
	wave_updated.emit(get_stats())


func _process(delta: float) -> void:
	if not is_wave_active:
		return
	time_left = max(0.0, time_left - delta)
	wave_updated.emit(get_stats())
	if time_left <= 0.0:
		_finish_wave()


func get_stats() -> Dictionary:
	return {
		"wave": current_wave,
		"time_left": time_left,
		"duration": wave_duration,
		"kills": kill_count,
		"active": is_wave_active,
	}


func _finish_wave() -> void:
	is_wave_active = false
	time_left = 0.0
	wave_updated.emit(get_stats())
	wave_ended.emit(current_wave)
