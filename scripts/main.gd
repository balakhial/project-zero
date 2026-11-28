extends Node2D

const LEVEL_BUILDER_SCRIPT = preload("res://scripts/level_builder.gd")
const CHAPTER_CONFIG = preload("res://resources/chapters/chapter_01.tres")

var level_builder: Node2D

func _ready() -> void:
	GameManager.configure_chapter(CHAPTER_CONFIG)
	GameManager.reset_run()
	_setup_input()
	level_builder = Node2D.new()
	level_builder.name = "LevelBuilder"
	level_builder.set_script(LEVEL_BUILDER_SCRIPT)
	add_child(level_builder)
	level_builder.call("build", CHAPTER_CONFIG)
	GameManager.run_state_changed.connect(_on_run_state_changed)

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

func _bind_key(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()

func _on_run_state_changed(state: String) -> void:
	if is_instance_valid(level_builder):
		level_builder.call("on_run_state_changed", state)
