extends CharacterBody2D

const PATROL_SPEED := 72.0
const CHASE_SPEED := 178.0
const DETECTION_RANGE := 390.0
const CATCH_DISTANCE := 34.0
const GRAVITY := 980.0

var patrol_left := 1510.0
var patrol_right := 1940.0
var facing := -1.0
var player: CharacterBody2D
var state := "patrol"
var caught := false
var visual: Node2D
var body_shape: CollisionShape2D
var sight_line: Line2D
var alert_label: Label
var alert_layer: CanvasLayer

func _ready() -> void:
    name = "StationGuard"
    collision_layer = 2
    collision_mask = 1
    player = get_tree().get_first_node_in_group("player") as CharacterBody2D

    body_shape = CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 14.0
    capsule.height = 54.0
    body_shape.shape = capsule
    body_shape.position = Vector2(0, -27)
    add_child(body_shape)

    visual = Node2D.new()
    add_child(visual)
    _build_visual()

    alert_layer = CanvasLayer.new()
    add_child(alert_layer)
    alert_label = Label.new()
    alert_label.text = "DETECTED  /  RUN"
    alert_label.visible = false
    alert_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
    alert_label.position = Vector2(-150, 70)
    alert_label.add_theme_font_size_override("font_size", 22)
    alert_label.add_theme_color_override("font_color", Color(0.9, 0.22, 0.16))
    alert_layer.add_child(alert_label)

    sight_line = Line2D.new()
    sight_line.width = 2.0
    sight_line.default_color = Color(0.75, 0.18, 0.12, 0.24)
    sight_line.points = PackedVector2Array([Vector2.ZERO, Vector2(facing * DETECTION_RANGE, 0)])
    visual.add_child(sight_line)

func _build_visual() -> void:
    var coat := Polygon2D.new()
    coat.polygon = PackedVector2Array([
        Vector2(-12, -48), Vector2(12, -48), Vector2(16, -12),
        Vector2(11, 0), Vector2(-11, 0), Vector2(-16, -12)
    ])
    coat.color = Color(0.12, 0.15, 0.16)
    visual.add_child(coat)

    var head := Polygon2D.new()
    head.polygon = PackedVector2Array([
        Vector2(-9, -64), Vector2(9, -64), Vector2(11, -51),
        Vector2(6, -45), Vector2(-6, -45), Vector2(-11, -52)
    ])
    head.color = Color(0.055, 0.065, 0.07)
    visual.add_child(head)

    var visor := Polygon2D.new()
    visor.polygon = PackedVector2Array([
        Vector2(-8, -58), Vector2(8, -58), Vector2(8, -54), Vector2(-8, -54)
    ])
    visor.color = Color(0.58, 0.20, 0.13)
    visual.add_child(visor)

    for side in [-1.0, 1.0]:
        var leg := Polygon2D.new()
        leg.polygon = PackedVector2Array([
            Vector2(-4, -2), Vector2(4, -2), Vector2(5, 17), Vector2(-4, 17)
        ])
        leg.position.x = side * 6.0
        leg.color = Color(0.07, 0.085, 0.09)
        visual.add_child(leg)

func _physics_process(delta: float) -> void:
    if caught:
        velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
        _apply_gravity(delta)
        move_and_slide()
        return

    if not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player") as CharacterBody2D

    if state == "patrol":
        _patrol()
        if _can_see_player():
            state = "chase"
            alert_label.visible = true
            sight_line.default_color = Color(0.95, 0.12, 0.08, 0.65)
    elif state == "chase":
        _chase_player()

    _apply_gravity(delta)
    move_and_slide()
    _update_facing_visual()

    if state == "chase" and is_instance_valid(player):
        if global_position.distance_to(player.global_position) <= CATCH_DISTANCE:
            _catch_player()

func _patrol() -> void:
    velocity.x = facing * PATROL_SPEED
    if global_position.x <= patrol_left:
        facing = 1.0
    elif global_position.x >= patrol_right:
        facing = -1.0

func _chase_player() -> void:
    if not is_instance_valid(player):
        state = "patrol"
        return
    var dx := player.global_position.x - global_position.x
    if absf(dx) > 5.0:
        facing = signf(dx)
    velocity.x = facing * CHASE_SPEED

func _can_see_player() -> bool:
    if not is_instance_valid(player):
        return false
    var to_player := player.global_position - global_position
    if absf(to_player.x) > DETECTION_RANGE or absf(to_player.y) > 125.0:
        return false
    if to_player.x * facing < 0.0:
        return false

    var origin := global_position + Vector2(0, -37)
    var target := player.global_position + Vector2(0, -27)
    var query := PhysicsRayQueryParameters2D.create(origin, target)
    query.collision_mask = 1
    query.exclude = [get_rid()]
    var hit := get_world_2d().direct_space_state.intersect_ray(query)
    return not hit.is_empty() and hit.get("collider") == player

func _apply_gravity(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    elif velocity.y > 0.0:
        velocity.y = 0.0

func _update_facing_visual() -> void:
    visual.scale.x = facing
    sight_line.points = PackedVector2Array([
        Vector2(0, -36),
        Vector2(facing * DETECTION_RANGE, -36)
    ])

func _catch_player() -> void:
    if caught:
        return
    caught = true
    alert_label.text = "CAUGHT  /  PRESS R TO RETRY"
    alert_label.visible = true
    velocity = Vector2.ZERO
    await get_tree().create_timer(1.35).timeout
    if is_inside_tree():
        get_tree().reload_current_scene()
