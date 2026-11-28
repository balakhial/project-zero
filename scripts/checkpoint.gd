extends Area2D

var is_active := false
var beacon: Node2D
var status_label: Label

func _ready() -> void:
	name = "Checkpoint"
	add_to_group("checkpoint")
	collision_mask = 1

	var trigger := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(76, 116)
	trigger.shape = shape
	trigger.position = Vector2(0, -58)
	add_child(trigger)

	_build_visual()
	body_entered.connect(_on_body_entered)
	GameManager.checkpoint_changed.connect(_on_checkpoint_changed)
	_sync_active_state()

func _build_visual() -> void:
	beacon = Node2D.new()
	beacon.position = Vector2(0, -8)
	add_child(beacon)

	var base := ColorRect.new()
	base.position = Vector2(-18, -5)
	base.size = Vector2(36, 7)
	base.color = Color(0.12, 0.16, 0.16)
	beacon.add_child(base)

	var stem := ColorRect.new()
	stem.position = Vector2(-3, -62)
	stem.size = Vector2(6, 58)
	stem.color = Color(0.20, 0.27, 0.26)
	beacon.add_child(stem)

	var lamp := ColorRect.new()
	lamp.name = "Lamp"
	lamp.position = Vector2(-7, -70)
	lamp.size = Vector2(14, 12)
	lamp.color = Color(0.30, 0.40, 0.36)
	beacon.add_child(lamp)

	status_label = Label.new()
	status_label.position = Vector2(-38, -94)
	status_label.text = "CHECKPOINT"
	status_label.add_theme_font_size_override("font_size", 9)
	status_label.add_theme_color_override("font_color", Color(0.42, 0.52, 0.48))
	beacon.add_child(status_label)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or is_active:
		return
	GameManager.set_checkpoint(global_position + Vector2(-40, -40))
	_set_active(true)

func _on_checkpoint_changed(_position: Vector2) -> void:
	_sync_active_state()

func _sync_active_state() -> void:
	var expected_position := global_position + Vector2(-40, -40)
	_set_active(GameManager.checkpoint_position.distance_to(expected_position) < 1.0)

func _set_active(value: bool) -> void:
	is_active = value
	if not is_instance_valid(beacon):
		return
	var lamp := beacon.get_node_or_null("Lamp") as ColorRect
	if is_instance_valid(lamp):
		lamp.color = Color(0.45, 0.88, 0.62) if is_active else Color(0.30, 0.40, 0.36)
	if is_instance_valid(status_label):
		status_label.text = "SAVED" if is_active else "CHECKPOINT"
		status_label.add_theme_color_override("font_color", Color(0.48, 0.88, 0.64) if is_active else Color(0.42, 0.52, 0.48))
