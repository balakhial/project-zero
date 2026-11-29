extends Node
class_name GuardAlertPresenter

## Owns guard alert HUD and the visible directional sight indicator.

const DEFAULT_SIGHT_COLOR := Color(0.75, 0.18, 0.12, 0.24)
const DETECTED_SIGHT_COLOR := Color(0.95, 0.12, 0.08, 0.65)
const SECURITY_SIGHT_COLOR := Color(0.95, 0.30, 0.16, 0.62)
const HEARD_SIGHT_COLOR := Color(0.82, 0.58, 0.20, 0.5)

var alert_label: Label
var sight_line: Line2D
var visual_root: Node2D

func configure(target_visual_root: Node2D, detection_range: float) -> void:
	visual_root = target_visual_root
	var alert_layer := CanvasLayer.new()
	add_child(alert_layer)
	alert_label = Label.new()
	alert_label.text = "DETECTED  /  RUN"
	alert_label.visible = false
	alert_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	alert_label.position = Vector2(-150, 70)
	alert_label.add_theme_font_size_override("font_size", 22)
	alert_label.add_theme_color_override("font_color", Color(0.9, 0.22, 0.16))
	alert_layer.add_child(alert_label)

	sight_line = Line2D.new()
	sight_line.width = 2.0
	sight_line.default_color = DEFAULT_SIGHT_COLOR
	sight_line.points = PackedVector2Array([Vector2(0, -36), Vector2(detection_range, -36)])
	visual_root.add_child(sight_line)

func show_detected() -> void:
	alert_label.text = "DETECTED  /  RUN"
	alert_label.visible = true
	sight_line.default_color = DETECTED_SIGHT_COLOR

func show_investigating(message: String, sight_color: Color) -> void:
	alert_label.text = message
	alert_label.visible = true
	sight_line.default_color = sight_color

func clear_alert() -> void:
	alert_label.visible = false
	sight_line.default_color = DEFAULT_SIGHT_COLOR

func show_caught() -> void:
	alert_label.text = "CAUGHT  /  RESTARTING"
	alert_label.visible = true

func update_facing(facing: float, detection_range: float) -> void:
	visual_root.scale.x = facing
	sight_line.points = PackedVector2Array([
		Vector2(0, -36),
		Vector2(detection_range, -36)
	])
