extends Area2D

var cinematic_director: Node
var focus_position := Vector2.ZERO
var message := "SOMETHING MOVED IN THE DARK"
var camera_zoom := Vector2(1.12, 1.12)
var pan_duration := 0.8
var hold_duration := 1.2
var trigger_radius := 76.0
var reveal_noise_loudness := 520.0
var one_shot := true
var one_shot_flag_id := ""
var _triggered := false

func configure(
	director: Node,
	focus: Vector2,
	caption: String = "SOMETHING MOVED IN THE DARK",
	zoom: Vector2 = Vector2(1.12, 1.12),
	pan_time: float = 0.8,
	hold_time: float = 1.2,
	radius: float = 76.0,
	persistence_flag: String = "",
	noise_loudness: float = 520.0
) -> void:
	cinematic_director = director
	focus_position = focus
	message = caption
	camera_zoom = zoom
	pan_duration = maxf(pan_time, 0.1)
	hold_duration = maxf(hold_time, 0.0)
	trigger_radius = maxf(radius, 8.0)
	one_shot_flag_id = persistence_flag
	reveal_noise_loudness = maxf(noise_loudness, 0.0)
	_triggered = one_shot and not one_shot_flag_id.is_empty() and GameManager.get_puzzle_flag(one_shot_flag_id, false)

	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if is_instance_valid(shape_node) and shape_node.shape is CircleShape2D:
		(shape_node.shape as CircleShape2D).radius = trigger_radius
	if _triggered:
		set_deferred("monitoring", false)

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	var shape_node := CollisionShape2D.new()
	shape_node.name = "CollisionShape2D"
	var shape := CircleShape2D.new()
	shape.radius = trigger_radius
	shape_node.shape = shape
	add_child(shape_node)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	if not GameManager.is_run_active():
		return
	if not is_instance_valid(cinematic_director) or not cinematic_director.has_method("play_environment_beat"):
		return

	if one_shot:
		_triggered = true
		if not one_shot_flag_id.is_empty():
			GameManager.set_puzzle_flag(one_shot_flag_id, true)
		set_deferred("monitoring", false)

	await cinematic_director.call(
		"play_environment_beat",
		body,
		focus_position,
		message,
		camera_zoom,
		pan_duration,
		hold_duration
	)
	if reveal_noise_loudness > 0.0 and GameManager.is_run_active():
		GameManager.report_noise(focus_position, reveal_noise_loudness)
