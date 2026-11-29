extends Node
class_name GuardStateMachine

## Owns the guard's high-level state and validates legal transitions.

signal state_changed(previous_state: String, next_state: String)

const PATROL := "patrol"
const INVESTIGATE := "investigate"
const CHASE := "chase"

const ALLOWED_TRANSITIONS := {
	PATROL: [INVESTIGATE, CHASE],
	INVESTIGATE: [PATROL, CHASE],
	CHASE: [PATROL]
}

var current_state := PATROL

func can_transition_to(next_state: String) -> bool:
	if next_state == current_state:
		return true
	var allowed_states: Array = ALLOWED_TRANSITIONS.get(current_state, [])
	return allowed_states.has(next_state)

func transition_to(next_state: String) -> bool:
	if not can_transition_to(next_state):
		push_warning("GuardStateMachine rejected transition: %s -> %s" % [current_state, next_state])
		return false
	if next_state == current_state:
		return true
	var previous_state := current_state
	current_state = next_state
	state_changed.emit(previous_state, current_state)
	return true
