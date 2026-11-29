extends Node

signal run_state_changed(state: String)
signal noise_emitted(position: Vector2, loudness: float)
signal checkpoint_changed(position: Vector2)
signal puzzle_flag_changed(flag_id: String, value: bool)

const STATE_PLAYING := "playing"
const STATE_CAUGHT := "caught"
const STATE_COMPLETED := "completed"
const SAVE_PATH := "user://project_zero_save.cfg"
const SAVE_VERSION := 3

var state := STATE_PLAYING
var checkpoint_position := Vector2(120, 620)
var chapter_id := "chapter_01"
var chapter_title := "CHAPTER 01"
var chapter_subtitle := "THE SILENT STATION"
var next_chapter_id := ""
var world_limits := Rect2(0.0, 0.0, 2600.0, 720.0)
var default_spawn_position := Vector2(120, 620)
var puzzle_flags: Dictionary = {}
var completed_chapters: Array[String] = []
var _configured_chapter_id := ""

func configure_chapter(definition: Resource) -> void:
	if definition == null:
		push_error("GameManager received an empty chapter definition.")
		return

	chapter_id = str(definition.get("chapter_id"))
	chapter_title = str(definition.get("chapter_title"))
	chapter_subtitle = str(definition.get("chapter_subtitle"))
	next_chapter_id = str(definition.get("next_chapter_id"))
	world_limits = definition.get("save_bounds")
	default_spawn_position = definition.get("spawn_position")

	if _configured_chapter_id != chapter_id:
		checkpoint_position = default_spawn_position
		puzzle_flags.clear()
		_load_progress()
		_configured_chapter_id = chapter_id

func reset_run() -> void:
	state = STATE_PLAYING
	run_state_changed.emit(state)
	EventBus.publish_run_state(state)

func set_checkpoint(world_position: Vector2) -> void:
	if not world_limits.has_point(world_position):
		push_warning("Ignored a checkpoint outside the active chapter bounds.")
		return
	if checkpoint_position.distance_to(world_position) < 1.0:
		return
	checkpoint_position = world_position
	_save_progress()
	checkpoint_changed.emit(checkpoint_position)
	EventBus.publish_checkpoint(checkpoint_position)

func set_puzzle_flag(flag_id: String, value: bool) -> void:
	if flag_id.is_empty():
		return
	if puzzle_flags.has(flag_id) and bool(puzzle_flags[flag_id]) == value:
		return
	puzzle_flags[flag_id] = value
	_save_progress()
	puzzle_flag_changed.emit(flag_id, value)
	EventBus.publish_puzzle_flag(flag_id, value)

func get_puzzle_flag(flag_id: String, default_value: bool = false) -> bool:
	return bool(puzzle_flags.get(flag_id, default_value))

func is_chapter_completed(target_chapter_id: String) -> bool:
	return completed_chapters.has(target_chapter_id)

func report_noise(world_position: Vector2, loudness: float) -> void:
	noise_emitted.emit(world_position, loudness)
	EventBus.publish_noise(world_position, loudness)

func is_run_active() -> bool:
	return state == STATE_PLAYING

func mark_player_caught() -> void:
	if not is_run_active():
		return
	state = STATE_CAUGHT
	run_state_changed.emit(state)
	EventBus.publish_run_state(state)
	_restart_after_delay()

func complete_chapter() -> void:
	if not is_run_active():
		return
	state = STATE_COMPLETED
	if not completed_chapters.has(chapter_id):
		completed_chapters.append(chapter_id)
	_save_progress()
	run_state_changed.emit(state)
	EventBus.publish_run_state(state)

func _chapter_section() -> String:
	return "chapter:" + chapter_id

func _load_progress() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		return

	var version := int(config.get_value("meta", "version", 1))
	if version < 1 or version > SAVE_VERSION:
		push_warning("PROJECT ZERO save data has an unsupported version; using default progress.")
		return

	var saved_completed: Variant = config.get_value("global", "completed_chapters", [])
	if saved_completed is Array:
		for completed_id in saved_completed:
			var id := str(completed_id)
			if not id.is_empty() and not completed_chapters.has(id):
				completed_chapters.append(id)

	var section := _chapter_section()
	var saved_chapter := str(config.get_value("progress", "chapter_id", chapter_id))
	var has_legacy_progress := version < 3 and saved_chapter == chapter_id
	var saved_position: Variant = default_spawn_position
	if config.has_section_key(section, "checkpoint_position"):
		saved_position = config.get_value(section, "checkpoint_position")
	elif has_legacy_progress:
		saved_position = config.get_value("progress", "checkpoint_position", default_spawn_position)

	if saved_position is Vector2:
		var position_value: Vector2 = saved_position
		if world_limits.has_point(position_value):
			checkpoint_position = position_value
		else:
			push_warning("PROJECT ZERO save checkpoint is outside the current chapter bounds.")
	else:
		push_warning("PROJECT ZERO save data contains an invalid checkpoint.")

	var saved_flags: Variant = config.get_value(section, "puzzle_flags", {})
	if saved_flags is Dictionary:
		for key in saved_flags:
			puzzle_flags[str(key)] = bool(saved_flags[key])

func _save_progress() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		push_warning("Could not read existing PROJECT ZERO save data before updating it.")
		return

	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("global", "completed_chapters", completed_chapters)
	var section := _chapter_section()
	config.set_value(section, "checkpoint_position", checkpoint_position)
	config.set_value(section, "puzzle_flags", puzzle_flags)

	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save PROJECT ZERO progress. Error code: %s" % error)

func _restart_after_delay() -> void:
	await get_tree().create_timer(1.4).timeout
	if state == STATE_CAUGHT:
		get_tree().reload_current_scene()
