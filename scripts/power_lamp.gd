extends Node2D

@export var alarm_mode := false

var powered := false
var _phase := 0.0

func _ready() -> void:
	set_process(true)
	queue_redraw()

func configure(is_alarm: bool = false) -> void:
	alarm_mode = is_alarm
	queue_redraw()

func set_powered(value: bool) -> void:
	if powered == value:
		return
	powered = value
	queue_redraw()

func _process(delta: float) -> void:
	_phase = fposmod(_phase + delta, TAU)
	if alarm_mode or not powered:
		queue_redraw()
	elif sin(_phase * 2.4) > 0.985:
		queue_redraw()

func _draw() -> void:
	if alarm_mode:
		_draw_alarm()
	else:
		_draw_ceiling_lamp()

func _draw_ceiling_lamp() -> void:
	var housing := Color(0.10, 0.14, 0.15)
	draw_rect(Rect2(-31, -7, 62, 14), housing)
	draw_rect(Rect2(-25, -4, 50, 8), Color(0.20, 0.25, 0.24))
	if powered:
		var pulse := 0.92 + 0.08 * sin(_phase * 2.4)
		var glow := Color(0.78, 0.88, 0.76, 0.055 * pulse)
		var beam := PackedVector2Array([
			Vector2(-19, 8), Vector2(19, 8), Vector2(155, 440), Vector2(-155, 440)
		])
		draw_colored_polygon(beam, glow)
		draw_rect(Rect2(-23, -2, 46, 4), Color(0.82, 0.91, 0.78, pulse))
		draw_circle(Vector2.ZERO, 13.0, Color(0.72, 0.88, 0.72, 0.045))
	else:
		var blink := 0.18 if sin(_phase * 4.5) > 0.25 else 0.04
		draw_rect(Rect2(-23, -2, 46, 4), Color(0.48, 0.18, 0.12, blink))

func _draw_alarm() -> void:
	draw_rect(Rect2(-19, -11, 38, 22), Color(0.09, 0.12, 0.13))
	draw_rect(Rect2(-15, -7, 30, 14), Color(0.18, 0.21, 0.20))
	var active := powered and sin(_phase * 7.0) > -0.15
	var tint := Color(0.92, 0.28, 0.12, 0.95) if active else Color(0.20, 0.12, 0.10, 0.65)
	draw_circle(Vector2.ZERO, 7.0, tint)
	if active:
		draw_circle(Vector2.ZERO, 17.0, Color(0.95, 0.22, 0.08, 0.10))
