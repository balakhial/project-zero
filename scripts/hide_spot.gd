extends Interactable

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
	label.text = "STORAGE"
	label.position = Vector2(-25, -137)
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color(0.36, 0.45, 0.42, 0.75))
	cabinet_visual.add_child(label)

func can_interact(actor: Node2D) -> bool:
	if not actor is CharacterBody2D:
		return false
	var candidate := actor as CharacterBody2D
	if is_instance_valid(occupant) and occupant != candidate:
		return false
	return candidate.global_position.distance_to(global_position + Vector2(0, -20)) <= INTERACTION_RANGE

func get_interaction_prompt(_actor: Node2D) -> String:
	return "E  /  HIDE IN CABINET"

func interact(actor: Node2D) -> void:
	if actor is CharacterBody2D:
		try_hide(actor as CharacterBody2D)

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
