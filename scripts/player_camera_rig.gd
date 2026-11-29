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
const SHAKE_DECAY := 2.8
const SHAKE_AMPLITUDE := 8.0

var target_actor: CharacterBody2D
var _desired_offset := Vector2.ZERO
var _framing_offset := Vector2.ZERO
var _trauma := 0.0
var _shake_clock := 0.0

func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 5.0
	make_current()

func configure(actor: CharacterBody2D, bounds: Rect2) -> void:
	target_actor = actor
	position = BASE_FRAMING
	limit_left = int(bounds.position.x)
	limit_top = int(bounds.position.y)
	limit_right = int(bounds.end.x)
	limit_bottom = int(bounds.end.y)
	_desired_offset = Vector2.ZERO
	offset = Vector2.ZERO
	make_current()

func _process(delta: float) -> void:
	if not is_instance_valid(target_actor) or delta <= 0.0:
		return
	var horizontal_lead := clampf(target_actor.velocity.x * HORIZONTAL_LOOKAHEAD, -MAX_HORIZONTAL_LOOKAHEAD, MAX_HORIZONTAL_LOOKAHEAD)
	var vertical_lead := clampf(target_actor.velocity.y * VERTICAL_LOOKAHEAD, -MAX_VERTICAL_LOOKAHEAD, MAX_VERTICAL_LOOKAHEAD)
	var crouch_offset := CROUCH_FRAMING_OFFSET if target_actor.get("is_crouching") else 0.0
	_desired_offset = Vector2(horizontal_lead, vertical_lead + crouch_offset)
	var blend := 1.0 - exp(-OFFSET_RESPONSE * delta)
	_framing_offset = _framing_offset.lerp(_desired_offset, blend)
	_trauma = move_toward(_trauma, 0.0, SHAKE_DECAY * delta)
	_shake_clock += delta * 31.0
	var shake_strength := _trauma * _trauma * SHAKE_AMPLITUDE
	var shake_offset := Vector2(sin(_shake_clock * 1.71), cos(_shake_clock * 2.13)) * shake_strength
	offset = _framing_offset + shake_offset

func add_trauma(amount: float) -> void:
	if is_nan(amount) or is_inf(amount):
		return
	_trauma = clampf(_trauma + maxf(amount, 0.0), 0.0, 1.0)

func snap_to_target() -> void:
	if not is_instance_valid(target_actor):
		return
	position = BASE_FRAMING
	_framing_offset = _desired_offset
	offset = _framing_offset
