extends Area2D

var cinematic_director: Node
var focus_position := Vector2.ZERO
var message := "SOMETHING MOVED IN THE DARK"
var camera_zoom := Vector2(1.12, 1.12)
var pan_duration := 0.8
var hold_duration := 1.2
var one_shot := true
var _triggered := false

func configure(director: Node, focus: Vector2, caption: String = "SOMETHING MOVED IN THE DARK") -> void:
	cinematic_director = director
	focus_position = focus
	message = caption

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 76.0
	shape_node.shape = shape
	add_child(shape_node)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	if not is_instance_valid(cinematic_director) or not cinematic_director.has_method("play_environment_beat"):
		return
	if one_shot:
		_triggered = true
		set_deferred("monitoring", false)
	cinematic_director.call("play_environment_beat", body, focus_position, message, camera_zoom, pan_duration, hold_duration)
