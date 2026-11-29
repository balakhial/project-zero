extends CanvasLayer
class_name ObjectiveTracker

const OBJECTIVE_SCRIPT = preload("res://scripts/objective_definition.gd")

var objective_definitions: Array[ObjectiveDefinition] = []
var external_states: Dictionary = {}
var objective_label: Label

func configure(definitions: Array[ObjectiveDefinition], gate: Node) -> void:
	objective_definitions = definitions.duplicate()
	_build_hud()
	if not GameManager.puzzle_flag_changed.is_connected(_on_puzzle_flag_changed):
		GameManager.puzzle_flag_changed.connect(_on_puzzle_flag_changed)
	if is_instance_valid(gate) and gate.has_signal("open_state_changed"):
		var gate_callback := Callable(self, "_on_gate_state_changed")
		if not gate.is_connected("open_state_changed", gate_callback):
			gate.connect("open_state_changed", gate_callback)
		if gate.get("is_open") != null:
			set_external_state("open_shutter", bool(gate.get("is_open")))
	_refresh()

func set_external_state(objective_id: String, completed: bool) -> void:
	external_states[objective_id] = completed
	_refresh()

func _on_gate_state_changed(is_open: bool) -> void:
	set_external_state("open_shutter", is_open)

func _on_puzzle_flag_changed(_flag_id: String, _value: bool) -> void:
	_refresh()

func _build_hud() -> void:
	objective_label = Label.new()
	objective_label.position = Vector2(28.0, 88.0)
	objective_label.add_theme_font_size_override("font_size", 13)
	objective_label.add_theme_color_override("font_color", Color(0.65, 0.70, 0.67))
	objective_label.add_theme_constant_override("line_spacing", 5)
	add_child(objective_label)

func _refresh() -> void:
	if not is_instance_valid(objective_label):
		return
	var lines := PackedStringArray(["CHAPTER OBJECTIVES"])
	var all_completed := true
	for definition in objective_definitions:
		if not is_instance_valid(definition):
			continue
		var completed := true
		for flag_id in definition.required_puzzle_flags:
			if not GameManager.get_puzzle_flag(flag_id, false):
				completed = false
				break
		if definition.requires_external_state:
			completed = completed and bool(external_states.get(definition.objective_id, false))
		all_completed = all_completed and completed
		var marker := "[X]" if completed else "[ ]"
		lines.append("%s  %s" % [marker, definition.title])
		if not definition.description.is_empty():
			lines.append("     " + definition.description)
	objective_label.text = "\n".join(lines)
	objective_label.add_theme_color_override(
		"font_color",
		Color(0.45, 0.78, 0.62) if all_completed and not objective_definitions.is_empty() else Color(0.65, 0.70, 0.67)
	)
