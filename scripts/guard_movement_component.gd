extends Node
class_name GuardMovementComponent

## Owns horizontal guard locomotion and vertical gravity integration.
## The CharacterBody2D remains responsible for calling move_and_slide().

var actor: CharacterBody2D
var patrol_left := 0.0
var patrol_right := 0.0
var facing := -1.0

func configure(
	controlled_actor: CharacterBody2D,
	left_bound: float,
	right_bound: float,
	initial_facing: float = -1.0
) -> void:
	actor = controlled_actor
	patrol_left = minf(left_bound, right_bound)
	patrol_right = maxf(left_bound, right_bound)
	facing = -1.0 if initial_facing < 0.0 else 1.0

func patrol(speed: float) -> void:
	if not _has_actor():
		return
	actor.velocity.x = facing * speed
	if actor.global_position.x <= patrol_left:
		facing = 1.0
	elif actor.global_position.x >= patrol_right:
		facing = -1.0

func move_toward_x(target_x: float, speed: float, stop_distance: float = 18.0) -> bool:
	if not _has_actor():
		return true
	var dx := target_x - actor.global_position.x
	if absf(dx) <= stop_distance:
		return true
	facing = signf(dx)
	actor.velocity.x = facing * speed
	return false

func chase_target(target: Node2D, speed: float, deadzone: float = 5.0) -> bool:
	if not _has_actor() or not is_instance_valid(target):
		return false
	var dx := target.global_position.x - actor.global_position.x
	if absf(dx) > deadzone:
		facing = signf(dx)
	actor.velocity.x = facing * speed
	return true

func apply_gravity(delta: float, gravity: float) -> void:
	if not _has_actor():
		return
	if not actor.is_on_floor():
		actor.velocity.y += gravity * delta
	elif actor.velocity.y > 0.0:
		actor.velocity.y = 0.0

func stop_horizontal() -> void:
	if _has_actor():
		actor.velocity.x = 0.0

func _has_actor() -> bool:
	return is_instance_valid(actor)
