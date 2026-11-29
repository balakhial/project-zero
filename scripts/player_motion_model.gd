extends RefCounted
class_name PlayerMotionModel

## Deterministic horizontal locomotion model for grounded and airborne movement.
## Collision response remains owned by the player's CharacterBody2D.

const GROUND_ACCELERATION := 1180.0
const GROUND_BRAKING := 1760.0
const GROUND_FRICTION := 1420.0
const AIR_ACCELERATION := 520.0
const AIR_DRAG := 185.0

func resolve_horizontal_velocity(
	current_velocity: float,
	direction: float,
	max_speed: float,
	delta: float,
	grounded: bool
) -> float:
	if delta <= 0.0 or max_speed <= 0.0:
		return current_velocity

	var normalized_direction := clampf(direction, -1.0, 1.0)
	if not is_zero_approx(normalized_direction):
		var target_velocity := normalized_direction * max_speed
		var reversing := not is_zero_approx(current_velocity) and signf(current_velocity) != signf(target_velocity)
		var acceleration := GROUND_BRAKING if grounded and reversing else GROUND_ACCELERATION if grounded else AIR_ACCELERATION
		return move_toward(current_velocity, target_velocity, acceleration * delta)

	var deceleration := GROUND_FRICTION if grounded else AIR_DRAG
	return move_toward(current_velocity, 0.0, deceleration * delta)
