extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const WORLD_WIDTH := 2600.0
const FLOOR_Y := 690.0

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
    _rect(Vector2.ZERO, Vector2(WORLD_WIDTH, 720), Color(0.018, 0.029, 0.039))
    _rect(Vector2(0, 90), Vector2(WORLD_WIDTH, 510), Color(0.035, 0.052, 0.061))

    # Distant station windows and structural ribs.
    for i in range(13):
        var x := 35.0 + i * 210.0
        _rect(Vector2(x, 175), Vector2(118, 250), Color(0.025, 0.039, 0.048))
        _rect(Vector2(x + 5, 180), Vector2(108, 240), Color(0.045, 0.065, 0.071))
        _rect(Vector2(x + 10, 185), Vector2(4, 230), Color(0.075, 0.095, 0.098))
        _rect(Vector2(x - 18, 92), Vector2(18, 500), Color(0.065, 0.082, 0.088))
        _rect(Vector2(x + 118, 92), Vector2(12, 500), Color(0.055, 0.071, 0.078))

    # Ceiling beams, cold strip lights and warning panels.
    _rect(Vector2(0, 78), Vector2(WORLD_WIDTH, 18), Color(0.085, 0.105, 0.108))
    _rect(Vector2(0, 103), Vector2(WORLD_WIDTH, 5), Color(0.11, 0.14, 0.14))
    for i in range(9):
        var x := 115.0 + i * 285.0
        _rect(Vector2(x, 120), Vector2(92, 5), Color(0.38, 0.48, 0.47))
        _rect(Vector2(x + 8, 126), Vector2(76, 2), Color(0.15, 0.22, 0.22))
        _rect(Vector2(x + 38, 95), Vector2(3, 25), Color(0.12, 0.15, 0.15))

    # Platform wall and rails.
    _rect(Vector2(0, 600), Vector2(WORLD_WIDTH, 90), Color(0.055, 0.073, 0.078))
    _rect(Vector2(0, 600), Vector2(WORLD_WIDTH, 4), Color(0.20, 0.24, 0.23))
    _rect(Vector2(0, 650), Vector2(WORLD_WIDTH, 3), Color(0.10, 0.14, 0.14))
    _rect(Vector2(0, 678), Vector2(WORLD_WIDTH, 12), Color(0.12, 0.15, 0.15))
    for i in range(53):
        _rect(Vector2(i * 50.0, 678), Vector2(25, 3), Color(0.25, 0.20, 0.12))

    # A distant tunnel mouth creates a strong visual destination.
    _rect(Vector2(2070, 230), Vector2(420, 370), Color(0.012, 0.019, 0.025))
    _rect(Vector2(2085, 245), Vector2(390, 355), Color(0.025, 0.035, 0.041))
    _rect(Vector2(2100, 260), Vector2(8, 330), Color(0.12, 0.15, 0.15))
    _rect(Vector2(2450, 260), Vector2(8, 330), Color(0.12, 0.15, 0.15))
    for i in range(5):
        _rect(Vector2(2120 + i * 70, 285), Vector2(3, 275), Color(0.055, 0.075, 0.08))

    _make_sign(Vector2(250, 205), "PLATFORM 04", "SERVICE CLOSED")
    _make_sign(Vector2(1510, 205), "NORTH EXIT", "NO SIGNAL")

    _make_floor(Vector2(1300, FLOOR_Y), Vector2(WORLD_WIDTH, 60))
    _make_floor(Vector2(600, 560), Vector2(190, 22))
    _make_floor(Vector2(950, 490), Vector2(160, 22))

    var player := CharacterBody2D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector2(120, 620)
    add_child(player)

    var ui := CanvasLayer.new()
    add_child(ui)
    var title := Label.new()
    title.text = "PROJECT ZERO   /   CHAPTER 01: THE SILENT STATION"
    title.position = Vector2(28, 22)
    title.add_theme_font_size_override("font_size", 17)
    title.add_theme_color_override("font_color", Color(0.72, 0.78, 0.77))
    ui.add_child(title)

    var controls := Label.new()
    controls.text = "A / D  or  ARROWS   MOVE          SPACE  JUMP"
    controls.position = Vector2(30, 52)
    controls.add_theme_font_size_override("font_size", 12)
    controls.add_theme_color_override("font_color", Color(0.48, 0.57, 0.57))
    ui.add_child(controls)

func _make_sign(pos: Vector2, heading: String, subheading: String) -> void:
    _rect(pos, Vector2(190, 66), Color(0.025, 0.037, 0.042))
    _rect(pos + Vector2(0, 0), Vector2(190, 3), Color(0.32, 0.39, 0.37))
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
