extends Area2D

func _ready() -> void:
	name = "ChapterExit"
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(110, 160)
	collision.shape = shape
	collision.position = Vector2(0, -80)
	add_child(collision)

	var frame := ColorRect.new()
	frame.position = Vector2(-7, -145)
	frame.size = Vector2(14, 145)
	frame.color = Color(0.20, 0.34, 0.32, 0.75)
	add_child(frame)

	var core := ColorRect.new()
	core.position = Vector2(-2, -138)
	core.size = Vector2(4, 130)
	core.color = Color(0.48, 0.72, 0.62, 0.8)
	add_child(core)

	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_chapter()
