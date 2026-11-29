extends Interactable

func can_interact(_actor: Node2D) -> bool:
	return true

func get_interaction_prompt(_actor: Node2D) -> String:
	return "TEST INTERACT"

func interact(_actor: Node2D) -> void:
	pass
