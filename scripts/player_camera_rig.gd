extends Camera2D
class_name PlayerCameraRig

## Cinematic camera follow layer. CharacterBody2D remains the source of truth for motion.

const BASE_FRAMING := Vector2(0.0, -105.0)
const HORIZONTAL_LOOKAHEAD := 0.18
const MAX_HORIZONTAL_LOOKAHEAD := 54.0
const VERTICAL_LOOKAHEAD := 0.105
const MAX_VERTICAL_LOOKAHEAD := 38.0
const CROUCH_FRAMING_OFFSET := 12.0
const OFFSET_RESPONSE := 4.5

var target_actor: CharacterBody2D
var _desired_offset := Vector2.ZERO

func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 5.0
	_make_current()

func configure(actor: CharacterBody2D, bounds: Rect2) -> void:
	target_actor = actor
	position = BASE_FRAMING
	limit_left = int(bounds.position.x)
	limit_top = int(bounds.position.y)
	limit_right = int(bounds.end.x)
	limit_bottom = int(bounds.end.y)
	_desired_offset = Vector2.ZERO
	offset = Vector2.ZERO
	_make_current()

func _process(delta: float) -> void:
	if not is_instance_valid(target_actor) or delta <= 0.0:
		return
	var horizontal_lead := clampf(target_actor.velocity.x * HORIZONTAL_LOOKAHEAD, -MAX_HORIZONTAL_LOOKAHEAD, MAX_HORIZONTAL_LOOKAHEAD)
	var vertical_lead := clampf(target_actor.velocity.y * VERTICAL_LOOKAHEAD, -MAX_VERTICAL_LOOKAHEAD, MAX_VERTICAL_LOOKAHEAD)
	var crouch_offset := CROUCH_FRAMING_OFFSET if target_actor.get("is_crouching") else 0.0
	_desired_offset = Vector2(horizontal_lead, vertical_lead + crouch_offset)
	var blend := 1.0 - exp(-OFFSET_RESPONSE * delta)
	offset = offset.lerp(_desired_offset, blend)

func snap_to_target() -> void:
	if not is_instance_valid(target_actor):
		return
	global_position = target_actor.global_position + BASE_FRAMING
	offset = _desired_offset
