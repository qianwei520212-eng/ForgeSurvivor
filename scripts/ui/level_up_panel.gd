extends Control
class_name LevelUpPanel

signal upgrade_selected(upgrade: Dictionary)

@export var open_sfx: AudioStream
@export var select_sfx: AudioStream

var buttons: Array[Button] = []
var choices: Array[Dictionary] = []
var audio_player: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	_build_ui()


func _build_ui() -> void:
	theme = preload("res://themes/main_ui_theme.tres")
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel: PanelContainer = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -300.0
	panel.offset_top = -190.0
	panel.offset_right = 300.0
	panel.offset_bottom = 190.0
	add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)

	var title: Label = Label.new()
	title.text = tr("UI_CORE_UPGRADE")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	for index: int in range(3):
		var button: Button = Button.new()
		button.custom_minimum_size = Vector2(560.0, 86.0)
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.pressed.connect(_on_choice_pressed.bind(index))
		box.add_child(button)
		buttons.append(button)


func open(options: Array[Dictionary]) -> void:
	choices = options
	for index: int in range(buttons.size()):
		var button: Button = buttons[index]
		if index < choices.size():
			var upgrade: Dictionary = choices[index]
			var name: String = tr(str(upgrade.get("name_key", upgrade.get("name", "UI_UPGRADE_UNKNOWN_NAME"))))
			var rarity: String = str(upgrade.get("rarity", "Common"))
			var rarity_label: String = tr(_get_rarity_key(rarity))
			var category: String = tr(str(upgrade.get("category", "CATEGORY_SPECIAL")))
			var description: String = tr(str(upgrade.get("desc_key", upgrade.get("description", "UI_UPGRADE_UNKNOWN_DESCRIPTION"))))
			button.visible = true
			button.text = "%s\n%s | %s\n%s" % [name, rarity_label, category, description]
			button.add_theme_color_override("font_color", _get_rarity_color(rarity))
		else:
			button.visible = false
	visible = true
	_play_sfx(open_sfx)
	get_tree().paused = true


func is_open() -> bool:
	return visible


func _on_choice_pressed(index: int) -> void:
	if index >= choices.size():
		return
	var choice: Dictionary = choices[index]
	_play_sfx(select_sfx)
	visible = false
	get_tree().paused = false
	upgrade_selected.emit(choice)


func _play_sfx(stream: AudioStream) -> void:
	if stream == null or audio_player == null:
		return
	audio_player.stream = stream
	audio_player.play()


func _get_rarity_color(rarity: String) -> Color:
	match rarity:
		"Common":
			return Color(0.92, 0.94, 0.88)
		"Rare":
			return Color(0.40, 0.72, 1.0)
		"Epic":
			return Color(0.95, 0.56, 1.0)
		"Legendary":
			return Color(1.0, 0.76, 0.22)
		_:
			return Color.WHITE


func _get_rarity_key(rarity: String) -> String:
	match rarity:
		"Common":
			return "RARITY_COMMON"
		"Rare":
			return "RARITY_RARE"
		"Epic":
			return "RARITY_EPIC"
		"Legendary":
			return "RARITY_LEGENDARY"
		_:
			return "RARITY_COMMON"
