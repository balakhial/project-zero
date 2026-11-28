extends CharacterBody2D

const SPEED := 245.0
const JUMP_VELOCITY := -410.0

func _ready() -> void:
    var collision := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 13.0
    capsule.height = 48.0
    collision.shape = capsule
    collision.position = Vector2(0, -24)
    add_child(collision)

    var body := Polygon2D.new()
    body.polygon = PackedVector2Array([
        Vector2(-10, -44), Vector2(10, -44), Vector2(13, -29),
        Vector2(9, -10), Vector2(11, 0), Vector2(-11, 0),
        Vector2(-9, -10), Vector2(-13, -29)
    ])
    body.color = Color(0.78, 0.16, 0.12)
    add_child(body)

    var head := Polygon2D.new()
    head.polygon = PackedVector2Array([
        Vector2(-8, -57), Vector2(8, -57), Vector2(10, -46),
        Vector2(5, -40), Vector2(-6, -40), Vector2(-10, -47)
    ])
    head.color = Color(0.10, 0.11, 0.13)
    add_child(head)

    var camera := Camera2D.new()
    camera.position = Vector2(0, -105)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.limit_left = 0
    camera.limit_bottom = 720
    add_child(camera)
    camera.make_current()

func _physics_process(delta: float) -> void:
    var direction := Input.get_axis("move_left", "move_right")
    velocity.x = direction * SPEED

    if not is_on_floor():
        velocity.y += get_gravity().y * delta
    elif velocity.y > 0.0:
        velocity.y = 0.0

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    move_and_slide()
