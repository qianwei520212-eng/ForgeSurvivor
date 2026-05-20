extends RefCounted
class_name PlaceholderSpriteFactory


static func create_player_frames() -> SpriteFrames:
	var frames: SpriteFrames = _create_empty_frames()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 4.0)
	frames.add_frame("idle", _make_player_texture(Color(0.08, 0.10, 0.12), Color(0.16, 0.19, 0.22)))
	frames.add_frame("idle", _make_player_texture(Color(0.10, 0.12, 0.14), Color(0.18, 0.21, 0.24)))

	frames.add_animation("move")
	frames.set_animation_speed("move", 8.0)
	frames.add_frame("move", _make_player_texture(Color(0.10, 0.13, 0.15), Color(0.18, 0.22, 0.25)))
	frames.add_frame("move", _make_player_texture(Color(0.07, 0.09, 0.11), Color(0.15, 0.18, 0.21)))

	frames.add_animation("hit")
	frames.set_animation_speed("hit", 10.0)
	frames.add_frame("hit", _make_player_texture(Color(0.78, 0.08, 0.05), Color(0.42, 0.04, 0.03)))
	return frames


static func create_enemy_frames(enemy_type: String, body_color: Color, core_color: Color, radius: float, sprite_path: String, elite: bool, boss: bool) -> SpriteFrames:
	var frames: SpriteFrames = _create_empty_frames()
	var base_texture: Texture2D = _load_texture(sprite_path)
	if base_texture == null:
		base_texture = _make_enemy_texture(enemy_type, body_color, core_color, radius, elite, boss, false, 1.0)

	frames.add_animation("move")
	frames.set_animation_speed("move", 7.0)
	frames.add_frame("move", base_texture)
	frames.add_frame("move", _make_enemy_texture(enemy_type, body_color.lightened(0.08), core_color.lightened(0.10), radius, elite, boss, false, 0.94))

	frames.add_animation("hit")
	frames.set_animation_speed("hit", 12.0)
	frames.add_frame("hit", _make_enemy_texture(enemy_type, Color.WHITE, Color(1.0, 0.92, 0.82), radius, elite, boss, false, 1.0))

	frames.add_animation("death")
	frames.set_animation_speed("death", 10.0)
	frames.add_frame("death", _make_enemy_texture(enemy_type, body_color, core_color, radius, elite, boss, false, 1.0))
	frames.add_frame("death", _make_enemy_texture(enemy_type, body_color.darkened(0.25), core_color.darkened(0.35), radius, elite, boss, true, 1.22))
	return frames


static func _create_empty_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	return frames


static func _load_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		return null
	var texture: Texture2D = load(path) as Texture2D
	return texture


static func _make_player_texture(shell_color: Color, core_color: Color) -> ImageTexture:
	var size: int = 72
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var center: Vector2 = Vector2(size * 0.5, size * 0.5)
	_draw_disc(image, center, 23.0, shell_color)
	_draw_ring(image, center, 25.0, 2.0, Color(0.82, 0.86, 0.82))
	_draw_disc(image, center, 16.0, core_color)
	_draw_rect(image, Rect2(center + Vector2(-12.0, -6.0), Vector2(26.0, 4.0)), Color(1.0, 0.18, 0.08))
	_draw_rect(image, Rect2(center + Vector2(-12.0, 4.0), Vector2(26.0, 4.0)), Color(0.12, 0.58, 1.0))
	return ImageTexture.create_from_image(image)


static func _make_enemy_texture(enemy_type: String, body_color: Color, core_color: Color, radius: float, elite: bool, boss: bool, fading: bool, pulse_scale: float) -> ImageTexture:
	var padded_radius: float = max(18.0, radius * 1.45)
	var size: int = int(ceil(padded_radius * 2.0 + 18.0))
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var center: Vector2 = Vector2(size * 0.5, size * 0.5)
	var alpha: float = 1.0
	if fading:
		alpha = 0.42
	var body: Color = Color(body_color.r, body_color.g, body_color.b, alpha)
	var core: Color = Color(core_color.r, core_color.g, core_color.b, alpha)
	var draw_radius: float = radius * pulse_scale

	match enemy_type:
		"fast":
			_draw_ellipse(image, center, Vector2(draw_radius * 0.72, draw_radius * 1.15), body)
			_draw_disc(image, center, draw_radius * 0.42, core)
		"brute":
			_draw_disc(image, center, draw_radius, body)
			_draw_rect(image, Rect2(center - Vector2(draw_radius * 0.54, draw_radius * 0.38), Vector2(draw_radius * 1.08, draw_radius * 0.76)), core)
		"dasher":
			_draw_triangle(image, center + Vector2(draw_radius * 0.95, 0.0), center + Vector2(-draw_radius * 0.65, -draw_radius * 0.88), center + Vector2(-draw_radius * 0.65, draw_radius * 0.88), body)
			_draw_disc(image, center + Vector2(-draw_radius * 0.12, 0.0), draw_radius * 0.36, core)
		"death_exploder":
			_draw_disc(image, center, draw_radius, body)
			_draw_ring(image, center, draw_radius * 0.72, 2.0, Color(1.0, 0.62, 0.12, alpha))
			_draw_disc(image, center, draw_radius * 0.34, core)
		_:
			_draw_disc(image, center, draw_radius, body)
			_draw_disc(image, center, draw_radius * 0.58, core)

	if elite:
		_draw_ring(image, center, draw_radius + 3.0, 2.0, Color(0.55, 0.85, 1.0, alpha))
	if boss:
		_draw_ring(image, center, draw_radius + 6.0, 3.0, Color(1.0, 0.68, 0.16, alpha))

	return ImageTexture.create_from_image(image)


static func _draw_disc(image: Image, center: Vector2, radius: float, color: Color) -> void:
	var radius_sq: float = radius * radius
	var min_x: int = max(0, int(floor(center.x - radius)))
	var max_x: int = min(image.get_width() - 1, int(ceil(center.x + radius)))
	var min_y: int = max(0, int(floor(center.y - radius)))
	var max_y: int = min(image.get_height() - 1, int(ceil(center.y + radius)))
	for y: int in range(min_y, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			if center.distance_squared_to(Vector2(x, y)) <= radius_sq:
				image.set_pixel(x, y, color)


static func _draw_ellipse(image: Image, center: Vector2, radii: Vector2, color: Color) -> void:
	var min_x: int = max(0, int(floor(center.x - radii.x)))
	var max_x: int = min(image.get_width() - 1, int(ceil(center.x + radii.x)))
	var min_y: int = max(0, int(floor(center.y - radii.y)))
	var max_y: int = min(image.get_height() - 1, int(ceil(center.y + radii.y)))
	for y: int in range(min_y, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			var point: Vector2 = Vector2((float(x) - center.x) / radii.x, (float(y) - center.y) / radii.y)
			if point.length_squared() <= 1.0:
				image.set_pixel(x, y, color)


static func _draw_ring(image: Image, center: Vector2, radius: float, width: float, color: Color) -> void:
	var outer_sq: float = radius * radius
	var inner_radius: float = max(0.0, radius - width)
	var inner_sq: float = inner_radius * inner_radius
	var min_x: int = max(0, int(floor(center.x - radius)))
	var max_x: int = min(image.get_width() - 1, int(ceil(center.x + radius)))
	var min_y: int = max(0, int(floor(center.y - radius)))
	var max_y: int = min(image.get_height() - 1, int(ceil(center.y + radius)))
	for y: int in range(min_y, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			var distance_sq: float = center.distance_squared_to(Vector2(x, y))
			if distance_sq <= outer_sq and distance_sq >= inner_sq:
				image.set_pixel(x, y, color)


static func _draw_rect(image: Image, rect: Rect2, color: Color) -> void:
	var min_x: int = max(0, int(floor(rect.position.x)))
	var max_x: int = min(image.get_width() - 1, int(ceil(rect.position.x + rect.size.x)))
	var min_y: int = max(0, int(floor(rect.position.y)))
	var max_y: int = min(image.get_height() - 1, int(ceil(rect.position.y + rect.size.y)))
	for y: int in range(min_y, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			image.set_pixel(x, y, color)


static func _draw_triangle(image: Image, a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var min_x: int = max(0, int(floor(min(a.x, min(b.x, c.x)))))
	var max_x: int = min(image.get_width() - 1, int(ceil(max(a.x, max(b.x, c.x)))))
	var min_y: int = max(0, int(floor(min(a.y, min(b.y, c.y)))))
	var max_y: int = min(image.get_height() - 1, int(ceil(max(a.y, max(b.y, c.y)))))
	for y: int in range(min_y, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			var point: Vector2 = Vector2(x, y)
			if _point_in_triangle(point, a, b, c):
				image.set_pixel(x, y, color)


static func _point_in_triangle(point: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var denominator: float = ((b.y - c.y) * (a.x - c.x)) + ((c.x - b.x) * (a.y - c.y))
	if abs(denominator) <= 0.001:
		return false
	var first: float = (((b.y - c.y) * (point.x - c.x)) + ((c.x - b.x) * (point.y - c.y))) / denominator
	var second: float = (((c.y - a.y) * (point.x - c.x)) + ((a.x - c.x) * (point.y - c.y))) / denominator
	var third: float = 1.0 - first - second
	return first >= 0.0 and second >= 0.0 and third >= 0.0
