extends Node
class_name EnemySpawner

signal enemy_spawned(enemy: Enemy)
signal boss_enemy_spawned(enemy: Enemy)

@export var enemy_scene: PackedScene
@export var spawn_margin: float = 120.0
@export var enemy_data_path: String = "res://data/enemies.json"

var player: Node2D
var enemy_parent: Node
var spawn_timer: float = 0.25
var current_wave: int = 1
var is_spawning: bool = false
var boss_spawned: bool = false
var enemy_database: EnemyDatabase = EnemyDatabase.new()


func _ready() -> void:
	enemy_database.load_from_file(enemy_data_path)


func configure(target_player: Node2D, parent: Node) -> void:
	player = target_player
	enemy_parent = parent


func start_wave(wave_number: int) -> void:
	current_wave = max(1, wave_number)
	is_spawning = true
	boss_spawned = false
	spawn_timer = 0.2
	if enemy_database.should_spawn_boss(current_wave):
		call_deferred("_spawn_boss")


func stop_wave() -> void:
	is_spawning = false


func get_wave_duration() -> float:
	return enemy_database.get_wave_duration()


func _process(delta: float) -> void:
	if not is_spawning:
		return
	if player == null or enemy_parent == null or enemy_scene == null:
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_enemy()
		spawn_timer = enemy_database.get_spawn_interval(current_wave)


func _spawn_enemy() -> void:
	if get_tree().get_nodes_in_group("enemies").size() >= enemy_database.get_max_enemies(current_wave):
		return
	var enemy_data: Dictionary = enemy_database.pick_enemy_for_wave(current_wave)
	if enemy_database.should_make_elite(current_wave):
		enemy_data = enemy_database.make_elite(enemy_data, current_wave)
	_spawn_enemy_from_data(enemy_data)


func _spawn_boss() -> void:
	if boss_spawned or not is_spawning:
		return
	var boss_data: Dictionary = enemy_database.get_boss_for_wave(current_wave)
	if boss_data.is_empty():
		return
	boss_spawned = true
	var boss: Enemy = _spawn_enemy_from_data(boss_data)
	boss_enemy_spawned.emit(boss)


func _spawn_enemy_from_data(enemy_data: Dictionary) -> Enemy:
	var enemy: Enemy = enemy_scene.instantiate() as Enemy
	enemy_parent.add_child(enemy)
	enemy.global_position = _get_spawn_position()
	enemy.setup(player, enemy_data)
	enemy_spawned.emit(enemy)
	return enemy


func _get_spawn_position() -> Vector2:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var half_size: Vector2 = viewport_size * 0.5
	var center: Vector2 = player.global_position
	var side: int = randi() % 4
	match side:
		0:
			return center + Vector2(randf_range(-half_size.x, half_size.x), -half_size.y - spawn_margin)
		1:
			return center + Vector2(randf_range(-half_size.x, half_size.x), half_size.y + spawn_margin)
		2:
			return center + Vector2(-half_size.x - spawn_margin, randf_range(-half_size.y, half_size.y))
		_:
			return center + Vector2(half_size.x + spawn_margin, randf_range(-half_size.y, half_size.y))
