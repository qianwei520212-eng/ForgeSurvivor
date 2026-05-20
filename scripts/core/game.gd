extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/actors/Player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/actors/Enemy.tscn")
const EXPERIENCE_SCENE: PackedScene = preload("res://scenes/pickups/ExperiencePickup.tscn")
const LEVEL_UP_PANEL_SCENE: PackedScene = preload("res://scenes/ui/LevelUpPanel.tscn")
const SHOP_PANEL_SCENE: PackedScene = preload("res://scenes/ui/ShopPanel.tscn")
const HIT_SPARK_SCENE: PackedScene = preload("res://scenes/effects/HitSpark.tscn")
const DEATH_BURST_SCENE: PackedScene = preload("res://scenes/effects/DeathBurst.tscn")
const DAMAGE_NUMBER_SCENE: PackedScene = preload("res://scenes/effects/DamageNumber.tscn")
const LOCALIZATION_BOOTSTRAP: GDScript = preload("res://scripts/localization/localization_bootstrap.gd")

@onready var player_root: Node2D = $World/PlayerRoot
@onready var enemy_root: Node2D = $World/Enemies
@onready var pickup_root: Node2D = $World/Pickups
@onready var effect_root: Node2D = $World/Effects
@onready var spawner: EnemySpawner = $Systems/EnemySpawner
@onready var wave_manager: WaveManager = $Systems/WaveManager
@onready var ui_root: CanvasLayer = $UI
@onready var hud: HUD = $UI/HUD

var player: Player
var level_up_panel: LevelUpPanel
var shop_panel: ShopPanel
var queued_level_ups: int = 0


func _enter_tree() -> void:
	LOCALIZATION_BOOTSTRAP.load_csv("res://localization/translations.csv")
	TranslationServer.set_locale("zh_CN")


func _ready() -> void:
	randomize()
	get_tree().paused = false
	_spawn_player()
	_setup_spawner()
	_setup_wave_manager()
	_setup_level_up_panel()
	_setup_shop_panel()
	hud.update_stats(player.get_stats())
	wave_manager.start_first_wave()


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate() as Player
	player_root.add_child(player)
	player.global_position = Vector2.ZERO
	player.leveled_up.connect(_on_player_leveled_up)
	player.stats_changed.connect(_on_player_stats_changed)
	player.damaged.connect(_on_player_damaged)


func _setup_spawner() -> void:
	spawner.enemy_scene = ENEMY_SCENE
	spawner.configure(player, enemy_root)
	spawner.enemy_spawned.connect(_on_enemy_spawned)
	spawner.boss_enemy_spawned.connect(_on_boss_enemy_spawned)


func _setup_wave_manager() -> void:
	wave_manager.wave_duration = spawner.get_wave_duration()
	wave_manager.wave_started.connect(_on_wave_started)
	wave_manager.wave_updated.connect(_on_wave_updated)
	wave_manager.wave_ended.connect(_on_wave_ended)


func _setup_level_up_panel() -> void:
	level_up_panel = LEVEL_UP_PANEL_SCENE.instantiate() as LevelUpPanel
	ui_root.add_child(level_up_panel)
	level_up_panel.upgrade_selected.connect(_on_upgrade_selected)


func _setup_shop_panel() -> void:
	shop_panel = SHOP_PANEL_SCENE.instantiate() as ShopPanel
	ui_root.add_child(shop_panel)
	shop_panel.continue_pressed.connect(_on_shop_continue_pressed)


func _on_enemy_spawned(enemy: Enemy) -> void:
	enemy.damaged.connect(_on_enemy_damaged)
	enemy.died.connect(_on_enemy_died)


func _on_enemy_damaged(hit_position: Vector2, amount: float) -> void:
	_spawn_hit_spark(hit_position)
	_spawn_damage_number(hit_position, amount)


func _on_enemy_died(drop_position: Vector2, xp_value: int, gold_value: int = 0) -> void:
	wave_manager.register_kill()
	_spawn_death_burst(drop_position)
	if gold_value > 0:
		player.add_gold(gold_value)
	var pickup: ExperiencePickup = EXPERIENCE_SCENE.instantiate() as ExperiencePickup
	pickup_root.add_child(pickup)
	pickup.global_position = drop_position
	pickup.setup(player, xp_value)
	pickup.collected.connect(_on_experience_collected)


func _on_boss_enemy_spawned(enemy: Enemy) -> void:
	var boss_name: String = tr(enemy.name_key)
	hud.show_message(tr("UI_BOSS_WARNING_FORMAT") % boss_name)


func _on_experience_collected(amount: int) -> void:
	player.add_experience(amount)


func _on_player_leveled_up(_new_level: int) -> void:
	if level_up_panel.is_open():
		queued_level_ups += 1
		return
	_show_level_up_choices()


func _show_level_up_choices() -> void:
	level_up_panel.open(UpgradeCatalog.draw_choices(3))


func _on_upgrade_selected(upgrade: Dictionary) -> void:
	player.apply_upgrade(upgrade)
	hud.show_message(tr(str(upgrade.get("name_key", upgrade.get("name", "UI_UPGRADE_UNKNOWN_NAME")))))
	if queued_level_ups > 0:
		queued_level_ups -= 1
		call_deferred("_show_level_up_choices")


func _on_player_stats_changed(stats: Dictionary) -> void:
	hud.update_stats(stats)


func _on_player_damaged(_amount: float) -> void:
	hud.show_hurt_feedback()
	var camera: GameCamera = player.get_node("Camera2D") as GameCamera
	if camera != null:
		camera.shake(7.0, 0.18)


func _on_wave_started(stats: Dictionary) -> void:
	var wave_number: int = int(stats.get("wave", 1))
	spawner.start_wave(wave_number)
	hud.update_wave(stats)
	hud.show_message(tr("UI_WAVE_STARTED_FORMAT") % wave_number)


func _on_wave_updated(stats: Dictionary) -> void:
	hud.update_wave(stats)


func _on_wave_ended(wave_number: int) -> void:
	spawner.stop_wave()
	_clear_active_enemies()
	hud.update_wave(wave_manager.get_stats())
	shop_panel.open(wave_number, wave_manager.kill_count)


func _on_shop_continue_pressed() -> void:
	shop_panel.close()
	wave_manager.start_next_wave()


func _spawn_hit_spark(world_position: Vector2) -> void:
	var spark: HitSpark = HIT_SPARK_SCENE.instantiate() as HitSpark
	effect_root.add_child(spark)
	spark.setup(world_position)


func _spawn_death_burst(world_position: Vector2) -> void:
	var burst: DeathBurst = DEATH_BURST_SCENE.instantiate() as DeathBurst
	effect_root.add_child(burst)
	burst.setup(world_position)


func _spawn_damage_number(world_position: Vector2, amount: float) -> void:
	var number: DamageNumber = DAMAGE_NUMBER_SCENE.instantiate() as DamageNumber
	effect_root.add_child(number)
	number.setup(world_position, amount)


func _clear_active_enemies() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: Enemy = node as Enemy
		if enemy != null and is_instance_valid(enemy):
			enemy.queue_free()
