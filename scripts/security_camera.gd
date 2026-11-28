extends Node2D

@export var detection_range := 620.0
@export var sweep_angle := 0.62
@export var sweep_speed := 0.72

var powered := false
var guard: Node
var player: CharacterBody2D
var _clock := 0.0
var _alert_cooldown := 0.0
var _base_angle := PI * 0.5

func _ready() -> void:
	guard = get_tree().get_first_node_in_group("security_guard")
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	queue_redraw()

func configure(target_guard: Node, initial_power: bool) -> void:
	guard = target_guard
	set_powered(initial_power)

func set_powered(value: bool) -> void:
	powered = value
	queue_redraw()

func _process(delta: float) -> void:
	_clock += delta
	_alert_cooldown = maxf(_alert_cooldown - delta, 0.0)
	rotation = _base_angle + sin(_clock * sweep_speed) * sweep_angle
	if not is_instance_valid(guard):
		guard = get_tree().get_first_node_in_group("security_guard")
	if powered and _alert_cooldown <= 0.0:
		_scan_for_player()
	queue_redraw()

func _scan_for_player() -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if not is_instance_valid(player) or bool(player.get("is_hidden")):
		return

	var origin := global_position + Vector2(0, 10)
	var target := player.global_position + Vector2(0, -24)
	var offset := target - origin
	var distance := offset.length()
	var effective_range := detection_range * (0.48 if bool(player.get("is_crouching")) else 1.0)
	if distance > effective_range or distance < 1.0:
		return

	var facing := Vector2.RIGHT.rotated(global_rotation)
	if facing.dot(offset.normalized()) < cos(0.48):
		return

	var query := PhysicsRayQueryParameters2D.create(origin, target)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.get("collider") != player:
		return

	_alert_cooldown = 2.2
	if is_instance_valid(guard) and guard.has_method("on_security_alert"):
		guard.call("on_security_alert", player.global_position)

func _draw() -> void:
	var housing := Color(0.055, 0.075, 0.08)
	draw_rect(Rect2(-18, -12, 36, 24), housing)
	draw_rect(Rect2(-12, -7, 24, 14), Color(0.16, 0.20, 0.20))
	draw_circle(Vector2(0, 0), 5.5, Color(0.72, 0.22, 0.14) if powered else Color(0.18, 0.20, 0.19))
	if not powered:
		return

	var direction := Vector2.RIGHT
	var side := Vector2.UP
	var beam := PackedVector2Array([
		Vector2.ZERO,
		direction * detection_range + side * 115.0,
		direction * detection_range - side * 115.0
	])
	draw_colored_polygon(beam, Color(0.85, 0.24, 0.12, 0.075))
	draw_line(Vector2.ZERO, direction * detection_range, Color(0.95, 0.30, 0.18, 0.22), 2.0)
