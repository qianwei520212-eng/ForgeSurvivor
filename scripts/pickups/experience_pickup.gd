extends Area2D
class_name ExperiencePickup

signal collected(amount: int)

@export var amount: int = 1
@export var attraction_speed: float = 520.0

var target: Player
var is_collected: bool = false


func _ready() -> void:
	add_to_group("experience_pickups")
	body_entered.connect(_on_body_entered)
	queue_redraw()


func setup(player: Player, xp_amount: int) -> void:
	target = player
	amount = xp_amount


func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var distance: float = global_position.distance_to(target.global_position)
	if distance <= target.pickup_radius:
		global_position = global_position.move_toward(target.global_position, attraction_speed * delta)
	if distance <= 18.0:
		_collect()


func _on_body_entered(body: Node) -> void:
	if body is Player:
		_collect()


func _collect() -> void:
	if is_collected:
		return
	is_collected = true
	collected.emit(amount)
	queue_free()


func _draw() -> void:
	var diamond: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, -8.0),
		Vector2(7.0, 0.0),
		Vector2(0.0, 8.0),
		Vector2(-7.0, 0.0),
	])
	draw_colored_polygon(diamond, Color(0.18, 0.92, 0.92))
	draw_polyline(PackedVector2Array([
		Vector2(0.0, -8.0),
		Vector2(7.0, 0.0),
		Vector2(0.0, 8.0),
		Vector2(-7.0, 0.0),
		Vector2(0.0, -8.0),
	]), Color(0.78, 1.0, 1.0), 1.5, true)
