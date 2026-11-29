extends Node2D

# Procedural side-profile character artwork. The node origin is the character's feet.
const COAT := Color(0.27, 0.31, 0.27)
const COAT_LIGHT := Color(0.39, 0.42, 0.34)
const COAT_DARK := Color(0.17, 0.21, 0.19)
const TROUSERS := Color(0.105, 0.13, 0.135)
const BOOTS := Color(0.055, 0.071, 0.075)
const SKIN := Color(0.39, 0.35, 0.29)
const HAIR := Color(0.045, 0.055, 0.057)
const SEAM := Color(0.49, 0.43, 0.31)

var _walk_phase := 0.0
var _idle_phase := 0.0
var _move_blend := 0.0
var _crouch_blend := 0.0
var _air_blend := 0.0
var _air_rise_blend := 0.0
var _fall_blend := 0.0
var _climb_blend := 0.0
var _push_blend := 0.0
var _push_phase := 0.0
var _landing_timer := 0.0
var _landing_duration := 0.16
var _landing_compression := 1.0
var _dust_timer := 0.0
var _dust_side := 1.0
var _last_step_cycle := -1
var _previous_horizontal_speed := 0.0
var _motion_lean := 0.0

func update_pose(delta: float, horizontal_speed: float, vertical_speed: float, grounded: bool, crouched: bool, pushing: bool, landed: bool, climbing: bool = false, landing_duration: float = 0.16, landing_compression: float = 1.0) -> void:
	var moving := absf(horizontal_speed) > 8.0 and grounded and not pushing
	var facing := signf(horizontal_speed)
	if is_zero_approx(facing):
		facing = signf(_previous_horizontal_speed)
	if is_zero_approx(facing):
		facing = 1.0
	var acceleration_along_facing := 0.0
	if delta > 0.0001:
		acceleration_along_facing = (horizontal_speed - _previous_horizontal_speed) / delta * facing
	_previous_horizontal_speed = horizontal_speed
	var lean_target := clampf(acceleration_along_facing / 1800.0, -1.0, 1.0) * 2.8
	_motion_lean = lerpf(_motion_lean, lean_target, 1.0 - exp(-9.0 * maxf(delta, 0.0)))
	if moving:
		_walk_phase += delta * (7.2 if crouched else 10.2)
		var step_cycle := int(floor(_walk_phase / PI))
		if step_cycle != _last_step_cycle:
			if _last_step_cycle >= 0:
				_dust_timer = 0.16 if not crouched else 0.08
				_dust_side = -1.0 if step_cycle % 2 == 0 else 1.0
		_last_step_cycle = step_cycle
	if pushing:
		_push_phase += delta * 8.0
	_idle_phase += delta
	_dust_timer = maxf(_dust_timer - delta, 0.0)
	_move_blend = move_toward(_move_blend, 1.0 if moving else 0.0, delta * 7.0)
	_crouch_blend = move_toward(_crouch_blend, 1.0 if crouched else 0.0, delta * 9.0)
	_air_blend = move_toward(_air_blend, 0.0 if grounded else 1.0, delta * 8.0)
	_air_rise_blend = move_toward(_air_rise_blend, 1.0 if not grounded and vertical_speed < -35.0 else 0.0, delta * 9.0)
	_fall_blend = move_toward(_fall_blend, 1.0 if not grounded and vertical_speed > 45.0 else 0.0, delta * 5.0)
	_push_blend = move_toward(_push_blend, 1.0 if pushing else 0.0, delta * 8.0)
	_climb_blend = move_toward(_climb_blend, 1.0 if climbing else 0.0, delta * 10.0)
	if landed:
		_landing_duration = maxf(landing_duration, 0.01)
		_landing_compression = maxf(landing_compression, 0.0)
		_landing_timer = _landing_duration
	else:
		_landing_timer = maxf(_landing_timer - delta, 0.0)
	queue_redraw()

func _draw() -> void:
	var crouch := _crouch_blend
	var air := _air_blend
	var stride_length := lerpf(7.0, 3.8, crouch)
	var stride := sin(_walk_phase) * stride_length * _move_blend * (1.0 - _push_blend)
	var idle_bob := sin(_idle_phase * 2.0) * 0.45 * (1.0 - _move_blend) * (1.0 - crouch)
	var walk_bob := absf(sin(_walk_phase * 2.0)) * 1.1 * _move_blend * (1.0 - air)
	var landing_compression := sin((_landing_timer / _landing_duration) * PI) * _landing_compression
	var drop := crouch * 10.0 + landing_compression
	var push_lean := _push_blend * 5.0
	var brace := sin(_push_phase) * 0.7 * _push_blend
	var hip := Vector2(-1.0 - push_lean * 0.25 - _motion_lean * 0.15, -24.0 + drop * 0.65 + idle_bob + walk_bob)
	var shoulder := Vector2(push_lean + _motion_lean + sin(_walk_phase) * 0.7 * _move_blend, -40.0 + drop + idle_bob + walk_bob + _push_blend * 2.5 - _climb_blend * 2.0 + brace)
	var head_center := Vector2(2.5 + push_lean + _motion_lean * 0.65, -51.0 + drop + idle_bob + walk_bob - air * 1.5 - _climb_blend * 1.5 + brace * 0.35)

	_draw_shadow()
	_draw_step_dust()
	_draw_back_leg(hip, stride, crouch, air)
	_draw_back_arm(shoulder, stride, crouch, air)
	_draw_coat(shoulder, hip, crouch, air)
	_draw_front_leg(hip, stride, crouch, air)
	_draw_front_arm(shoulder, stride, crouch, air) 
	_draw_head(head_center, crouch, air)

func _draw_step_dust() -> void:
	if _dust_timer <= 0.0:
		return
	var strength := _dust_timer / 0.16
	for index in range(3):
		var spread := float(index - 1)
		var center := Vector2(_dust_side * (5.0 + (1.0 - strength) * 7.0) + spread * 3.0, -2.0 - (1.0 - strength) * 4.0)
		draw_circle(center, (1.0 + strength * 1.4) * (1.0 - absf(spread) * 0.18), Color(0.48, 0.49, 0.43, strength * 0.22))

func _draw_shadow() -> void:
	var points := PackedVector2Array()
	for index in range(20):
		var angle := TAU * float(index) / 20.0
		points.append(Vector2(cos(angle) * 13.0, -0.4 + sin(angle) * 2.3))
	draw_colored_polygon(points, Color(0.008, 0.012, 0.013, 0.42))

func _draw_back_leg(hip: Vector2, stride: float, crouch: float, air: float) -> void:
	var knee := hip + Vector2(-5.0 - stride * 0.34 - _air_rise_blend * 2.0, 11.0 - crouch * 1.0 - air * 2.0 - _air_rise_blend * 3.0 + _fall_blend * 2.0)
	var ankle := Vector2(-5.0 - stride - _air_rise_blend * 3.0, -1.0 - air * 6.0 - _air_rise_blend * 5.0 + _fall_blend * 2.0)
	_draw_segment(hip + Vector2(-2, 0), knee, 7.0, TROUSERS.darkened(0.18))
	_draw_segment(knee, ankle, 5.7, TROUSERS.darkened(0.12))
	_draw_boot(ankle + Vector2(-1.0, 0.0), true)

func _draw_front_leg(hip: Vector2, stride: float, crouch: float, air: float) -> void:
	var knee := hip + Vector2(5.0 + stride * 0.34 - _push_blend * 1.5 + _air_rise_blend * 2.0, 10.0 - crouch * 2.0 - air * 1.5 + _push_blend * 1.5 - _air_rise_blend * 4.0 + _fall_blend * 2.0)
	var ankle := Vector2(5.0 + stride - _push_blend * 2.0 + _air_rise_blend * 3.0, -1.0 - air * 7.0 - _air_rise_blend * 3.0 + _fall_blend * 3.0)
	_draw_segment(hip + Vector2(2, 0), knee, 7.4, TROUSERS)
	_draw_segment(knee, ankle, 6.0, TROUSERS.lightened(0.08))
	_draw_boot(ankle, false)

func _draw_boot(anchor: Vector2, back: bool) -> void:
	var shade := BOOTS.darkened(0.12) if back else BOOTS
	var offset := -1.0 if back else 0.0
	draw_colored_polygon(PackedVector2Array([
		anchor + Vector2(-3 + offset, -4),
		anchor + Vector2(3, -4),
		anchor + Vector2(4, -1),
		anchor + Vector2(8, 0),
		anchor + Vector2(7, 2),
		anchor + Vector2(-4, 2),
		anchor + Vector2(-5, 0)
	]), shade)
	draw_line(anchor + Vector2(-4, 1), anchor + Vector2(7, 1), Color(0.25, 0.27, 0.25), 1.0)

func _draw_back_arm(shoulder: Vector2, stride: float, crouch: float, air: float) -> void:
	var elbow := shoulder + Vector2(-7.0 - stride * 0.25 + _push_blend * 2.0 - _climb_blend * 2.0, 10.0 + crouch * 2.0 - _push_blend * 1.0 - _climb_blend * 8.0)
	var hand := elbow + Vector2(-1.0 + stride * 0.2 + _push_blend * 8.0 - _air_rise_blend * 2.0 - _climb_blend * 3.0, 9.0 - air * 2.0 - _push_blend * 3.0 - _air_rise_blend * 10.0 - _climb_blend * 13.0 + _fall_blend * 1.5)
	_draw_segment(shoulder + Vector2(-2, 1), elbow, 6.0, COAT_DARK)
	_draw_segment(elbow, hand, 4.5, COAT_DARK)
	draw_circle(hand, 2.4, SKIN.darkened(0.12))

func _draw_front_arm(shoulder: Vector2, stride: float, crouch: float, air: float) -> void:
	var brace := sin(_push_phase) * 0.7 * _push_blend
	var elbow := shoulder + Vector2(7.0 + stride * 0.28 + _push_blend * 5.0 + _air_rise_blend * 2.0 + _climb_blend * 2.0, 9.0 + crouch * 2.0 - air * 2.0 - _push_blend * 1.0 - _air_rise_blend * 7.0 - _climb_blend * 8.0 + _fall_blend * 2.0)
	var hand := elbow + Vector2(1.5 - stride * 0.2 + _push_blend * 10.0 + _air_rise_blend * 3.0 + _climb_blend * 3.0, 9.0 + air * 1.0 - _push_blend * 6.0 + brace * 0.3 - _air_rise_blend * 9.0 - _climb_blend * 13.0 + _fall_blend * 3.0)
	_draw_segment(shoulder + Vector2(2, 1), elbow, 6.4, COAT)
	_draw_segment(elbow, hand, 4.7, COAT_LIGHT.darkened(0.1))
	draw_circle(hand, 2.5, SKIN) 

func _draw_coat(shoulder: Vector2, hip: Vector2, crouch: float, air: float) -> void:
	var lean := crouch * 3.0 - air * 1.5
	draw_colored_polygon(PackedVector2Array([
		shoulder + Vector2(-7.0, -1.0),
		shoulder + Vector2(5.0, -2.0),
		shoulder + Vector2(9.0, 5.0),
		hip + Vector2(7.0 + lean, 2.0),
		hip + Vector2(4.0, 5.0),
		hip + Vector2(-7.0, 4.0),
		hip + Vector2(-9.0, -2.0),
		shoulder + Vector2(-10.0, 5.0)
	]), COAT)
	draw_colored_polygon(PackedVector2Array([
		shoulder + Vector2(-7.0, 0.0),
		shoulder + Vector2(3.0, 0.0),
		shoulder + Vector2(1.0, 7.0),
		hip + Vector2(-2.0, 1.0),
		hip + Vector2(-7.0, 2.0)
	]), COAT_LIGHT.darkened(0.22))
	draw_line(shoulder + Vector2(3.0, 2.0), hip + Vector2(3.0, 3.0), COAT_DARK, 1.3)
	draw_line(shoulder + Vector2(-5.0, 8.0), shoulder + Vector2(5.0, 8.0), SEAM.darkened(0.18), 1.0)
	draw_line(hip + Vector2(-6.0, 3.0), hip + Vector2(6.0, 3.0), COAT_DARK, 1.0)
	draw_circle(shoulder + Vector2(2.0, 11.0), 1.0, SEAM)

func _draw_head(center: Vector2, crouch: float, air: float) -> void:
	var head_points := PackedVector2Array([
		center + Vector2(-6.0, -7.0),
		center + Vector2(-2.0, -10.0),
		center + Vector2(4.0, -9.0),
		center + Vector2(7.0, -5.0),
		center + Vector2(8.0, -1.0),
		center + Vector2(11.0, 1.0),
		center + Vector2(8.0, 3.0),
		center + Vector2(6.0, 7.0),
		center + Vector2(-2.0, 8.0),
		center + Vector2(-7.0, 4.0),
		center + Vector2(-8.0, -2.0)
	])
	draw_colored_polygon(head_points, SKIN)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-8.0, -2.0),
		center + Vector2(-7.0, -8.0),
		center + Vector2(-2.0, -12.0),
		center + Vector2(4.0, -11.0),
		center + Vector2(8.0, -7.0),
		center + Vector2(5.0, -6.0),
		center + Vector2(1.0, -8.0),
		center + Vector2(-2.0, -4.0),
		center + Vector2(-6.0, -3.0)
	]), HAIR)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(7.0, -1.0),
		center + Vector2(11.0, 1.0),
		center + Vector2(8.0, 2.0),
		center + Vector2(6.0, 1.0)
	]), SKIN.darkened(0.1))
	draw_circle(center + Vector2(6.0, -1.5), 0.75, Color(0.025, 0.03, 0.03))
	draw_line(center + Vector2(-5.0, -5.0), center + Vector2(-1.0, -7.0), Color(0.25, 0.25, 0.22), 1.0)

func _draw_segment(start: Vector2, finish: Vector2, width: float, tint: Color) -> void:
	draw_line(start, finish, tint, width, true)
	draw_circle(start, width * 0.5, tint)
	draw_circle(finish, width * 0.5, tint)
