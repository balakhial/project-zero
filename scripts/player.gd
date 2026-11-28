extends CharacterBody2D

const SPEED := 245.0
const JUMP_VELOCITY := -410.0
const PUSH_IMPULSE := 24.0

var visuals: Node2D
var torso: Polygon2D
var head: Polygon2D
var left_arm: Polygon2D
var right_arm: Polygon2D
var left_leg: Polygon2D
var right_leg: Polygon2D
var _clock := 0.0
var _walk_clock := 0.0

func _ready() -> void:
    add_to_group("player")
    var collision := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 13.0
    capsule.height = 48.0
    collision.shape = capsule
    collision.position = Vector2(0, -24)
    add_child(collision)

    visuals = Node2D.new()
    visuals.name = "CharacterVisuals"
    add_child(visuals)

    left_leg = _make_limb(
        PackedVector2Array([Vector2(-3, -1), Vector2(3, -1), Vector2(5, 17), Vector2(-2, 17)]),
        Color(0.12, 0.14, 0.15), Vector2(-5, -13)
    )
    right_leg = _make_limb(
        PackedVector2Array([Vector2(-3, -1), Vector2(3, -1), Vector2(5, 17), Vector2(-2, 17)]),
        Color(0.09, 0.11, 0.12), Vector2(5, -13)
    )
    left_arm = _make_limb(
        PackedVector2Array([Vector2(-3, -2), Vector2(3, -1), Vector2(5, 16), Vector2(0, 18)]),
        Color(0.65, 0.13, 0.11), Vector2(-10, -37)
    )
    right_arm = _make_limb(
        PackedVector2Array([Vector2(-3, -1), Vector2(3, -2), Vector2(5, 18), Vector2(0, 16)]),
        Color(0.72, 0.14, 0.11), Vector2(10, -37)
    )

    torso = Polygon2D.new()
    torso.polygon = PackedVector2Array([
        Vector2(-10, -44), Vector2(10, -44), Vector2(13, -29),
        Vector2(9, -10), Vector2(11, 0), Vector2(-11, 0),
        Vector2(-9, -10), Vector2(-13, -29)
    ])
    torso.color = Color(0.78, 0.16, 0.12)
    visuals.add_child(torso)

    head = Polygon2D.new()
    head.polygon = PackedVector2Array([
        Vector2(-8, -57), Vector2(8, -57), Vector2(10, -46),
        Vector2(5, -40), Vector2(-6, -40), Vector2(-10, -47)
    ])
    head.color = Color(0.10, 0.11, 0.13)
    visuals.add_child(head)

    var camera := Camera2D.new()
    camera.position = Vector2(0, -105)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.limit_left = 0
    camera.limit_bottom = 720
    add_child(camera)
    camera.make_current()

func _make_limb(points: PackedVector2Array, tint: Color, pivot: Vector2) -> Polygon2D:
    var limb := Polygon2D.new()
    limb.polygon = points
    limb.color = tint
    limb.position = pivot
    visuals.add_child(limb)
    return limb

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
    _push_rigid_bodies(direction)

func _push_rigid_bodies(direction: float) -> void:
    if is_zero_approx(direction):
        return

    for index in get_slide_collision_count():
        var collision := get_slide_collision(index)
        var body := collision.get_collider()
        if body is RigidBody2D and body.is_in_group("pushable"):
            var normal := collision.get_normal()
            if absf(normal.x) > 0.5 and normal.x * direction < 0.0:
                body.sleeping = false
                body.apply_central_impulse(Vector2(direction * PUSH_IMPULSE, -1.5))

func _process(delta: float) -> void:
    _clock += delta
    var moving := absf(velocity.x) > 8.0
    if moving and is_on_floor():
        _walk_clock += delta * 10.5
    if absf(velocity.x) > 1.0:
        visuals.scale.x = signf(velocity.x)

    if not is_on_floor():
        left_leg.rotation = lerpf(left_leg.rotation, -0.55, delta * 9.0)
        right_leg.rotation = lerpf(right_leg.rotation, 0.55, delta * 9.0)
        left_arm.rotation = lerpf(left_arm.rotation, -0.75, delta * 9.0)
        right_arm.rotation = lerpf(right_arm.rotation, 0.75, delta * 9.0)
        torso.rotation = lerpf(torso.rotation, -0.06, delta * 7.0)
    elif moving:
        left_leg.rotation = sin(_walk_clock) * 0.55
        right_leg.rotation = sin(_walk_clock + PI) * 0.55
        left_arm.rotation = sin(_walk_clock + PI) * 0.38
        right_arm.rotation = sin(_walk_clock) * 0.38
        torso.rotation = sin(_walk_clock * 2.0) * 0.025
    else:
        var breath := sin(_clock * 2.0)
        left_leg.rotation = lerpf(left_leg.rotation, 0.0, delta * 8.0)
        right_leg.rotation = lerpf(right_leg.rotation, 0.0, delta * 8.0)
        left_arm.rotation = lerpf(left_arm.rotation, -0.04, delta * 5.0)
        right_arm.rotation = lerpf(right_arm.rotation, 0.04, delta * 5.0)
        torso.rotation = breath * 0.012
        head.position.y = sin(_clock * 2.0) * 0.7
