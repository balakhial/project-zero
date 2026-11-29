extends Node

## Owns disk serialization for chapter progress.
## GameManager remains the authoritative in-memory gameplay state.

const SAVE_PATH := "user://project_zero_save.cfg"
const SAVE_VERSION := 3

func load_chapter_progress(chapter_id: String, default_spawn: Vector2, world_bounds: Rect2) -> Dictionary:
	var progress := {
		"checkpoint_position": default_spawn,
		"puzzle_flags": {},
		"completed_chapters": []
	}
	if chapter_id.strip_edges().is_empty():
		push_warning("SaveService received an empty chapter ID.")
		return progress

	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error == ERR_FILE_NOT_FOUND:
		return progress
	if error != OK:
		push_warning("Could not read PROJECT ZERO save data. Using default progress.")
		return progress

	var version := int(config.get_value("meta", "version", 1))
	if version < 1 or version > SAVE_VERSION:
		push_warning("PROJECT ZERO save data has an unsupported version; using default progress.")
		return progress

	var completed_chapters: Array[String] = []
	var saved_completed: Variant = config.get_value("global", "completed_chapters", [])
	if saved_completed is Array:
		for completed_id in saved_completed:
			var id := str(completed_id).strip_edges()
			if not id.is_empty() and not completed_chapters.has(id):
				completed_chapters.append(id)
	progress["completed_chapters"] = completed_chapters

	var section := _chapter_section(chapter_id)
	var saved_chapter := str(config.get_value("progress", "chapter_id", chapter_id))
	var has_legacy_progress := version < 3 and saved_chapter == chapter_id
	var saved_position: Variant = default_spawn
	if config.has_section_key(section, "checkpoint_position"):
		saved_position = config.get_value(section, "checkpoint_position")
	elif has_legacy_progress:
		saved_position = config.get_value("progress", "checkpoint_position", default_spawn)

	if saved_position is Vector2:
		var position_value: Vector2 = saved_position
		if world_bounds.has_point(position_value):
			progress["checkpoint_position"] = position_value
		else:
			push_warning("PROJECT ZERO save checkpoint is outside the current chapter bounds.")
	else:
		push_warning("PROJECT ZERO save data contains an invalid checkpoint.")

	var saved_flags: Variant = config.get_value(section, "puzzle_flags", {})
	var puzzle_flags: Dictionary = {}
	if saved_flags is Dictionary:
		for key in saved_flags:
			var flag_id := str(key).strip_edges()
			if not flag_id.is_empty():
				puzzle_flags[flag_id] = bool(saved_flags[key])
	progress["puzzle_flags"] = puzzle_flags
	return progress

func save_chapter_progress(chapter_id: String, checkpoint_position: Vector2, puzzle_flags: Dictionary, completed_chapters: Array[String]) -> bool:
	if chapter_id.strip_edges().is_empty():
		push_warning("SaveService refused to save progress without a chapter ID.")
		return false

	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		push_warning("Could not read existing PROJECT ZERO save data before updating it.")
		return false

	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("global", "completed_chapters", completed_chapters)
	var section := _chapter_section(chapter_id)
	config.set_value(section, "checkpoint_position", checkpoint_position)
	config.set_value(section, "puzzle_flags", puzzle_flags)

	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save PROJECT ZERO progress. Error code: %s" % error)
		return false
	return true

func _chapter_section(chapter_id: String) -> String:
	return "chapter:" + chapter_id
