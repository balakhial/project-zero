extends Area2D

var target_gate: Node2D

func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(116, 22)
	collision.shape = shape
	add_child(collision)

	var plate_visual := ColorRect.new()
	plate_visual.position = Vector2(-58, -7)
	plate_visual.size = Vector2(116, 14)
	plate_visual.color = Color(0.28, 0.22, 0.15)
	add_child(plate_visual)

	var indicator := ColorRect.new()
	indicator.name = "Indicator"
	indicator.position = Vector2(-48, -5)
	indicator.size = Vector2(96, 3)
	indicator.color = Color(0.48, 0.25, 0.12)
	add_child(indicator)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func configure(gate: Node2D) -> void:
	target_gate = gate

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("pushable") and is_instance_valid(target_gate):
		target_gate.call("set_open", true, &"pressure_plate")
		var indicator := get_node_or_null("Indicator") as ColorRect
		if indicator:
			indicator.color = Color(0.35, 0.72, 0.48)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("pushable") and is_instance_valid(target_gate):
		target_gate.call("set_open", false, &"pressure_plate")
		var indicator := get_node_or_null("Indicator") as ColorRect
		if indicator:
			indicator.color = Color(0.48, 0.25, 0.12)
