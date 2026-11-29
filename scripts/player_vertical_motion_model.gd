extends RefCounted
class_name PlayerVerticalMotionModel

## Shapes jump arcs through variable jump height and stronger falling gravity.
## The CharacterBody2D still owns floor detection and collision response.

const JUMP_RELEASE_GRAVITY_MULTIPLIER := 2.15
const FALL_GRAVITY_MULTIPLIER := 1.25
const MAX_FALL_SPEED := 900.0

func resolve_vertical_velocity(
	current_velocity: float,
	gravity: float,
	delta: float,
	jump_held: bool
) -> float:
	if delta <= 0.0 or gravity <= 0.0:
		return current_velocity

	var gravity_multiplier := 1.0
	if current_velocity < 0.0 and not jump_held:
		gravity_multiplier = JUMP_RELEASE_GRAVITY_MULTIPLIER
	elif current_velocity > 0.0:
		gravity_multiplier = FALL_GRAVITY_MULTIPLIER

	return minf(current_velocity + gravity * gravity_multiplier * delta, MAX_FALL_SPEED)
