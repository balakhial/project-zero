extends Parallax2D
class_name StationDepthLayer

## Distant industrial silhouettes that move more slowly than the playable world.

const HORIZONTAL_OVERSCAN := 900.0

var _world_width := 4400.0
var _horizon_y := 590.0

func configure(world_width: float, horizon_y: float) -> void:
	_world_width = maxf(world_width, 640.0) + HORIZONTAL_OVERSCAN * 2.0
	_horizon_y = horizon_y
	scroll_scale = Vector2(0.28, 0.0)
	repeat_size = Vector2.ZERO
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-HORIZONTAL_OVERSCAN, _horizon_y - 215.0, _world_width, 220.0), Color(0.018, 0.029, 0.037, 0.62))
	draw_rect(Rect2(-HORIZONTAL_OVERSCAN, _horizon_y - 42.0, _world_width, 48.0), Color(0.12, 0.16, 0.17, 0.12))

	for index in range(int(ceil(_world_width / 146.0))):
		var x := float(index) * 146.0 - HORIZONTAL_OVERSCAN
		var width := 74.0 + float((index * 37) % 66)
		var height := 92.0 + float((index * 83) % 174)
		var top := _horizon_y - height
		var shade := 0.026 + float(index % 4) * 0.004
		draw_rect(Rect2(x, top, width, height), Color(shade, shade + 0.012, shade + 0.016, 0.94))
		draw_rect(Rect2(x + 5.0, top + 7.0, 3.0, height - 12.0), Color(0.16, 0.20, 0.20, 0.20))
		draw_rect(Rect2(x + width - 7.0, top + 5.0, 4.0, height - 10.0), Color(0.008, 0.014, 0.018, 0.55))

		for floor_index in range(2, int(height / 28.0)):
			var window_y := top + float(floor_index) * 25.0
			var window_alpha := 0.07 if (index + floor_index) % 3 == 0 else 0.025
			draw_rect(Rect2(x + 13.0, window_y, width - 26.0, 2.0), Color(0.48, 0.54, 0.49, window_alpha))

		if index % 3 == 1:
			draw_rect(Rect2(x - 24.0, top + 18.0, width + 64.0, 5.0), Color(0.12, 0.16, 0.17, 0.72))
			draw_rect(Rect2(x + 10.0, top + 12.0, 4.0, 30.0), Color(0.14, 0.18, 0.18, 0.65))
			draw_rect(Rect2(x + width + 28.0, top + 12.0, 4.0, 30.0), Color(0.14, 0.18, 0.18, 0.65))

	draw_rect(Rect2(-HORIZONTAL_OVERSCAN, _horizon_y - 12.0, _world_width, 14.0), Color(0.065, 0.09, 0.095, 0.9))
	draw_line(Vector2(-HORIZONTAL_OVERSCAN, _horizon_y - 14.0), Vector2(_world_width - HORIZONTAL_OVERSCAN, _horizon_y - 14.0), Color(0.24, 0.29, 0.28, 0.18), 2.0)
