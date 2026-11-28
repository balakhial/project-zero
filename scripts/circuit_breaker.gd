extends Node2D

signal circuit_changed(is_active: bool)

const INTERACTION_RANGE := 105.0
const PUZZLE_FLAG := "station_auxiliary_circuit_enabled"

var enabled := false
var supply_available := false
var indicator: ColorRect
var status_label: Label
var handle: ColorRect

func _ready() -> void:
	add_to_group("interactable")
	enabled = GameManager.get_puzzle_flag(PUZZLE_FLAG, false)
	_build_visuals()

func configure(generator: Node) -> void:
	if is_instance_valid(generator) and generator.has_signal("power_changed"):
		generator.connect("power_changed", Callable(self, "set_supply_available"))
		if generator.has_method("is_power_available"):
			set_supply_available(bool(generator.call("is_power_available")))
		elif generator.get("is_powered") != null:
			set_supply_available(bool(generator.get("is_powered")))
	_update_visuals()
	circuit_changed.emit(enabled and supply_available)

func set_supply_available(value: bool) -> void:
	if supply_available == value:
		return
	supply_available = value
	_update_visuals()
	circuit_changed.emit(enabled and supply_available)

func is_circuit_active() -> bool:
	return enabled and supply_available

func can_interact(actor: Node2D) -> bool:
	return is_instance_valid(actor) and actor.global_position.distance_to(global_position) <= INTERACTION_RANGE

func get_interaction_prompt(_actor: Node2D) -> String:
	if not supply_available:
		return "AUXILIARY CIRCUIT  /  NO MAIN POWER"
	return "E  /  %s AUXILIARY CIRCUIT" % ("DISABLE" if enabled else "ENABLE")

func interact(_actor: Node2D) -> void:
	if not supply_available:
		return
	enabled = not enabled
	GameManager.set_puzzle_flag(PUZZLE_FLAG, enabled)
	_update_visuals()
	circuit_changed.emit(enabled and supply_available)

func _build_visuals() -> void:
	var cabinet := ColorRect.new()
	cabinet.position = Vector2(-27, -49)
	cabinet.size = Vector2(54, 49)
	cabinet.color = Color(0.075, 0.095, 0.10)
	add_child(cabinet)

	var face := ColorRect.new()
	face.position = Vector2(-21, -43)
	face.size = Vector2(42, 36)
	face.color = Color(0.13, 0.16, 0.16)
	add_child(face)

	indicator = ColorRect.new()
	indicator.position = Vector2(-15, -37)
	indicator.size = Vector2(30, 5)
	add_child(indicator)

	handle = ColorRect.new()
	handle.position = Vector2(-3, -24)
	handle.size = Vector2(6, 13)
	handle.color = Color(0.52, 0.56, 0.51)
	add_child(handle)

	status_label = Label.new()
	status_label.position = Vector2(-52, -66)
	status_label.add_theme_font_size_override("font_size", 9)
	status_label.add_theme_color_override("font_color", Color(0.62, 0.69, 0.64))
	add_child(status_label)
	_update_visuals()

func _update_visuals() -> void:
	if not is_instance_valid(indicator):
		return
	if not supply_available:
		indicator.color = Color(0.32, 0.19, 0.15)
		status_label.text = "NO MAIN POWER"
	elif enabled:
		indicator.color = Color(0.30, 0.78, 0.48)
		status_label.text = "AUX CIRCUIT ON"
	else:
		indicator.color = Color(0.68, 0.34, 0.16)
		status_label.text = "AUX CIRCUIT OFF"
	handle.position.y = -27.0 if enabled else -18.0
