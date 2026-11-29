extends Resource
class_name ObjectiveDefinition

@export var objective_id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var required_puzzle_flags: Array[String] = []
@export var requires_external_state: bool = false

func validate_definition() -> PackedStringArray:
	var errors := PackedStringArray()
	if objective_id.strip_edges().is_empty():
		errors.append("Objective ID cannot be empty.")
	if title.strip_edges().is_empty():
		errors.append("Objective title cannot be empty.")
	if required_puzzle_flags.is_empty() and not requires_external_state:
		errors.append("Objective must define at least one completion condition.")
	for flag_id in required_puzzle_flags:
		if flag_id.strip_edges().is_empty():
			errors.append("Objective '%s' contains an empty puzzle flag." % objective_id)
	return errors
