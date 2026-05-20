extends Control
class_name ShopPanel

signal continue_pressed

@export var open_sfx: AudioStream
@export var continue_sfx: AudioStream

var title_label: Label
var body_label: Label
var continue_button: Button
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
	dim.color = Color(0.0, 0.0, 0.0, 0.68)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel: PanelContainer = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -260.0
	panel.offset_top = -150.0
	panel.offset_right = 260.0
	panel.offset_bottom = 150.0
	add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	title_label = Label.new()
	title_label.text = tr("SHOP_TITLE")
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title_label)

	body_label = Label.new()
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.text = tr("SHOP_BODY_PLACEHOLDER")
	box.add_child(body_label)

	continue_button = Button.new()
	continue_button.text = tr("SHOP_START_NEXT_WAVE")
	continue_button.custom_minimum_size = Vector2(360.0, 48.0)
	continue_button.pressed.connect(_on_continue_pressed)
	box.add_child(continue_button)


func open(completed_wave: int, kills: int) -> void:
	title_label.text = tr("SHOP_TITLE_WAVE_COMPLETE_FORMAT") % completed_wave
	body_label.text = (tr("SHOP_BODY_KILLS_FORMAT") % kills) + "\n\n" + tr("SHOP_BODY_PLACEHOLDER")
	continue_button.text = tr("SHOP_START_WAVE_FORMAT") % (completed_wave + 1)
	visible = true
	_play_sfx(open_sfx)
	get_tree().paused = true


func close() -> void:
	visible = false
	get_tree().paused = false


func _on_continue_pressed() -> void:
	_play_sfx(continue_sfx)
	continue_pressed.emit()


func _play_sfx(stream: AudioStream) -> void:
	if stream == null or audio_player == null:
		return
	audio_player.stream = stream
	audio_player.play()
