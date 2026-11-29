extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CRATE_SCRIPT = preload("res://scripts/crate.gd")
const PLATE_SCRIPT = preload("res://scripts/pressure_plate.gd")
const GATE_SCRIPT = preload("res://scripts/gate.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const EXIT_SCRIPT = preload("res://scripts/chapter_exit.gd")
const HIDE_SPOT_SCRIPT = preload("res://scripts/hide_spot.gd")
const CHECKPOINT_SCRIPT = preload("res://scripts/checkpoint.gd")
const LEVER_SCRIPT = preload("res://scripts/lever.gd")
const GENERATOR_PANEL_SCRIPT = preload("res://scripts/generator_panel.gd")
const POWER_LAMP_SCRIPT = preload("res://scripts/power_lamp.gd")
const CIRCUIT_BREAKER_SCRIPT = preload("res://scripts/circuit_breaker.gd")
const SECURITY_CAMERA_SCRIPT = preload("res://scripts/security_camera.gd")
const CINEMATIC_DIRECTOR_SCRIPT = preload("res://scripts/cinematic_director.gd")
const CINEMATIC_TRIGGER_SCRIPT = preload("res://scripts/cinematic_trigger.gd")
const LIGHTING_DIRECTOR_SCRIPT = preload("res://scripts/lighting_director.gd")

var chapter_definition: ChapterDefinition
var objective_label: Label
var cinematic_director: Node
var objective_gate: Node2D

func build(definition: ChapterDefinition) -> void:
	if definition == null:
		push_error("LevelBuilder cannot build a chapter without a definition.")
		return
	chapter_definition = definition
	if not GameManager.puzzle_flag_changed.is_connected(_on_puzzle_flag_changed):
		GameManager.puzzle_flag_changed.connect(_on_puzzle_flag_changed)
	_make_world()
	_make_puzzle()
	_make_checkpoint()
	_make_auxiliary_lever()
	_make_generator_panel()
	_make_enemy()
	_make_power_lighting()
	_make_exit()
	_make_hide_spots()
	_make_atmosphere()
	_make_cinematic_director()
	_make_cinematic_trigger()
	_refresh_objective()

func on_run_state_changed(state: String) -> void:
	if not is_instance_valid(objective_label):
		return
	match state:
		GameManager.STATE_CAUGHT:
			objective_label.text = "SIGNAL LOST  /  RESTARTING"
			objective_label.add_theme_color_override("font_color", Color(0.9, 0.24, 0.18))
		GameManager.STATE_COMPLETED:
			objective_label.text = GameManager.chapter_title + " COMPLETE  /  YOU ESCAPED"
			objective_label.add_theme_color_override("font_color", Color(0.45, 0.78, 0.62))


func _on_puzzle_flag_changed(_flag_id: String, _value: bool) -> void:
	_refresh_objective()

func _on_gate_state_changed(_is_open: bool) -> void:
	_refresh_objective()

func _refresh_objective() -> void:
	if not is_instance_valid(objective_label):
		return
	var generator_online := GameManager.get_puzzle_flag("station_generator_powered", false)
	var auxiliary_enabled := GameManager.get_puzzle_flag("station_auxiliary_circuit_enabled", false) and generator_online
	var shutter_open := is_instance_valid(objective_gate) and bool(objective_gate.get("is_open"))
	var generator_text := "ONLINE" if generator_online else "OFFLINE"
	var auxiliary_text := "ACTIVE" if auxiliary_enabled else "INACTIVE"
	var shutter_text := "OPEN" if shutter_open else "CLOSED"
	objective_label.text = "STATION SYSTEMS  /  LIVE STATUS\nGENERATOR  %s     AUX CIRCUIT  %s\nSECURITY SHUTTER  %s" % [generator_text, auxiliary_text, shutter_text]
	objective_label.add_theme_color_override("font_color", Color(0.52, 0.76, 0.62) if generator_online and auxiliary_enabled and shutter_open else Color(0.65, 0.70, 0.67))

func _make_world() -> void:
	_rect(Vector2.ZERO, chapter_definition.world_size, Color(0.018, 0.029, 0.039))
	_rect(Vector2(0, 90), Vector2(chapter_definition.world_size.x, 510), Color(0.035, 0.052, 0.061))

	for i in range(13):
		var x := 35.0 + i * 210.0
		_rect(Vector2(x, 175), Vector2(118, 250), Color(0.025, 0.039, 0.048))
		_rect(Vector2(x + 5, 180), Vector2(108, 240), Color(0.045, 0.065, 0.071))
		_rect(Vector2(x + 10, 185), Vector2(4, 230), Color(0.075, 0.095, 0.098))
		_rect(Vector2(x - 18, 92), Vector2(18, 500), Color(0.065, 0.082, 0.088))
		_rect(Vector2(x + 118, 92), Vector2(12, 500), Color(0.055, 0.071, 0.078))

	_rect(Vector2(0, 78), Vector2(chapter_definition.world_size.x, 18), Color(0.085, 0.105, 0.108))
	_rect(Vector2(0, 103), Vector2(chapter_definition.world_size.x, 5), Color(0.11, 0.14, 0.14))
	for i in range(9):
		var x := 115.0 + i * 285.0
		_rect(Vector2(x, 120), Vector2(92, 5), Color(0.38, 0.48, 0.47))
		_rect(Vector2(x + 8, 126), Vector2(76, 2), Color(0.15, 0.22, 0.22))
		_rect(Vector2(x + 38, 95), Vector2(3, 25), Color(0.12, 0.15, 0.15))

	_rect(Vector2(0, 600), Vector2(chapter_definition.world_size.x, 90), Color(0.055, 0.073, 0.078))
	_rect(Vector2(0, 600), Vector2(chapter_definition.world_size.x, 4), Color(0.20, 0.24, 0.23))
	_rect(Vector2(0, 650), Vector2(chapter_definition.world_size.x, 3), Color(0.10, 0.14, 0.14))
	_rect(Vector2(0, 678), Vector2(chapter_definition.world_size.x, 12), Color(0.12, 0.15, 0.15))
	for i in range(53):
		_rect(Vector2(i * 50.0, 678), Vector2(25, 3), Color(0.25, 0.20, 0.12))

	_rect(Vector2(2070, 230), Vector2(420, 370), Color(0.012, 0.019, 0.025))
	_rect(Vector2(2085, 245), Vector2(390, 355), Color(0.025, 0.035, 0.041))
	_rect(Vector2(2100, 260), Vector2(8, 330), Color(0.12, 0.15, 0.15))
	_rect(Vector2(2450, 260), Vector2(8, 330), Color(0.12, 0.15, 0.15))
	for i in range(5):
		_rect(Vector2(2120 + i * 70, 285), Vector2(3, 275), Color(0.055, 0.075, 0.08))

	_make_sign(Vector2(250, 205), "PLATFORM 04", "SERVICE CLOSED")
	_make_sign(Vector2(1510, 205), "NORTH EXIT", "NO SIGNAL")

	_make_floor(Vector2(chapter_definition.world_size.x * 0.5, chapter_definition.floor_y), Vector2(chapter_definition.world_size.x, 60))
	_make_floor(Vector2(600, 560), Vector2(190, 22))
	_make_floor(Vector2(950, 490), Vector2(160, 22))
	_make_low_clearance_section()

	var player := CharacterBody2D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = GameManager.checkpoint_position
	player.set("camera_bounds", chapter_definition.camera_bounds)
	add_child(player)

func _make_puzzle() -> void:
	var crate := RigidBody2D.new()
	crate.set_script(CRATE_SCRIPT)
	crate.position = chapter_definition.crate_position
	add_child(crate)

	var gate := Node2D.new()
	gate.name = "Gate"
	gate.set_script(GATE_SCRIPT)
	gate.position = chapter_definition.gate_position
	add_child(gate)
	objective_gate = gate
	gate.connect("open_state_changed", Callable(self, "_on_gate_state_changed"))

	var plate := Area2D.new()
	plate.set_script(PLATE_SCRIPT)
	plate.position = chapter_definition.pressure_plate_position
	add_child(plate)
	plate.configure(gate)

	objective_label = Label.new()
	objective_label.text = chapter_definition.objective
	objective_label.position = Vector2(28, 88)
	objective_label.add_theme_font_size_override("font_size", 13)
	objective_label.add_theme_color_override("font_color", Color(0.65, 0.70, 0.67))
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(objective_label)

func _make_checkpoint() -> void:
	var checkpoint := Area2D.new()
	checkpoint.set_script(CHECKPOINT_SCRIPT)
	checkpoint.position = chapter_definition.checkpoint_position
	add_child(checkpoint)

func _make_auxiliary_lever() -> void:
	var lever := Node2D.new()
	lever.set_script(LEVER_SCRIPT)
	lever.position = chapter_definition.lever_position
	add_child(lever)
	lever.set("persistence_id", "station_gate_aux_lever")
	lever.configure(get_node_or_null("Gate") as Node2D)

func _make_generator_panel() -> void:
	var panel := Node2D.new()
	panel.name = "GeneratorPanel"
	panel.set_script(GENERATOR_PANEL_SCRIPT)
	panel.position = chapter_definition.generator_panel_position
	add_child(panel)
	panel.call("configure", get_node_or_null("Gate"))

func _make_power_lighting() -> void:
	var generator := get_node_or_null("GeneratorPanel")
	var guard := get_node_or_null("StationGuard")
	var powered := GameManager.get_puzzle_flag("station_generator_powered", false)
	var breaker := Node2D.new()
	breaker.name = "AuxiliaryCircuitBreaker"
	breaker.set_script(CIRCUIT_BREAKER_SCRIPT)
	breaker.position = chapter_definition.circuit_breaker_position
	add_child(breaker)
	breaker.call("configure", generator)

	for index in range(chapter_definition.power_lamp_positions.size()):
		var lamp := Node2D.new()
		lamp.set_script(POWER_LAMP_SCRIPT)
		lamp.position = chapter_definition.power_lamp_positions[index]
		add_child(lamp)
		if index < 2:
			lamp.call("set_powered", powered)
			if is_instance_valid(generator):
				generator.connect("power_changed", Callable(lamp, "set_powered"))
		else:
			lamp.call("set_powered", bool(breaker.call("is_circuit_active")))
			breaker.connect("circuit_changed", Callable(lamp, "set_powered"))

	var alarm := Node2D.new()
	alarm.name = "PowerAlarmBeacon"
	alarm.set_script(POWER_LAMP_SCRIPT)
	alarm.position = chapter_definition.power_alarm_position
	add_child(alarm)
	alarm.call("configure", true)
	alarm.call("set_powered", bool(breaker.call("is_circuit_active")))
	breaker.connect("circuit_changed", Callable(alarm, "set_powered"))

	for index in range(chapter_definition.security_camera_positions.size()):
		var camera := Node2D.new()
		camera.name = "SecurityCamera_%02d" % (index + 1)
		camera.set_script(SECURITY_CAMERA_SCRIPT)
		camera.position = chapter_definition.security_camera_positions[index]
		add_child(camera)
		camera.call("configure", guard, bool(breaker.call("is_circuit_active")))
		breaker.connect("circuit_changed", Callable(camera, "set_powered"))

func _make_enemy() -> void:
	var guard := CharacterBody2D.new()
	guard.set_script(ENEMY_SCRIPT)
	guard.position = chapter_definition.enemy_position
	add_child(guard)

func _make_exit() -> void:
	var exit_zone := Area2D.new()
	exit_zone.set_script(EXIT_SCRIPT)
	exit_zone.position = chapter_definition.exit_position
	add_child(exit_zone)

func _make_hide_spots() -> void:
	for spot_position in chapter_definition.hide_spot_positions:
		var spot := Node2D.new()
		spot.set_script(HIDE_SPOT_SCRIPT)
		spot.position = spot_position
		add_child(spot)

func _make_atmosphere() -> void:
	var dust := GPUParticles2D.new()
	dust.name = "StationDust"
	dust.position = Vector2(640, 360)
	dust.amount = 42
	dust.lifetime = 9.0
	dust.preprocess = 4.0
	dust.visibility_rect = Rect2(-700, -330, 1400, 660)
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	material.emission_box_extents = Vector3(680, 300, 0)
	material.direction = Vector3(-0.2, -0.15, 0)
	material.spread = 35.0
	material.initial_velocity_min = 3.0
	material.initial_velocity_max = 10.0
	material.gravity = Vector3(-1.5, -0.5, 0)
	material.scale_min = 0.5
	material.scale_max = 1.3
	material.color = Color(0.58, 0.66, 0.64, 0.28)
	dust.process_material = material

	var dust_image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	dust_image.fill(Color(0, 0, 0, 0))
	for py in range(8):
		for px in range(8):
			var distance := Vector2(px - 3.5, py - 3.5).length()
			if distance <= 3.5:
				var alpha := clampf(1.0 - distance / 4.0, 0.0, 1.0)
				dust_image.set_pixel(px, py, Color(1, 1, 1, alpha))
	dust.texture = ImageTexture.create_from_image(dust_image)
	add_child(dust)

	var grade := CanvasModulate.new()
	grade.color = Color(0.82, 0.88, 0.90)
	add_child(grade)

	var lighting := Node2D.new()
	lighting.name = "LightingDirector"
	lighting.set_script(LIGHTING_DIRECTOR_SCRIPT)
	add_child(lighting)
	lighting.call(
		"configure",
		get_node_or_null("GeneratorPanel"),
		get_node_or_null("AuxiliaryCircuitBreaker")
	)

func _make_cinematic_director() -> void:
	cinematic_director = Node.new()
	cinematic_director.name = "CinematicDirector"
	cinematic_director.set_script(CINEMATIC_DIRECTOR_SCRIPT)
	add_child(cinematic_director)

func _make_cinematic_trigger() -> void:
	var trigger := Area2D.new()
	trigger.name = "FirstRevealTrigger"
	trigger.set_script(CINEMATIC_TRIGGER_SCRIPT)
	trigger.position = chapter_definition.cinematic_trigger_position
	add_child(trigger)
	trigger.call(
		"configure",
		cinematic_director,
		chapter_definition.cinematic_focus_position,
		chapter_definition.cinematic_caption,
		chapter_definition.cinematic_camera_zoom,
		chapter_definition.cinematic_pan_duration,
		chapter_definition.cinematic_hold_duration,
		chapter_definition.cinematic_trigger_radius,
		chapter_definition.cinematic_once_flag,
		chapter_definition.cinematic_reveal_noise
	)

func _make_sign(pos: Vector2, heading: String, subheading: String) -> void:
	_rect(pos, Vector2(190, 66), Color(0.025, 0.037, 0.042))
	_rect(pos, Vector2(190, 3), Color(0.32, 0.39, 0.37))
	var top := Label.new()
	top.text = heading
	top.position = pos + Vector2(12, 8)
	top.add_theme_font_size_override("font_size", 15)
	top.add_theme_color_override("font_color", Color(0.68, 0.76, 0.72))
	add_child(top)
	var bottom := Label.new()
	bottom.text = subheading
	bottom.position = pos + Vector2(12, 34)
	bottom.add_theme_font_size_override("font_size", 10)
	bottom.add_theme_color_override("font_color", Color(0.50, 0.30, 0.23))
	add_child(bottom)

func _rect(pos: Vector2, dimensions: Vector2, tint: Color) -> void:
	var visual := ColorRect.new()
	visual.position = pos
	visual.size = dimensions
	visual.color = tint
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(visual)

func _make_floor(pos: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	var visual := ColorRect.new()
	visual.position = -dimensions / 2.0
	visual.size = dimensions
	visual.color = Color(0.12, 0.16, 0.17)
	body.add_child(visual)
	add_child(body)

func _make_low_clearance_section() -> void:
	var beam := StaticBody2D.new()
	beam.name = "LowClearanceBeam"
	beam.position = Vector2(310.0, 606.0)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(220.0, 24.0)
	collision.shape = shape
	beam.add_child(collision)

	var visual := ColorRect.new()
	visual.position = Vector2(-110.0, -12.0)
	visual.size = Vector2(220.0, 24.0)
	visual.color = Color(0.075, 0.095, 0.096)
	beam.add_child(visual)
	add_child(beam)

	_rect(Vector2(205.0, 548.0), Vector2(176.0, 34.0), Color(0.022, 0.034, 0.037))
	var warning := Label.new()
	warning.text = "LOW CLEARANCE  /  CROUCH"
	warning.position = Vector2(214.0, 555.0)
	warning.add_theme_font_size_override("font_size", 10)
	warning.add_theme_color_override("font_color", Color(0.68, 0.57, 0.39))
	add_child(warning)

