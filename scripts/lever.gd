extends Node2D

signal state_changed(is_active: bool)

const INTERACTION_RANGE := 105.0

@export var persistence_id := "station_gate_aux_lever"

var target_gate: Node2D
var source_key: StringName = &"manual_lever"
var is_active := false
var handle: Polygon2D
var indicator: ColorRect
var status_label: Label

func _ready() -> void:
	add_to_group("interactable")
	is_active = GameManager.get_puzzle_flag(persistence_id, false)
	_build_visuals()

func configure(gate: Node2D, request_key: StringName = &"manual_lever") -> void:
	target_gate = gate
	source_key = request_key
	if is_active and is_instance_valid(target_gate) and target_gate.has_method("set_open"):
		target_gate.call("set_open", true, source_key)
	_update_visuals()

func can_interact(actor: Node2D) -> bool:
	return is_instance_valid(actor) and actor.global_position.distance_to(global_position) <= INTERACTION_RANGE

func get_interaction_prompt(_actor: Node2D) -> String:
	return "E  /  %s LEVER" % ("RESET" if is_active else "PULL")

func interact(_actor: Node2D) -> void:
	is_active = not is_active
	GameManager.set_puzzle_flag(persistence_id, is_active)
	if is_instance_valid(target_gate) and target_gate.has_method("set_open"):
		target_gate.call("set_open", is_active, source_key)
	_update_visuals()
	state_changed.emit(is_active)

func _build_visuals() -> void:
	var base := ColorRect.new()
	base.position = Vector2(-19, -9)
	base.size = Vector2(38, 18)
	base.color = Color(0.10, 0.14, 0.15)
	add_child(base)

	var socket := ColorRect.new()
	socket.position = Vector2(-4, -22)
	socket.size = Vector2(8, 17)
	socket.color = Color(0.24, 0.29, 0.28)
	add_child(socket)

	handle = Polygon2D.new()
	handle.polygon = PackedVector2Array([
		Vector2(-3, 0), Vector2(3, 0), Vector2(3, -29),
		Vector2(-3, -29)
	])
	handle.color = Color(0.62, 0.65, 0.59)
	handle.position = Vector2(0, -20)
	add_child(handle)

	indicator = ColorRect.new()
	indicator.position = Vector2(-5, -5)
	indicator.size = Vector2(10, 4)
	add_child(indicator)

	status_label = Label.new()
	status_label.text = "AUX CONTROL"
	status_label.position = Vector2(-42, -54)
	status_label.add_theme_font_size_override("font_size", 9)
	status_label.add_theme_color_override("font_color", Color(0.52, 0.62, 0.58))
	add_child(status_label)
	_update_visuals()

func _update_visuals() -> void:
	if not is_instance_valid(handle):
		return
	handle.rotation = -0.65 if is_active else 0.65
	indicator.color = Color(0.32, 0.78, 0.48) if is_active else Color(0.62, 0.25, 0.16)
	status_label.text = "GATE OPEN" if is_active else "GATE CLOSED"
