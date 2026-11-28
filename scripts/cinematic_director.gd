extends Node

const INTRO_TITLE := "CHAPTER 01"
const INTRO_SUBTITLE := "THE SILENT STATION"

var overlay_layer: CanvasLayer
var top_bar: ColorRect
var bottom_bar: ColorRect
var title_label: Label
var subtitle_label: Label
var status_label: Label
var active_tween: Tween

func _ready() -> void:
	_build_overlay()
	GameManager.run_state_changed.connect(_on_run_state_changed)
	_play_intro()

func _build_overlay() -> void:
	overlay_layer = CanvasLayer.new()
	overlay_layer.layer = 8
	add_child(overlay_layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(root)

	top_bar = ColorRect.new()
	top_bar.color = Color(0.005, 0.008, 0.01, 0.92)
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 54.0
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_bar)

	bottom_bar = ColorRect.new()
	bottom_bar.color = Color(0.005, 0.008, 0.01, 0.92)
	bottom_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.offset_top = -54.0
	bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bottom_bar)

	title_label = Label.new()
	title_label.text = INTRO_TITLE
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title_label.offset_left = -360.0
	title_label.offset_right = 360.0
	title_label.offset_top = -44.0
	title_label.offset_bottom = 0.0
	title_label.add_theme_font_size_override("font_size", 17)
	title_label.add_theme_color_override("font_color", Color(0.78, 0.84, 0.80))
	title_label.modulate.a = 0.0
	root.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.text = INTRO_SUBTITLE
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	subtitle_label.offset_left = -440.0
	subtitle_label.offset_right = 440.0
	subtitle_label.offset_top = -5.0
	subtitle_label.offset_bottom = 45.0
	subtitle_label.add_theme_font_size_override("font_size", 30)
	subtitle_label.add_theme_color_override("font_color", Color(0.91, 0.93, 0.88))
	subtitle_label.modulate.a = 0.0
	root.add_child(subtitle_label)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	status_label.offset_left = -500.0
	status_label.offset_right = 500.0
	status_label.offset_top = -24.0
	status_label.offset_bottom = 24.0
	status_label.add_theme_font_size_override("font_size", 25)
	status_label.add_theme_color_override("font_color", Color(0.86, 0.88, 0.82))
	status_label.modulate.a = 0.0
	root.add_child(status_label)

func _play_intro() -> void:
	title_label.modulate.a = 0.0
	subtitle_label.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(title_label, "modulate:a", 1.0, 0.65)
	tween.parallel().tween_property(subtitle_label, "modulate:a", 1.0, 0.9)
	tween.tween_interval(1.7)
	tween.tween_property(title_label, "modulate:a", 0.0, 0.65)
	tween.parallel().tween_property(subtitle_label, "modulate:a", 0.0, 0.65)
	tween.tween_property(top_bar, "offset_bottom", 0.0, 0.55)
	tween.parallel().tween_property(bottom_bar, "offset_top", 0.0, 0.55)

func _on_run_state_changed(state: String) -> void:
	match state:
		GameManager.STATE_CAUGHT:
			_show_status("SIGNAL LOST  /  REINITIALIZING", Color(0.92, 0.27, 0.19))
		GameManager.STATE_COMPLETED:
			_show_status("CHAPTER 01  /  COMPLETE", Color(0.52, 0.84, 0.68))

func _show_status(message: String, tint: Color) -> void:
	if is_instance_valid(active_tween) and active_tween.is_running():
		active_tween.kill()
	status_label.text = message
	status_label.add_theme_color_override("font_color", tint)
	status_label.modulate.a = 0.0
	top_bar.offset_bottom = 38.0
	bottom_bar.offset_top = -38.0
	active_tween = create_tween()
	active_tween.tween_property(status_label, "modulate:a", 1.0, 0.3)
	active_tween.tween_interval(1.0)
	if message.begins_with("CHAPTER"):
		active_tween.tween_property(status_label, "modulate:a", 1.0, 0.2)
	else:
		active_tween.tween_property(status_label, "modulate:a", 0.0, 0.4)
		active_tween.parallel().tween_property(top_bar, "offset_bottom", 0.0, 0.4)
		active_tween.parallel().tween_property(bottom_bar, "offset_top", 0.0, 0.4)
