extends CharacterBody2D
class_name Enemy

signal damaged(hit_position: Vector2, amount: float)
signal died(drop_position: Vector2, xp_value: int, gold_value: int)

const PLACEHOLDER_SPRITE_FACTORY: GDScript = preload("res://scripts/visuals/placeholder_sprite_factory.gd")
const DAMAGE_FEEDBACK_INTERVAL: float = 0.14
const DEATH_ANIMATION_TIME: float = 0.18
const BOSS_BARRAGE_WINDUP: float = 0.72
const BOSS_BARRAGE_LINGER: float = 0.16

@export var move_speed: float = 95.0
@export var max_health: float = 14.0
@export var xp_value: int = 1
@export var gold_value: int = 0
@export var contact_damage: float = 8.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var enemy_id: String = "slag_worker"
var enemy_type: String = "normal"
var display_name: String = "Slag Worker"
var name_key: String = "ENEMY_SLAG_WORKER"
var sprite_path: String = ""
var health: float = 14.0
var target: Node2D
var flash_time: float = 0.0
var damage_feedback_cooldown: float = 0.0
var pending_feedback_damage: float = 0.0
var body_radius: float = 15.0
var body_color: Color = Color(0.92, 0.31, 0.13)
var core_color: Color = Color(0.35, 0.09, 0.05)
var is_boss: bool = false
var is_elite: bool = false
var affix_id: String = ""
var affix_name_key: String = ""
var regen_per_second: float = 0.0
var death_explosion_radius: float = 0.0
var death_explosion_damage: float = 0.0
var dash_cooldown: float = 0.0
var dash_timer: float = 0.0
var dash_duration: float = 0.0
var dash_time_left: float = 0.0
var dash_speed_multiplier: float = 3.0
var dash_direction: Vector2 = Vector2.ZERO
var barrage_cooldown: float = 0.0
var barrage_timer: float = 0.0
var barrage_count: int = 0
var barrage_radius: float = 54.0
var barrage_damage: float = 16.0
var barrage_markers: Array[Dictionary] = []
var is_dying: bool = false
var death_time: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	_setup_sprite()
	queue_redraw()


func setup(player: Node2D, enemy_data: Dictionary) -> void:
	target = player
	enemy_id = str(enemy_data.get("id", enemy_id))
	enemy_type = str(enemy_data.get("enemy_type", enemy_data.get("type", enemy_type)))
	display_name = str(enemy_data.get("name", display_name))
	name_key = str(enemy_data.get("name_key", name_key))
	sprite_path = str(enemy_data.get("sprite_path", ""))
	max_health = float(enemy_data.get("health", enemy_data.get("hp", max_health)))
	move_speed = float(enemy_data.get("speed", move_speed))
	xp_value = int(enemy_data.get("xp", xp_value))
	gold_value = int(enemy_data.get("gold", gold_value))
	contact_damage = float(enemy_data.get("contact_damage", enemy_data.get("damage", contact_damage)))
	body_radius = float(enemy_data.get("radius", body_radius))
	body_color = _read_color(enemy_data.get("body_color", []), body_color)
	core_color = _read_color(enemy_data.get("core_color", []), core_color)
	is_boss = bool(enemy_data.get("boss", false))
	is_elite = bool(enemy_data.get("elite", false))
	affix_id = str(enemy_data.get("affix_id", ""))
	affix_name_key = str(enemy_data.get("affix_name_key", ""))
	regen_per_second = float(enemy_data.get("regen_per_second", 0.0))
	death_explosion_radius = float(enemy_data.get("death_explosion_radius", 0.0))
	death_explosion_damage = float(enemy_data.get("death_explosion_damage", 0.0))
	dash_cooldown = float(enemy_data.get("dash_cooldown", _get_default_dash_cooldown()))
	dash_duration = float(enemy_data.get("dash_duration", _get_default_dash_duration()))
	dash_speed_multiplier = float(enemy_data.get("dash_speed_multiplier", dash_speed_multiplier))
	dash_timer = randf_range(0.35, max(0.45, dash_cooldown))
	barrage_cooldown = float(enemy_data.get("barrage_cooldown", 0.0))
	barrage_timer = randf_range(1.4, max(1.5, barrage_cooldown))
	barrage_count = int(enemy_data.get("barrage_count", 0))
	barrage_radius = float(enemy_data.get("barrage_radius", barrage_radius))
	barrage_damage = float(enemy_data.get("barrage_damage", barrage_damage))
	health = max_health
	_update_collision_radius()
	_setup_sprite()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dying:
		velocity = Vector2.ZERO
		return
	if target == null or not is_instance_valid(target):
		velocity = Vector2.ZERO
		return
	var direction: Vector2 = global_position.direction_to(target.global_position)
	_update_dash(delta, direction)
	if dash_time_left > 0.0:
		velocity = dash_direction * move_speed * dash_speed_multiplier
	else:
		velocity = direction * move_speed
	move_and_slide()
	for index: int in range(get_slide_collision_count()):
		var collision: KinematicCollision2D = get_slide_collision(index)
		var player: Player = collision.get_collider() as Player
		if player != null:
			player.take_damage(contact_damage)


func _process(delta: float) -> void:
	if is_dying:
		_process_death(delta)
		return
	if flash_time > 0.0:
		flash_time = max(0.0, flash_time - delta)
		queue_redraw()
	if regen_per_second > 0.0 and health > 0.0 and health < max_health:
		health = min(max_health, health + regen_per_second * delta)
		queue_redraw()
	if is_boss:
		_process_boss_skills(delta)
	if damage_feedback_cooldown > 0.0:
		damage_feedback_cooldown = max(0.0, damage_feedback_cooldown - delta)
	if pending_feedback_damage > 0.0 and damage_feedback_cooldown <= 0.0:
		_emit_damage_feedback()
	_update_animation()


func take_damage(amount: float) -> void:
	if health <= 0.0 or is_dying:
		return
	health -= amount
	flash_time = 0.08
	pending_feedback_damage += amount
	if animated_sprite != null and animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation("hit"):
		animated_sprite.play("hit")
	var is_lethal: bool = health <= 0.0
	if damage_feedback_cooldown <= 0.0 or is_lethal:
		_emit_damage_feedback()
	if is_lethal:
		_die()
		return
	queue_redraw()


func _die() -> void:
	if is_dying:
		return
	is_dying = true
	health = 0.0
	death_time = DEATH_ANIMATION_TIME
	remove_from_group("enemies")
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	_trigger_death_explosion()
	died.emit(global_position, xp_value, gold_value)
	if animated_sprite != null and animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation("death"):
		animated_sprite.play("death")
	queue_redraw()


func _process_death(delta: float) -> void:
	death_time = max(0.0, death_time - delta)
	modulate.a = max(0.0, death_time / DEATH_ANIMATION_TIME)
	if death_time <= 0.0:
		queue_free()


func _emit_damage_feedback() -> void:
	if pending_feedback_damage <= 0.0:
		return
	var offset: Vector2 = Vector2(randf_range(-10.0, 10.0), randf_range(-20.0, -8.0))
	damaged.emit(global_position + offset, pending_feedback_damage)
	pending_feedback_damage = 0.0
	damage_feedback_cooldown = DAMAGE_FEEDBACK_INTERVAL


func _update_dash(delta: float, direction: Vector2) -> void:
	if dash_time_left > 0.0:
		dash_time_left = max(0.0, dash_time_left - delta)
		return
	if dash_cooldown <= 0.0:
		return
	dash_timer -= delta
	if dash_timer <= 0.0:
		dash_direction = direction
		dash_time_left = dash_duration
		dash_timer = dash_cooldown


func _process_boss_skills(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	if barrage_cooldown > 0.0 and barrage_count > 0:
		barrage_timer -= delta
		if barrage_timer <= 0.0:
			_start_barrage()
			barrage_timer = barrage_cooldown
	_process_barrage_markers(delta)


func _start_barrage() -> void:
	var target_position: Vector2 = target.global_position
	barrage_markers.clear()
	barrage_markers.append(_create_barrage_marker(target_position))
	for index: int in range(max(0, barrage_count - 1)):
		var angle: float = randf() * TAU
		var distance: float = randf_range(barrage_radius * 0.9, barrage_radius * 2.8)
		barrage_markers.append(_create_barrage_marker(target_position + Vector2.RIGHT.rotated(angle) * distance))
	queue_redraw()


func _create_barrage_marker(position: Vector2) -> Dictionary:
	return {
		"position": position,
		"time": BOSS_BARRAGE_WINDUP,
		"linger": BOSS_BARRAGE_LINGER,
		"fired": false,
	}


func _process_barrage_markers(delta: float) -> void:
	var index: int = 0
	var needs_redraw: bool = not barrage_markers.is_empty()
	while index < barrage_markers.size():
		var marker: Dictionary = barrage_markers[index] as Dictionary
		if bool(marker.get("fired", false)):
			marker["linger"] = float(marker.get("linger", 0.0)) - delta
			if float(marker.get("linger", 0.0)) <= 0.0:
				barrage_markers.remove_at(index)
				continue
		else:
			marker["time"] = float(marker.get("time", 0.0)) - delta
			if float(marker.get("time", 0.0)) <= 0.0:
				marker["fired"] = true
				_apply_barrage_damage(marker.get("position", global_position))
		barrage_markers[index] = marker
		index += 1
	if needs_redraw:
		queue_redraw()


func _apply_barrage_damage(position_value: Variant) -> void:
	if target == null or not is_instance_valid(target):
		return
	var position: Vector2 = global_position
	if position_value is Vector2:
		position = position_value
	var player: Player = target as Player
	if player != null and player.global_position.distance_to(position) <= barrage_radius:
		player.take_damage(barrage_damage)


func _trigger_death_explosion() -> void:
	if death_explosion_radius <= 0.0 or death_explosion_damage <= 0.0:
		return
	if target == null or not is_instance_valid(target):
		return
	var player: Player = target as Player
	if player != null and player.global_position.distance_to(global_position) <= death_explosion_radius:
		player.take_damage(death_explosion_damage)


func _update_animation() -> void:
	if animated_sprite == null or animated_sprite.sprite_frames == null:
		return
	if flash_time > 0.0 and animated_sprite.sprite_frames.has_animation("hit"):
		if animated_sprite.animation != "hit":
			animated_sprite.play("hit")
		return
	if animated_sprite.sprite_frames.has_animation("move") and animated_sprite.animation != "move":
		animated_sprite.play("move")


func _setup_sprite() -> void:
	if animated_sprite == null:
		return
	animated_sprite.sprite_frames = PLACEHOLDER_SPRITE_FACTORY.create_enemy_frames(enemy_type, body_color, core_color, body_radius, sprite_path, is_elite, is_boss)
	animated_sprite.centered = true
	animated_sprite.z_index = 2
	if animated_sprite.sprite_frames.has_animation("move"):
		animated_sprite.play("move")


func _draw() -> void:
	for marker: Dictionary in barrage_markers:
		var marker_position: Vector2 = global_position
		var marker_position_value: Variant = marker.get("position", global_position)
		if marker_position_value is Vector2:
			marker_position = marker_position_value
		var position: Vector2 = to_local(marker_position)
		var fired: bool = bool(marker.get("fired", false))
		if fired:
			draw_circle(position, barrage_radius, Color(1.0, 0.22, 0.08, 0.24))
			draw_arc(position, barrage_radius, 0.0, TAU, 48, Color(1.0, 0.48, 0.18, 0.9), 3.0, true)
		else:
			var time_ratio: float = clamp(float(marker.get("time", 0.0)) / BOSS_BARRAGE_WINDUP, 0.0, 1.0)
			draw_arc(position, barrage_radius * (1.0 - 0.25 * time_ratio), 0.0, TAU, 48, Color(1.0, 0.18, 0.08, 0.7), 2.0, true)

	var current_body_color: Color = body_color
	if flash_time > 0.0:
		current_body_color = Color(1.0, 1.0, 1.0)
	draw_circle(Vector2.ZERO, body_radius, current_body_color)
	if is_elite:
		draw_arc(Vector2.ZERO, body_radius + 3.5, 0.0, TAU, 64, Color(0.42, 0.78, 1.0), 2.5, true)
	if is_boss:
		draw_arc(Vector2.ZERO, body_radius + 6.0, 0.0, TAU, 72, Color(1.0, 0.65, 0.18), 3.0, true)
	var current_core_color: Color = core_color
	if flash_time > 0.0:
		current_core_color = Color(1.0, 0.92, 0.82)
	draw_circle(Vector2.ZERO, body_radius * 0.6, current_core_color)
	_draw_health_bar()


func _draw_health_bar() -> void:
	var health_ratio: float = clamp(health / max_health, 0.0, 1.0)
	var bar_width: float = body_radius * 2.1
	var bar_height: float = 4.0
	if is_boss:
		bar_width = body_radius * 2.7
		bar_height = 7.0
	var bar_position: Vector2 = Vector2(-bar_width * 0.5, -body_radius - 12.0)
	draw_rect(Rect2(bar_position, Vector2(bar_width, bar_height)), Color(0.11, 0.06, 0.05))
	var bar_color: Color = Color(1.0, 0.47, 0.20)
	if is_boss:
		bar_color = Color(1.0, 0.28, 0.14)
	elif is_elite:
		bar_color = Color(0.38, 0.78, 1.0)
	draw_rect(Rect2(bar_position, Vector2(bar_width * health_ratio, bar_height)), bar_color)


func _update_collision_radius() -> void:
	if collision_shape == null:
		return
	var circle: CircleShape2D = collision_shape.shape as CircleShape2D
	if circle != null:
		circle.radius = body_radius


func _get_default_dash_cooldown() -> float:
	if enemy_type == "dasher" or is_boss:
		return 2.7
	return 0.0


func _get_default_dash_duration() -> float:
	if enemy_type == "dasher" or is_boss:
		return 0.34
	return 0.0


func _read_color(value: Variant, fallback: Color) -> Color:
	if value is Array:
		var parts: Array = value as Array
		if parts.size() >= 3:
			return Color(
				float(parts[0]),
				float(parts[1]),
				float(parts[2]),
				1.0
			)
	return fallback
