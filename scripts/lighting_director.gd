extends Node2D

const LIGHT_POSITIONS: Array[Vector2] = [
	Vector2(180.0, 205.0),
	Vector2(520.0, 205.0),
	Vector2(860.0, 205.0),
	Vector2(1200.0, 205.0),
	Vector2(1540.0, 205.0),
	Vector2(1880.0, 205.0),
	Vector2(2220.0, 205.0),
	Vector2(2520.0, 205.0)
]

var _fixtures: Array[PointLight2D] = []
var _alarm_light: PointLight2D
var _elapsed := 0.0
var _main_powered := false
var _auxiliary_powered := false

func _ready() -> void:
	_create_fixture_texture()
	_create_lights()

func configure(generator: Node, breaker: Node) -> void:
	if is_instance_valid(generator) and generator.has_signal("power_changed"):
		generator.connect("power_changed", Callable(self, "set_main_power"))
		if generator.has_method("is_power_available"):
			set_main_power(bool(generator.call("is_power_available")))

	if is_instance_valid(breaker) and breaker.has_signal("circuit_changed"):
		breaker.connect("circuit_changed", Callable(self, "set_auxiliary_power"))
		if breaker.has_method("is_circuit_active"):
			set_auxiliary_power(bool(breaker.call("is_circuit_active")))

	_update_power_visuals()

func set_main_power(value: bool) -> void:
	_main_powered = value
	_update_power_visuals()

func set_auxiliary_power(value: bool) -> void:
	_auxiliary_powered = value
	_update_power_visuals()

func _update_power_visuals() -> void:
	for index in range(_fixtures.size()):
		var powered := _main_powered if index < 4 else _auxiliary_powered
		_fixtures[index].energy = 0.62 if powered else 0.025
	if is_instance_valid(_alarm_light):
		_alarm_light.energy = 0.10 if _auxiliary_powered else 0.0

func _create_fixture_texture() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.88, 0.68, 0.42))
	gradient.add_point(0.28, Color(1.0, 0.78, 0.54, 0.22))
	gradient.add_point(0.68, Color(0.82, 0.72, 0.58, 0.055))
	gradient.add_point(1.0, Color(0.65, 0.72, 0.78, 0.0))

	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)

	for index in range(LIGHT_POSITIONS.size()):
		var fixture := PointLight2D.new()
		fixture.name = "OverheadLight_%02d" % index
		fixture.position = LIGHT_POSITIONS[index]
		fixture.texture = texture
		fixture.texture_scale = 2.25
		fixture.color = Color(0.78, 0.86, 0.82)
		fixture.energy = 0.62
		fixture.shadow_enabled = false
		add_child(fixture)
		_fixtures.append(fixture)

	var alarm_gradient := Gradient.new()
	alarm_gradient.set_color(0, Color(1.0, 0.30, 0.20, 0.46))
	alarm_gradient.add_point(0.42, Color(0.95, 0.12, 0.08, 0.18))
	alarm_gradient.add_point(1.0, Color(0.8, 0.08, 0.04, 0.0))
	var alarm_texture := GradientTexture2D.new()
	alarm_texture.gradient = alarm_gradient
	alarm_texture.width = 192
	alarm_texture.height = 192
	alarm_texture.fill = GradientTexture2D.FILL_RADIAL
	alarm_texture.fill_from = Vector2(0.5, 0.5)
	alarm_texture.fill_to = Vector2(0.5, 0.0)

	_alarm_light = PointLight2D.new()
	_alarm_light.name = "SecurityAlarmGlow"
	_alarm_light.position = Vector2(1150.0, 585.0)
	_alarm_light.texture = alarm_texture
	_alarm_light.texture_scale = 1.45
	_alarm_light.color = Color(1.0, 0.28, 0.18)
	_alarm_light.energy = 0.0
	_alarm_light.shadow_enabled = false
	add_child(_alarm_light)

func _process(delta: float) -> void:
	_elapsed += delta
	for index in range(_fixtures.size()):
		var powered := _main_powered if index < 4 else _auxiliary_powered
		if powered:
			var wave := sin(_elapsed * 1.7 + float(index) * 1.91) * 0.035
			var secondary := sin(_elapsed * 4.3 + float(index) * 0.73) * 0.012
			_fixtures[index].energy = 0.62 + wave + secondary
		else:
			_fixtures[index].energy = 0.025

	if is_instance_valid(_alarm_light):
		if _auxiliary_powered:
			var pulse := maxf(0.0, sin(_elapsed * 2.8))
			_alarm_light.energy = 0.10 + pulse * 0.24
		else:
			_alarm_light.energy = 0.0
