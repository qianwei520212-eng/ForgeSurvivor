extends Control
class_name HUD

var level_label: Label
var wave_label: Label
var timer_label: Label
var kills_label: Label
var gold_label: Label
var xp_bar: ProgressBar
var weapons_label: Label
var message_label: Label
var hurt_overlay: ColorRect
var message_time: float = 0.0
var hurt_overlay_time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _process(delta: float) -> void:
	if message_time > 0.0:
		message_time = max(0.0, message_time - delta)
		message_label.modulate.a = min(1.0, message_time)
	if hurt_overlay_time > 0.0:
		hurt_overlay_time = max(0.0, hurt_overlay_time - delta)
	var hurt_alpha: float = clamp(hurt_overlay_time / 0.24, 0.0, 1.0)
	hurt_overlay.color = Color(0.85, 0.02, 0.0, 0.22 * hurt_alpha)


func _build_ui() -> void:
	theme = preload("res://themes/main_ui_theme.tres")
	hurt_overlay = ColorRect.new()
	hurt_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	hurt_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hurt_overlay.color = Color(0.85, 0.02, 0.0, 0.0)
	add_child(hurt_overlay)

	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(16.0, 16.0)
	panel.custom_minimum_size = Vector2(330.0, 238.0)
	add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)

	wave_label = Label.new()
	wave_label.text = tr("UI_WAVE_FORMAT") % 1
	box.add_child(wave_label)

	timer_label = Label.new()
	timer_label.text = tr("UI_TIME_FORMAT") % 60
	box.add_child(timer_label)

	kills_label = Label.new()
	kills_label.text = tr("UI_KILLS_FORMAT") % 0
	box.add_child(kills_label)

	gold_label = Label.new()
	gold_label.text = tr("UI_GOLD_FORMAT") % 0
	box.add_child(gold_label)

	level_label = Label.new()
	level_label.text = tr("UI_LEVEL_HP_FORMAT") % [1, 100, 100]
	box.add_child(level_label)

	xp_bar = ProgressBar.new()
	xp_bar.min_value = 0.0
	xp_bar.max_value = 5.0
	xp_bar.value = 0.0
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(270.0, 16.0)
	box.add_child(xp_bar)

	weapons_label = Label.new()
	weapons_label.text = tr("UI_WEAPONS_NONE")
	weapons_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(weapons_label)

	message_label = Label.new()
	message_label.position = Vector2(16.0, 246.0)
	message_label.modulate.a = 0.0
	add_child(message_label)


func update_stats(stats: Dictionary) -> void:
	var level: int = int(stats.get("level", 1))
	var experience: int = int(stats.get("experience", 0))
	var next_level: int = int(stats.get("experience_to_next", 1))
	var health: float = float(stats.get("health", 1.0))
	var max_health: float = float(stats.get("max_health", 1.0))
	var gold: int = int(stats.get("gold", 0))
	level_label.text = tr("UI_LEVEL_HP_FORMAT") % [level, int(health), int(max_health)]
	gold_label.text = tr("UI_GOLD_FORMAT") % gold
	xp_bar.max_value = max(1, next_level)
	xp_bar.value = clamp(experience, 0, next_level)
	weapons_label.text = _format_weapon_text(stats.get("weapons", []))


func show_message(text: String) -> void:
	message_label.text = text
	message_time = 2.2
	message_label.modulate.a = 1.0


func update_wave(stats: Dictionary) -> void:
	var wave: int = int(stats.get("wave", 1))
	var time_left: float = float(stats.get("time_left", 60.0))
	var kills: int = int(stats.get("kills", 0))
	wave_label.text = tr("UI_WAVE_FORMAT") % wave
	timer_label.text = tr("UI_TIME_FORMAT") % int(ceil(time_left))
	kills_label.text = tr("UI_KILLS_FORMAT") % kills


func show_hurt_feedback() -> void:
	hurt_overlay_time = 0.24


func _format_weapon_text(raw_weapons: Variant) -> String:
	var weapon_data: Array = raw_weapons as Array
	if weapon_data.is_empty():
		return tr("UI_WEAPONS_NONE")
	var text: String = tr("UI_WEAPONS_HEADER")
	for item: Variant in weapon_data:
		var weapon: Dictionary = item as Dictionary
		var weapon_name: String = tr(str(weapon.get("name_key", "WEAPON_GENERIC")))
		var weapon_level: int = int(weapon.get("level", 1))
		text += "\n" + (tr("UI_WEAPON_LEVEL_FORMAT") % [weapon_name, weapon_level])
	return text
