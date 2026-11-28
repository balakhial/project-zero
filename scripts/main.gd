extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
    _setup_input()
    _make_world()

func _setup_input() -> void:
    _bind_key("move_left", KEY_A)
    _bind_key("move_left", KEY_LEFT)
    _bind_key("move_right", KEY_D)
    _bind_key("move_right", KEY_RIGHT)
    _bind_key("jump", KEY_SPACE)
    _bind_key("jump", KEY_W)

func _bind_key(action: String, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = key
    InputMap.action_add_event(action, event)

func _make_world() -> void:
    var background := ColorRect.new()
    background.color = Color(0.035, 0.052, 0.062)
    background.size = Vector2(2600, 720)
    add_child(background)

    for i in range(12):
        var pillar := ColorRect.new()
        pillar.color = Color(0.065, 0.082, 0.088)
        pillar.position = Vector2(100 + i * 215, 100)
        pillar.size = Vector2(42, 500)
        add_child(pillar)

    _make_floor(Vector2(1300, 690), Vector2(2600, 60))
    _make_floor(Vector2(600, 560), Vector2(190, 22))
    _make_floor(Vector2(950, 490), Vector2(160, 22))

    var player := CharacterBody2D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector2(120, 620)
    add_child(player)

    var title := Label.new()
    title.text = "PROJECT ZERO  /  CHAPTER 01: THE SILENT STATION"
    title.position = Vector2(28, 22)
    title.add_theme_font_size_override("font_size", 18)
    title.add_theme_color_override("font_color", Color(0.72, 0.78, 0.77))
    var ui := CanvasLayer.new()
    add_child(ui)
    ui.add_child(title)

    var controls := Label.new()
    controls.text = "A/D or arrows: Move     SPACE: Jump"
    controls.position = Vector2(28, 52)
    controls.add_theme_color_override("font_color", Color(0.55, 0.63, 0.62))
    ui.add_child(controls)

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
