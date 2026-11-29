extends CanvasLayer
class_name ObjectiveTracker

var objective_definitions: Array[ObjectiveDefinition] = []
var external_states: Dictionary = {}
var objective_label: Label
var run_state_override := ""

func configure(definitions: Array[ObjectiveDefinition], gate: Node) -> void:
	objective_definitions = definitions.duplicate()
	_build_hud()
	if not EventBus.run_state_changed.is_connected(on_run_state_changed):
		EventBus.run_state_changed.connect(on_run_state_changed)
	if not EventBus.puzzle_flag_changed.is_connected(_on_puzzle_flag_changed):
		EventBus.puzzle_flag_changed.connect(_on_puzzle_flag_changed)
	if not EventBus.gate_state_changed.is_connected(_on_event_gate_state_changed):
		EventBus.gate_state_changed.connect(_on_event_gate_state_changed)
	if is_instance_valid(gate) and gate.get("is_open") != null:
		set_external_state("open_shutter", bool(gate.get("is_open")))
		if not gate.tree_exiting.is_connected(_on_gate_removed):
			gate.tree_exiting.connect(_on_gate_removed)
	_refresh()

func on_run_state_changed(state: String) -> void:
	if state == GameManager.STATE_CAUGHT:
		run_state_override = "SIGNAL LOST  /  RESTARTING"
	elif state == GameManager.STATE_COMPLETED:
		run_state_override = GameManager.chapter_title + " COMPLETE  /  YOU ESCAPED"
	else:
		run_state_override = ""
	_refresh()

func is_objective_completed(objective_id: String) -> bool:
	for definition in objective_definitions:
		if is_instance_valid(definition) and definition.objective_id == objective_id:
			return _is_completed(definition)
	return false

func set_external_state(objective_id: String, completed: bool) -> void:
	external_states[objective_id] = completed
	_refresh()

func _is_completed(definition: ObjectiveDefinition) -> bool:
	for flag_id in definition.required_puzzle_flags:
		if not GameManager.get_puzzle_flag(flag_id, false):
			return false
	if definition.requires_external_state:
		return bool(external_states.get(definition.objective_id, false))
	return true

func _on_event_gate_state_changed(gate_id: StringName, is_open: bool) -> void:
	if gate_id == &"Gate":
		set_external_state("open_shutter", is_open)

func _on_gate_removed() -> void:
	set_external_state("open_shutter", false)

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
	var lines := PackedStringArray()
	if not run_state_override.is_empty():
		lines.append(run_state_override)
	else:
		lines.append("CHAPTER OBJECTIVES")
		var all_completed := true
		for definition in objective_definitions:
			if not is_instance_valid(definition):
				continue
			var completed := _is_completed(definition)
			all_completed = all_completed and completed
			var marker := "[X]" if completed else "[ ]"
			lines.append("%s  %s" % [marker, definition.title])
			if not definition.description.is_empty():
				lines.append("     " + definition.description)
		objective_label.add_theme_color_override(
			"font_color",
			Color(0.45, 0.78, 0.62) if all_completed and not objective_definitions.is_empty() else Color(0.65, 0.70, 0.67)
		)
	objective_label.text = "\n".join(lines)
