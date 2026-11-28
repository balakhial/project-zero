extends Node

signal run_state_changed(state: String)
signal noise_emitted(position: Vector2, loudness: float)
signal checkpoint_changed(position: Vector2)

const STATE_PLAYING := "playing"
const STATE_CAUGHT := "caught"
const STATE_COMPLETED := "completed"

var state := STATE_PLAYING
var checkpoint_position := Vector2(120, 620)

func reset_run() -> void:
	state = STATE_PLAYING
	run_state_changed.emit(state)

func set_checkpoint(world_position: Vector2) -> void:
	if checkpoint_position.distance_to(world_position) < 1.0:
		return
	checkpoint_position = world_position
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

func _restart_after_delay() -> void:
	await get_tree().create_timer(1.4).timeout
	if state == STATE_CAUGHT:
		get_tree().reload_current_scene()
