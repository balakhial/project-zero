extends Node

signal run_state_changed(state: String)
signal noise_emitted(position: Vector2, loudness: float)
signal checkpoint_changed(position: Vector2)

const STATE_PLAYING := "playing"
const STATE_CAUGHT := "caught"
const STATE_COMPLETED := "completed"
const SAVE_PATH := "user://project_zero_save.cfg"
const SAVE_VERSION := 1
const WORLD_LIMITS := Rect2(0.0, 0.0, 2600.0, 720.0)

var state := STATE_PLAYING
var checkpoint_position := Vector2(120, 620)

func _ready() -> void:
	_load_progress()

func reset_run() -> void:
	state = STATE_PLAYING
	run_state_changed.emit(state)

func set_checkpoint(world_position: Vector2) -> void:
	if checkpoint_position.distance_to(world_position) < 1.0:
		return
	checkpoint_position = world_position
	_save_progress()
	checkpoint_changed.emit(checkpoint_position)

func report_noise(world_position: Vector2, loudness: float) -> void:
	noise_emitted.emit(world_position, loudness)

func is_run_active() -> bool:
	return state == STATE_PLAYING

func mark_player_caught() -> void:
	if not is_run_active():
		return
	state = STATE_CAUGHT
	run_state_changed.emit(state)
	_restart_after_delay()

func complete_chapter() -> void:
	if not is_run_active():
		return
	state = STATE_COMPLETED
	run_state_changed.emit(state)

func _load_progress() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		return

	var version := int(config.get_value("meta", "version", 0))
	if version != SAVE_VERSION:
		push_warning("PROJECT ZERO save data has an unsupported version; using the default start position.")
		return

	var saved_position: Variant = config.get_value("progress", "checkpoint_position", checkpoint_position)
	if not saved_position is Vector2:
		push_warning("PROJECT ZERO save data contains an invalid checkpoint; using the default start position.")
		return

	var position_value: Vector2 = saved_position
	if not WORLD_LIMITS.has_point(position_value):
		push_warning("PROJECT ZERO save checkpoint is outside the current chapter; using the default start position.")
		return

	checkpoint_position = position_value

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("progress", "checkpoint_position", checkpoint_position)

	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save PROJECT ZERO progress. Error code: %s" % error)

func _restart_after_delay() -> void:
	await get_tree().create_timer(1.4).timeout
	if state == STATE_CAUGHT:
		get_tree().reload_current_scene()
