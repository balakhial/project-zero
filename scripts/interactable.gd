extends Node2D
class_name Interactable

## Shared contract for every player-usable world object.
## Derived interactables override these methods while keeping a consistent API.

func _enter_tree() -> void:
	if not is_in_group("interactable"):
		add_to_group("interactable")

func can_interact(_actor: Node2D) -> bool:
	return false

func get_interaction_prompt(_actor: Node2D) -> String:
	return ""

func interact(_actor: Node2D) -> void:
	pass
