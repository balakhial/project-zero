extends Node2D

const INTERACTION_RANGE := 105.0

var occupant: CharacterBody2D
var cabinet_visual: Node2D

func _ready() -> void:
	name = "HideSpot"
	add_to_group("hide_spot")
	_build_visual()

func _build_visual() -> void:
	cabinet_visual = Node2D.new()
	cabinet_visual.z_index = 2
	add_child(cabinet_visual)

	var shadow := ColorRect.new()
	shadow.position = Vector2(-51, -108)
	shadow.size = Vector2(102, 110)
	shadow.color = Color(0.012, 0.020, 0.023, 0.95)
	cabinet_visual.add_child(shadow)

	var body := ColorRect.new()
	body.position = Vector2(-47, -112)
	body.size = Vector2(94, 108)
	body.color = Color(0.075, 0.095, 0.098)
	cabinet_visual.add_child(body)

	var door := ColorRect.new()
	door.position = Vector2(-39, -103)
	door.size = Vector2(78, 91)
	door.color = Color(0.105, 0.128, 0.128)
	cabinet_visual.add_child(door)

	var seam := ColorRect.new()
	seam.position = Vector2(0, -103)
	seam.size = Vector2(2, 91)
	seam.color = Color(0.035, 0.052, 0.054)
	cabinet_visual.add_child(seam)

	var handle := ColorRect.new()
	handle.position = Vector2(27, -62)
	handle.size = Vector2(3, 13)
	handle.color = Color(0.38, 0.42, 0.38)
	cabinet_visual.add_child(handle)

	var label := Label.new()
	label.text = "E  /  HIDE"
	label.position = Vector2(-35, -137)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(0.56, 0.67, 0.62, 0.85))
	cabinet_visual.add_child(label)

func try_hide(candidate: CharacterBody2D) -> bool:
	if is_instance_valid(occupant):
		return false
	if candidate.global_position.distance_to(global_position + Vector2(0, -20)) > INTERACTION_RANGE:
		return false

	occupant = candidate
	candidate.call("set_hidden_state", true, self)
	return true

func release_player(candidate: CharacterBody2D) -> void:
	if occupant != candidate:
		return
	occupant = null
	candidate.call("set_hidden_state", false, null)
