extends RigidBody2D

const NOISE_INTERVAL := 0.8
const NOISE_SPEED_THRESHOLD := 75.0

var _noise_timer := 0.0

func _physics_process(delta: float) -> void:
	_noise_timer = maxf(_noise_timer - delta, 0.0)
	if _noise_timer > 0.0:
		return
	var speed := linear_velocity.length()
	if speed < NOISE_SPEED_THRESHOLD:
		return

	_noise_timer = NOISE_INTERVAL
	GameManager.report_noise(global_position, clampf(speed * 1.8, 180.0, 420.0))

func _ready() -> void:
    name = "PushableCrate"
    add_to_group("pushable")
    mass = 0.8
    gravity_scale = 1.0
    lock_rotation = true
    can_sleep = false
    continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY

    var physics := PhysicsMaterial.new()
    physics.friction = 0.65
    physics.bounce = 0.0
    physics_material_override = physics

    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(52, 52)
    collision.shape = shape
    add_child(collision)

    var face := ColorRect.new()
    face.position = Vector2(-26, -26)
    face.size = Vector2(52, 52)
    face.color = Color(0.22, 0.25, 0.24)
    add_child(face)

    var inset := ColorRect.new()
    inset.position = Vector2(-21, -21)
    inset.size = Vector2(42, 42)
    inset.color = Color(0.15, 0.18, 0.18)
    add_child(inset)

    var stripe := ColorRect.new()
    stripe.position = Vector2(-18, -3)
    stripe.size = Vector2(36, 6)
    stripe.color = Color(0.42, 0.32, 0.20)
    add_child(stripe)
