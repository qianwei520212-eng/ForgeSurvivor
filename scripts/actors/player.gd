extends CharacterBody2D
class_name Player

signal leveled_up(new_level: int)
signal stats_changed(stats: Dictionary)
signal damaged(amount: float)

const PLACEHOLDER_SPRITE_FACTORY: GDScript = preload("res://scripts/visuals/placeholder_sprite_factory.gd")

@export var move_speed: float = 240.0
@export var max_health: float = 100.0
@export var pickup_radius: float = 72.0
@export var damage_multiplier: float = 1.0

@onready var weapon_controller: WeaponController = $WeaponController
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var health: float = 100.0
var gold: int = 0
var level: int = 1
var experience: int = 0
var experience_to_next: int = 5
var hurt_cooldown: float = 0.0
var hurt_flash_time: float = 0.0
var moving: bool = false

const HURT_INVULNERABILITY_TIME: float = 0.45


func _ready() -> void:
	add_to_group("player")
	health = max_health
	_setup_sprite()
	queue_redraw()


func _physics_process(_delta: float) -> void:
	var input_vector: Vector2 = Vector2.ZERO
	input_vector.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	input_vector.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	velocity = input_vector.normalized() * move_speed
	moving = input_vector.length_squared() > 0.0
	move_and_slide()
	_update_animation()


func _process(delta: float) -> void:
	if hurt_cooldown > 0.0:
		hurt_cooldown = max(0.0, hurt_cooldown - delta)
	if hurt_flash_time > 0.0:
		hurt_flash_time = max(0.0, hurt_flash_time - delta)
		queue_redraw()
	_update_animation()


func add_experience(amount: int) -> void:
	experience += amount
	while experience >= experience_to_next:
		experience -= experience_to_next
		level += 1
		experience_to_next = int(round(float(experience_to_next) * 1.45 + 3.0))
		leveled_up.emit(level)
	stats_changed.emit(get_stats())


func add_gold(amount: int) -> void:
	gold += max(0, amount)
	stats_changed.emit(get_stats())


func apply_upgrade(upgrade: Dictionary) -> void:
	UpgradeEffectApplier.apply_upgrade(self, upgrade)
	stats_changed.emit(get_stats())
	queue_redraw()


func take_damage(amount: float) -> void:
	if hurt_cooldown > 0.0 or health <= 0.0:
		return
	health = max(0.0, health - amount)
	hurt_cooldown = HURT_INVULNERABILITY_TIME
	hurt_flash_time = 0.16
	if animated_sprite != null and animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation("hit"):
		animated_sprite.play("hit")
	damaged.emit(amount)
	stats_changed.emit(get_stats())
	queue_redraw()


func get_stats() -> Dictionary:
	var weapons: Array[Dictionary] = []
	if weapon_controller != null:
		weapons = weapon_controller.get_weapon_stats()
	return {
		"level": level,
		"experience": experience,
		"experience_to_next": experience_to_next,
		"health": health,
		"max_health": max_health,
		"gold": gold,
		"move_speed": move_speed,
		"pickup_radius": pickup_radius,
		"weapons": weapons,
	}


func _setup_sprite() -> void:
	if animated_sprite == null:
		return
	animated_sprite.sprite_frames = PLACEHOLDER_SPRITE_FACTORY.create_player_frames()
	animated_sprite.centered = true
	animated_sprite.z_index = 3
	animated_sprite.play("idle")


func _update_animation() -> void:
	if animated_sprite == null or animated_sprite.sprite_frames == null:
		return
	if hurt_flash_time > 0.0:
		if animated_sprite.sprite_frames.has_animation("hit") and animated_sprite.animation != "hit":
			animated_sprite.play("hit")
		return
	if moving:
		if animated_sprite.sprite_frames.has_animation("move") and animated_sprite.animation != "move":
			animated_sprite.play("move")
	else:
		if animated_sprite.sprite_frames.has_animation("idle") and animated_sprite.animation != "idle":
			animated_sprite.play("idle")


func _draw() -> void:
	var shell_color: Color = Color(0.08, 0.10, 0.12)
	if hurt_flash_time > 0.0:
		shell_color = Color(0.78, 0.08, 0.05)
	draw_circle(Vector2.ZERO, 22.0, shell_color)
	draw_circle(Vector2.ZERO, 16.0, Color(0.16, 0.19, 0.22))
	draw_arc(Vector2.ZERO, 23.0, 0.0, TAU, 48, Color(0.82, 0.86, 0.82), 2.0, true)
	draw_line(Vector2(-11.0, -4.0), Vector2(13.0, -4.0), Color(1.0, 0.18, 0.08), 4.0)
	draw_line(Vector2(-11.0, 6.0), Vector2(13.0, 6.0), Color(0.12, 0.58, 1.0), 4.0)
