extends Node
class_name PerceptionComponent

## Reusable actor sensing: line-of-sight vision and distance-based hearing.
## This component owns sensing queries, not the AI decisions made from them.

func can_see_target(
	observer: CharacterBody2D,
	target: CharacterBody2D,
	facing: float,
	detection_range: float,
	crouch_detection_range: float = -1.0,
	vertical_range: float = 125.0,
	observer_eye_offset: Vector2 = Vector2(0.0, -37.0),
	target_standing_offset: Vector2 = Vector2(0.0, -27.0),
	target_crouching_offset: Vector2 = Vector2(0.0, -18.0),
	collision_mask: int = 1
) -> bool:
	if not is_instance_valid(observer) or not is_instance_valid(target):
		return false
	if bool(target.get("is_hidden")):
		return false

	var to_target := target.global_position - observer.global_position
	var crouching := bool(target.get("is_crouching"))
	var effective_range := crouch_detection_range if crouching and crouch_detection_range >= 0.0 else detection_range
	if absf(to_target.x) > effective_range or absf(to_target.y) > vertical_range:
		return false
	if to_target.x * facing < 0.0:
		return false

	var target_offset := target_crouching_offset if crouching else target_standing_offset
	var ray_origin := observer.global_position + observer_eye_offset
	var ray_target := target.global_position + target_offset
	var query := PhysicsRayQueryParameters2D.create(ray_origin, ray_target)
	query.collision_mask = collision_mask
	query.exclude = [observer.get_rid()]
	var hit := observer.get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.get("collider") == target

func can_hear_position(
	observer: Node2D,
	world_position: Vector2,
	loudness: float
) -> bool:
	if not is_instance_valid(observer) or loudness <= 0.0:
		return false
	return observer.global_position.distance_to(world_position) <= loudness
