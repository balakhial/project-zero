extends Node2D

signal power_changed(is_powered: bool)

const INTERACTION_RANGE := 110.0
const PUZZLE_FLAG := "station_generator_powered"

var target_gate: Node2D
var is_powered := false
var indicator: ColorRect
var status_label: Label
var switch_handle: ColorRect

func _ready() -> void:
	add_to_group("interactable")
	is_powered = GameManager.get_puzzle_flag(PUZZLE_FLAG, false)
	_build_visuals()

func configure(gate: Node2D) -> void:
	target_gate = gate
	if is_powered and is_instance_valid(target_gate):
		target_gate.call("set_open", true, &"generator_power")
	_update_visuals()

func is_power_available() -> bool:
	return is_powered

func can_interact(actor: Node2D) -> bool:
	return is_instance_valid(actor) and actor.global_position.distance_to(global_position) <= INTERACTION_RANGE

func get_interaction_prompt(_actor: Node2D) -> String:
	return "E  /  %s GENERATOR" % ("SHUT DOWN" if is_powered else "RESTORE POWER")

func interact(_actor: Node2D) -> void:
	is_powered = not is_powered
	GameManager.set_puzzle_flag(PUZZLE_FLAG, is_powered)
	if is_instance_valid(target_gate):
		target_gate.call("set_open", is_powered, &"generator_power")
	_update_visuals()
	power_changed.emit(is_powered)

func _build_visuals() -> void:
	var cabinet := ColorRect.new()
	cabinet.position = Vector2(-24, -48)
	cabinet.size = Vector2(48, 48)
	cabinet.color = Color(0.075, 0.105, 0.11)
	add_child(cabinet)

	var screen := ColorRect.new()
	screen.position = Vector2(-17, -41)
	screen.size = Vector2(34, 17)
	screen.color = Color(0.10, 0.17, 0.17)
	add_child(screen)

	indicator = ColorRect.new()
	indicator.position = Vector2(-12, -37)
	indicator.size = Vector2(24, 5)
	add_child(indicator)

	switch_handle = ColorRect.new()
	switch_handle.position = Vector2(-3, -17)
	switch_handle.size = Vector2(6, 13)
	switch_handle.color = Color(0.52, 0.57, 0.53)
	add_child(switch_handle)

	status_label = Label.new()
	status_label.position = Vector2(-44, -64)
	status_label.add_theme_font_size_override("font_size", 9)
	status_label.add_theme_color_override("font_color", Color(0.58, 0.66, 0.62))
	add_child(status_label)
	_update_visuals()

func _update_visuals() -> void:
	if not is_instance_valid(indicator):
		return
	indicator.color = Color(0.28, 0.78, 0.48) if is_powered else Color(0.62, 0.23, 0.15)
	switch_handle.position.y = -20.0 if is_powered else -14.0
	status_label.text = "POWER ONLINE" if is_powered else "POWER OFFLINE"
