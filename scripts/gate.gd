extends Node2D

signal open_state_changed(is_open: bool)

var gate_collision: CollisionShape2D
var gate_visual: ColorRect
var animation: Tween
var is_open := false
var open_requests: Dictionary = {}

func _ready() -> void:
	var solid := StaticBody2D.new()
	solid.name = "GateBody"
	add_child(solid)

	gate_collision = CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 220)
	gate_collision.shape = shape
	gate_collision.position = Vector2(0, -110)
	solid.add_child(gate_collision)

	gate_visual = ColorRect.new()
	gate_visual.position = Vector2(-15, -220)
	gate_visual.size = Vector2(30, 220)
	gate_visual.color = Color(0.20, 0.25, 0.25)
	add_child(gate_visual)

	for i in range(4):
		var bar := ColorRect.new()
		bar.position = Vector2(3, 10 + i * 55)
		bar.size = Vector2(24, 5)
		bar.color = Color(0.38, 0.43, 0.40)
		gate_visual.add_child(bar)

func set_open(value: bool, source: StringName = &"default") -> void:
	open_requests[source] = value
	var requested_open := false
	for request in open_requests.values():
		if bool(request):
			requested_open = true
			break

	if is_open == requested_open:
		return
	is_open = requested_open
	open_state_changed.emit(is_open)
	EventBus.publish_gate_state(StringName(name), is_open)
	if animation and animation.is_running():
		animation.kill()

	if is_open:
		gate_collision.set_deferred("disabled", true)
		animation = create_tween()
		animation.set_parallel(true)
		animation.tween_property(gate_visual, "position:y", -330.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		animation.tween_property(gate_visual, "modulate:a", 0.45, 0.65)
	else:
		gate_collision.set_deferred("disabled", false)
		gate_visual.modulate.a = 1.0
		animation = create_tween()
		animation.tween_property(gate_visual, "position:y", -220.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
