extends Node2D

const CHAPTER_CATALOG_SCRIPT = preload("res://scripts/chapter_catalog.gd")
const DEFAULT_CHAPTER_ID := "chapter_01"
const AUDIO_DIRECTOR_SCRIPT = preload("res://scripts/audio_director.gd")

var chapter_definition: ChapterDefinition
var level_builder: Node2D
var pause_layer: CanvasLayer
var pause_overlay: Control
var audio_director: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	if not _load_chapter(DEFAULT_CHAPTER_ID):
		return
	audio_director = Node.new()
	audio_director.name = "AudioDirector"
	audio_director.process_mode = Node.PROCESS_MODE_PAUSABLE
	audio_director.set_script(AUDIO_DIRECTOR_SCRIPT)
	add_child(audio_director)
	_build_pause_menu()
	GameManager.run_state_changed.connect(_on_run_state_changed)

func _load_chapter(target_chapter_id: String) -> bool:
	var definition: ChapterDefinition = CHAPTER_CATALOG_SCRIPT.get_definition(target_chapter_id)
	if definition == null:
		push_error("Unknown chapter ID: %s" % target_chapter_id)
		return false

	var validation_errors := definition.validate_definition()
	var next_chapter_error := CHAPTER_CATALOG_SCRIPT.validate_next_chapter(definition)
	if not next_chapter_error.is_empty():
		validation_errors.append(next_chapter_error)
	if not validation_errors.is_empty():
		for validation_error in validation_errors:
			push_error("Invalid chapter '%s': %s" % [target_chapter_id, validation_error])
		return false

	chapter_definition = definition
	GameManager.configure_chapter(chapter_definition)
	GameManager.reset_run()

	level_builder = Node2D.new()
	level_builder.name = "LevelBuilder"
	level_builder.process_mode = Node.PROCESS_MODE_PAUSABLE
	level_builder.set_script(chapter_definition.builder_script)
	add_child(level_builder)
	if not level_builder.has_method("build"):
		push_error("Chapter builder for '%s' must implement build(definition)." % target_chapter_id)
		level_builder.queue_free()
		return false
	level_builder.call("build", chapter_definition)
	return true

func _setup_input() -> void:
	_bind_key("move_left", KEY_A)
	_bind_key("move_left", KEY_LEFT)
	_bind_key("move_right", KEY_D)
	_bind_key("move_right", KEY_RIGHT)
	_bind_key("jump", KEY_SPACE)
	_bind_key("jump", KEY_W)
	_bind_key("crouch", KEY_C)
	_bind_key("crouch", KEY_S)
	_bind_key("crouch", KEY_DOWN)
	_bind_key("interact", KEY_E)
	_bind_key("restart", KEY_R)
	_bind_key("pause", KEY_ESCAPE)

func _bind_key(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _unhandled_input(event: InputEvent) -> void:
	if not is_inside_tree():
		return

	var viewport := get_viewport()
	if not is_instance_valid(viewport):
		return

	if event.is_action_pressed("pause") and not event.is_echo():
		if GameManager.is_run_active():
			_set_paused(not get_tree().paused)
		viewport.set_input_as_handled()
		return
	if event.is_action_pressed("restart"):
		_restart_chapter()
		viewport.set_input_as_handled()

func _build_pause_menu() -> void:
	pause_layer = CanvasLayer.new()
	pause_layer.name = "PauseMenuLayer"
	pause_layer.layer = 20
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_layer)

	pause_overlay = Control.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_layer.add_child(pause_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.005, 0.009, 0.012, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(390.0, 250.0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)

	var heading := Label.new()
	heading.text = "SYSTEM PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 23)
	heading.add_theme_color_override("font_color", Color(0.82, 0.88, 0.83))
	column.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "THE SILENT STATION"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color(0.48, 0.57, 0.53))
	column.add_child(subtitle)

	var resume_button := Button.new()
	resume_button.text = "RESUME  /  ESC"
	resume_button.custom_minimum_size.y = 42.0
	resume_button.pressed.connect(_set_paused.bind(false))
	column.add_child(resume_button)

	var restart_button := Button.new()
	restart_button.text = "RESTART CHECKPOINT  /  R"
	restart_button.custom_minimum_size.y = 38.0
	restart_button.pressed.connect(_restart_chapter)
	column.add_child(restart_button)

func _set_paused(paused: bool) -> void:
	if not GameManager.is_run_active():
		return
	get_tree().paused = paused
	pause_overlay.visible = paused

func _restart_chapter() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_run_state_changed(state: String) -> void:
	if state != GameManager.STATE_PLAYING and get_tree().paused:
		get_tree().paused = false
		pause_overlay.visible = false
	if is_instance_valid(level_builder):
		level_builder.call("on_run_state_changed", state)

	if state == GameManager.STATE_COMPLETED and not chapter_definition.next_chapter_id.is_empty():
		_advance_to_next_chapter.call_deferred(chapter_definition.chapter_id, chapter_definition.next_chapter_id)

func _advance_to_next_chapter(completed_chapter_id: String, next_chapter_id: String) -> void:
	await get_tree().create_timer(1.8).timeout
	if GameManager.state != GameManager.STATE_COMPLETED:
		return
	if chapter_definition == null or chapter_definition.chapter_id != completed_chapter_id:
		return
	if not CHAPTER_CATALOG_SCRIPT.has_chapter(next_chapter_id):
		push_error("Cannot advance: next chapter '%s' is not registered." % next_chapter_id)
		return

	get_tree().paused = false
	if is_instance_valid(level_builder):
		level_builder.queue_free()
		await get_tree().process_frame
	level_builder = null
	_load_chapter(next_chapter_id)
