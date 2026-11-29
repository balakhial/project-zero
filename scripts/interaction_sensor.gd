extends Node
class_name InteractionSensor

## Caches the closest usable world interaction and refreshes it at a bounded rate.
## The actor owns input; this component owns candidate discovery and range checks.

@export_range(8.0, 256.0, 1.0) var interaction_radius := 88.0
@export_range(0.02, 0.5, 0.01) var refresh_interval := 0.08

var actor: Node2D
var _nearest: Interactable
var _refresh_elapsed := 0.0

func configure(owner_actor: Node2D, radius: float = 88.0) -> void:
	actor = owner_actor
	interaction_radius = maxf(radius, 8.0)
	_refresh_elapsed = refresh_interval
	_refresh_candidates()

func _process(delta: float) -> void:
	if not is_instance_valid(actor):
		_nearest = null
		return
	_refresh_elapsed += delta
	if _refresh_elapsed >= refresh_interval:
		_refresh_candidates()

func get_nearest_interactable(force_refresh: bool = false) -> Interactable:
	if force_refresh or not is_instance_valid(_nearest):
		_refresh_candidates()
	return _nearest

func get_interaction_prompt() -> String:
	var target := get_nearest_interactable()
	if not is_instance_valid(target) or not target.can_interact(actor):
		return ""
	return target.get_interaction_prompt(actor)

func interact_with_nearest() -> bool:
	var target := get_nearest_interactable(true)
	if not is_instance_valid(target) or not target.can_interact(actor):
		return false
	target.interact(actor)
	_refresh_candidates()
	return true

func invalidate() -> void:
	_nearest = null
	_refresh_elapsed = refresh_interval

func _refresh_candidates() -> void:
	_refresh_elapsed = 0.0
	_nearest = null
	if not is_instance_valid(actor) or not actor.is_inside_tree():
		return

	var nearest_distance_squared := interaction_radius * interaction_radius
	for candidate in actor.get_tree().get_nodes_in_group("interactable"):
		if not is_instance_valid(candidate) or not candidate is Interactable:
			continue
		var interactable := candidate as Interactable
		if not interactable.can_interact(actor):
			continue
		var distance_squared := actor.global_position.distance_squared_to(interactable.global_position)
		if distance_squared > nearest_distance_squared:
			continue
		nearest_distance_squared = distance_squared
		_nearest = interactable
