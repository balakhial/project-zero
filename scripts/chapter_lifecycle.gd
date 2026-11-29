extends Node

## Owns chapter validation, construction, teardown, and automatic progression.
## Main remains responsible for application-level UI and input.

signal chapter_loaded(definition: ChapterDefinition, builder: Node2D)
signal chapter_unloaded(chapter_id: String)
signal chapter_load_failed(chapter_id: String, errors: PackedStringArray)
signal transition_started(from_chapter_id: String, to_chapter_id: String)
signal transition_finished(chapter_id: String)

const CHAPTER_CATALOG_SCRIPT = preload("res://scripts/chapter_catalog.gd")

@export_range(0.0, 10.0, 0.1) var transition_delay := 1.8

var current_definition: ChapterDefinition
var current_builder: Node2D
var transition_in_progress := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not EventBus.run_state_changed.is_connected(_on_run_state_changed):
		EventBus.run_state_changed.connect(_on_run_state_changed)

func load_chapter(target_chapter_id: String) -> bool:
	if is_instance_valid(current_builder):
		push_warning("ChapterLifecycle refused to replace an active chapter without unloading it first.")
		return false

	var definition: ChapterDefinition = CHAPTER_CATALOG_SCRIPT.get_definition(target_chapter_id)
	if definition == null:
		var missing_errors := PackedStringArray(["Unknown chapter ID: %s" % target_chapter_id])
		chapter_load_failed.emit(target_chapter_id, missing_errors)
		push_error(missing_errors[0])
		return false

	var validation_errors := definition.validate_definition()
	var next_chapter_error := CHAPTER_CATALOG_SCRIPT.validate_next_chapter(definition)
	if not next_chapter_error.is_empty():
		validation_errors.append(next_chapter_error)
	if not validation_errors.is_empty():
		for validation_error in validation_errors:
			push_error("Invalid chapter '%s': %s" % [target_chapter_id, validation_error])
		chapter_load_failed.emit(target_chapter_id, validation_errors)
		return false

	var builder := Node2D.new()
	builder.name = "LevelBuilder"
	builder.process_mode = Node.PROCESS_MODE_PAUSABLE
	builder.set_script(definition.builder_script)
	if not builder.has_method("build"):
		var builder_errors := PackedStringArray(["Chapter builder for '%s' must implement build(definition)." % target_chapter_id])
		chapter_load_failed.emit(target_chapter_id, builder_errors)
		push_error(builder_errors[0])
		builder.free()
		return false

	GameManager.configure_chapter(definition)
	GameManager.reset_run()
	add_child(builder)
	builder.call("build", definition)

	current_definition = definition
	current_builder = builder
	chapter_loaded.emit(current_definition, current_builder)
	return true

func unload_current_chapter() -> void:
	var unloaded_chapter_id := current_definition.chapter_id if is_instance_valid(current_definition) else ""
	if is_instance_valid(current_builder):
		current_builder.queue_free()
		await get_tree().process_frame
	current_builder = null
	current_definition = null
	if not unloaded_chapter_id.is_empty():
		chapter_unloaded.emit(unloaded_chapter_id)

func _on_run_state_changed(state: String) -> void:
	if state != GameManager.STATE_COMPLETED or transition_in_progress:
		return
	if not is_instance_valid(current_definition) or current_definition.next_chapter_id.is_empty():
		return
	_transition_to_next_chapter.call_deferred(current_definition.chapter_id, current_definition.next_chapter_id)

func _transition_to_next_chapter(from_chapter_id: String, target_chapter_id: String) -> void:
	if transition_in_progress:
		return
	transition_in_progress = true
	transition_started.emit(from_chapter_id, target_chapter_id)
	await get_tree().create_timer(transition_delay).timeout

	if not is_inside_tree():
		return
	if GameManager.state != GameManager.STATE_COMPLETED:
		transition_in_progress = false
		return
	if not is_instance_valid(current_definition) or current_definition.chapter_id != from_chapter_id:
		transition_in_progress = false
		return

	get_tree().paused = false
	await unload_current_chapter()
	if not load_chapter(target_chapter_id):
		transition_in_progress = false
		return
	transition_in_progress = false
	transition_finished.emit(target_chapter_id)
