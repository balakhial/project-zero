extends Node

signal run_state_changed(state: String)
signal noise_emitted(position: Vector2, loudness: float)
signal checkpoint_changed(position: Vector2)
signal puzzle_flag_changed(flag_id: String, value: bool)

const STATE_PLAYING := "playing"
const STATE_CAUGHT := "caught"
const STATE_COMPLETED := "completed"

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
		var progress: Dictionary = {"checkpoint_position": default_spawn_position, "puzzle_flags": {}, "completed_chapters": []}
		var save_service: Node = get_node_or_null("/root/SaveService")
		if is_instance_valid(save_service):
			var loaded_progress: Variant = save_service.call("load_chapter_progress", chapter_id, default_spawn_position, world_limits)
			if loaded_progress is Dictionary:
				progress = loaded_progress
		else:
			push_warning("SaveService autoload is unavailable; chapter progress will use defaults.")
		checkpoint_position = progress["checkpoint_position"]
		puzzle_flags = progress["puzzle_flags"]
		completed_chapters.clear()
		var saved_completed: Variant = progress.get("completed_chapters", [])
		if saved_completed is Array:
			for completed_id in saved_completed:
				completed_chapters.append(str(completed_id))
		_configured_chapter_id = chapter_id

func reset_run() -> void:
	state = STATE_PLAYING
	run_state_changed.emit(state)
	_publish_run_state(state)

func set_checkpoint(world_position: Vector2) -> void:
	if not world_limits.has_point(world_position):
		push_warning("Ignored a checkpoint outside the active chapter bounds.")
		return
	if checkpoint_position.distance_to(world_position) < 1.0:
		return
	checkpoint_position = world_position
	_persist_progress()
	checkpoint_changed.emit(checkpoint_position)
	_publish_checkpoint(checkpoint_position)

func set_puzzle_flag(flag_id: String, value: bool) -> void:
	if flag_id.is_empty():
		return
	if puzzle_flags.has(flag_id) and bool(puzzle_flags[flag_id]) == value:
		return
	puzzle_flags[flag_id] = value
	_persist_progress()
	puzzle_flag_changed.emit(flag_id, value)
	_publish_puzzle_flag(flag_id, value)

func get_puzzle_flag(flag_id: String, default_value: bool = false) -> bool:
	return bool(puzzle_flags.get(flag_id, default_value))

func is_chapter_completed(target_chapter_id: String) -> bool:
	return completed_chapters.has(target_chapter_id)

func report_noise(world_position: Vector2, loudness: float) -> void:
	noise_emitted.emit(world_position, loudness)
	_publish_noise(world_position, loudness)

func is_run_active() -> bool:
	return state == STATE_PLAYING

func mark_player_caught() -> void:
	if not is_run_active():
		return
	state = STATE_CAUGHT
	run_state_changed.emit(state)
	_publish_run_state(state)
	_restart_after_delay()

func complete_chapter() -> void:
	if not is_run_active():
		return
	state = STATE_COMPLETED
	if not completed_chapters.has(chapter_id):
		completed_chapters.append(chapter_id)
	_persist_progress()
	run_state_changed.emit(state)
	_publish_run_state(state)

func _persist_progress() -> void:
	var save_service: Node = get_node_or_null("/root/SaveService")
	if not is_instance_valid(save_service):
		push_warning("SaveService autoload is unavailable; progress could not be persisted.")
		return
	save_service.call("save_chapter_progress", chapter_id, checkpoint_position, puzzle_flags, completed_chapters)

func _get_event_bus() -> Node:
	return get_node_or_null("/root/EventBus")

func _publish_run_state(value: String) -> void:
	var event_bus := _get_event_bus()
	if is_instance_valid(event_bus):
		event_bus.call("publish_run_state", value)

func _publish_checkpoint(value: Vector2) -> void:
	var event_bus := _get_event_bus()
	if is_instance_valid(event_bus):
		event_bus.call("publish_checkpoint", value)

func _publish_puzzle_flag(flag_id: String, value: bool) -> void:
	var event_bus := _get_event_bus()
	if is_instance_valid(event_bus):
		event_bus.call("publish_puzzle_flag", flag_id, value)

func _publish_noise(world_position: Vector2, loudness: float) -> void:
	var event_bus := _get_event_bus()
	if is_instance_valid(event_bus):
		event_bus.call("publish_noise", world_position, loudness)

func _restart_after_delay() -> void:
	await get_tree().create_timer(1.4).timeout
	if state == STATE_CAUGHT:
		get_tree().reload_current_scene()
