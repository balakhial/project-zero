extends Node

## Central event contract for cross-system gameplay communication.
## Publishers should call the methods below; consumers should subscribe to signals.

signal run_state_changed(state: String)
signal noise_emitted(world_position: Vector2, loudness: float)
signal checkpoint_changed(world_position: Vector2)
signal puzzle_flag_changed(flag_id: String, value: bool)
signal player_caught(chapter_id: String)
signal chapter_completed(chapter_id: String)
signal gate_state_changed(gate_id: StringName, is_open: bool)
signal security_alert(position: Vector2)

func publish_run_state(state: String) -> void:
	run_state_changed.emit(state)
	if state == "caught":
		player_caught.emit(_active_chapter_id())
	elif state == "completed":
		chapter_completed.emit(_active_chapter_id())

func publish_noise(world_position: Vector2, loudness: float) -> void:
	if loudness <= 0.0:
		return
	noise_emitted.emit(world_position, loudness)

func publish_checkpoint(world_position: Vector2) -> void:
	checkpoint_changed.emit(world_position)

func publish_puzzle_flag(flag_id: String, value: bool) -> void:
	if flag_id.is_empty():
		return
	puzzle_flag_changed.emit(flag_id, value)

func publish_gate_state(gate_id: StringName, is_open: bool) -> void:
	gate_state_changed.emit(gate_id, is_open)

func publish_security_alert(position: Vector2) -> void:
	security_alert.emit(position)

func _active_chapter_id() -> String:
	if is_instance_valid(GameManager):
		return str(GameManager.chapter_id)
	return ""
