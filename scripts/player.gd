extends CharacterBody2D

const SPEED := 245.0
const CROUCH_SPEED := 125.0
const JUMP_VELOCITY := -410.0
const PUSH_IMPULSE := 24.0
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.13

const PLAYER_VISUAL_SCRIPT = preload("res://scripts/player_visuals.gd")
const PLAYER_MOTION_MODEL_SCRIPT = preload("res://scripts/player_motion_model.gd")
const PLAYER_VERTICAL_MOTION_MODEL_SCRIPT = preload("res://scripts/player_vertical_motion_model.gd")
const PLAYER_IMPACT_MODEL_SCRIPT = preload("res://scripts/player_impact_model.gd")
const PLAYER_CAMERA_RIG_SCRIPT = preload("res://scripts/player_camera_rig.gd")

var visuals: Node2D
var motion_model: PlayerMotionModel
var vertical_motion_model: PlayerVerticalMotionModel
var impact_model: PlayerImpactModel
var camera_rig: PlayerCameraRig
var _landing_response := Vector2(0.16, 1.0)
var body_collision: CollisionShape2D
var body_capsule: CapsuleShape2D
var is_crouching := false
var is_hidden := false
var cinematic_lock := false
var active_hide_spot: Node2D
var _footstep_timer := 0.0
var _is_pushing := false
var _just_landed := false
var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _is_mantling := false
var _mantle_elapsed := 0.0
var _mantle_duration := 0.30
var _mantle_start := Vector2.ZERO
var _mantle_target := Vector2.ZERO
var interaction_prompt: Label
var _current_interactable: Interactable
var camera_bounds := Rect2(0.0, 0.0, 2600.0, 720.0)

func _ready() -> void:
	add_to_group("player")
	collision_mask = 3
	motion_model = PLAYER_MOTION_MODEL_SCRIPT.new() as PlayerMotionModel
	vertical_motion_model = PLAYER_VERTICAL_MOTION_MODEL_SCRIPT.new() as PlayerVerticalMotionModel
	impact_model = PLAYER_IMPACT_MODEL_SCRIPT.new() as PlayerImpactModel

	body_collision = CollisionShape2D.new()
	body_capsule = CapsuleShape2D.new()
	body_capsule.radius = 13.0
	body_capsule.height = 48.0
	body_collision.shape = body_capsule
	body_collision.position = Vector2(0, -24)
	add_child(body_collision)

	visuals = Node2D.new()
	visuals.name = "CharacterVisuals"
	visuals.set_script(PLAYER_VISUAL_SCRIPT)
	add_child(visuals)

	var camera := Camera2D.new()
	camera.name = "PlayerCameraRig"
	camera.set_script(PLAYER_CAMERA_RIG_SCRIPT)
	add_child(camera)
	camera_rig = camera as PlayerCameraRig
	camera_rig.configure(self, camera_bounds)
	var ui_layer := CanvasLayer.new()
	ui_layer.name = "PlayerHUD"
	add_child(ui_layer)

	interaction_prompt = Label.new()
	interaction_prompt.position = Vector2(28, 132)
	interaction_prompt.add_theme_font_size_override("font_size", 12)
	interaction_prompt.add_theme_color_override("font_color", Color(0.72, 0.82, 0.76, 0.95))
	interaction_prompt.visible = false
	ui_layer.add_child(interaction_prompt)

func _physics_process(delta: float) -> void:
	if _is_mantling:
		if not GameManager.is_run_active() or cinematic_lock:
			_cancel_mantle()
			return
		_process_mantle(delta)
		return

	if not GameManager.is_run_active():
		velocity.x = 0.0
		_apply_gravity(delta)
		move_and_slide()
		return

	if cinematic_lock:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if is_hidden:
		velocity = Vector2.ZERO
		interaction_prompt.text = "E  /  LEAVE HIDING PLACE"
		interaction_prompt.visible = true
		if Input.is_action_just_pressed("interact"):
			_leave_hide_spot()
		return

	if is_on_floor():
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	_update_interaction_prompt()
	if Input.is_action_just_pressed("interact") and _interact_with_nearest():
		return

	var direction := Input.get_axis("move_left", "move_right")
	_update_crouch()

	var current_speed := CROUCH_SPEED if is_crouching else SPEED
	velocity.x = motion_model.resolve_horizontal_velocity(
		velocity.x,
		direction,
		current_speed,
		delta,
		is_on_floor()
	)

	_apply_gravity(delta)

	if _jump_buffer_timer > 0.0 and not is_crouching:
		if Input.is_action_just_pressed("jump") and _try_start_mantle(direction):
			_jump_buffer_timer = 0.0
			return
		if is_on_floor() or _coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			_jump_buffer_timer = 0.0
			_coyote_timer = 0.0

	var was_on_floor := is_on_floor()
	var landing_impact_speed := maxf(velocity.y, 0.0)
	move_and_slide()
	_is_pushing = _push_rigid_bodies(direction)
	_just_landed = not was_on_floor and is_on_floor()
	if _just_landed:
		_landing_response = impact_model.evaluate_landing(landing_impact_speed)
		camera_rig.add_trauma(inverse_lerp(80.0, 650.0, landing_impact_speed) * 0.22)
	_emit_footstep_noise(delta)

func _try_start_mantle(direction: float) -> bool:
	var facing := signf(direction)
	if is_zero_approx(facing):
		facing = signf(visuals.scale.x)
	if is_zero_approx(facing):
		facing = 1.0

	var ray_origin := global_position + Vector2(facing * 27.0, -145.0)
	var ray_end := global_position + Vector2(facing * 27.0, 5.0)
	var ray_query := PhysicsRayQueryParameters2D.create(ray_origin, ray_end, collision_mask, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(ray_query)
	if hit.is_empty() or hit.normal.y > -0.65:
		return false

	var ledge_position: Vector2 = hit["position"]
	var ledge_height: float = global_position.y - ledge_position.y
	if ledge_height < 20.0 or ledge_height > 132.0:
		return false

	if not _has_ledge_face(ledge_position, facing):
		return false

	var target_position := Vector2(ledge_position.x - facing * 18.0, ledge_position.y - 2.0)
	var clearance := PhysicsShapeQueryParameters2D.new()
	clearance.shape = body_capsule
	clearance.transform = Transform2D(0.0, target_position + Vector2(0.0, -24.0))
	clearance.collision_mask = collision_mask
	clearance.exclude = [get_rid()]
	clearance.collide_with_bodies = true
	clearance.collide_with_areas = false
	if not get_world_2d().direct_space_state.intersect_shape(clearance, 1).is_empty():
		return false

	_is_mantling = true
	_mantle_elapsed = 0.0
	_mantle_start = global_position
	_mantle_target = target_position
	velocity = Vector2.ZERO
	body_collision.set_deferred("disabled", true)
	return true

func _has_ledge_face(ledge_position: Vector2, facing: float) -> bool:
	var wall_y := ledge_position.y + 10.0
	var ray_start := Vector2(global_position.x - facing * 3.0, wall_y)
	var ray_end := Vector2(global_position.x + facing * 38.0, wall_y)
	var query := PhysicsRayQueryParameters2D.create(ray_start, ray_end, collision_mask, [get_rid()])
	query.collide_with_areas = false
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var wall_normal: Vector2 = hit["normal"]
	return wall_normal.x * facing < -0.5

func _cancel_mantle() -> void:
	_is_mantling = false
	_mantle_elapsed = 0.0
	global_position = _mantle_start
	velocity = Vector2.ZERO
	if is_instance_valid(body_collision):
		body_collision.set_deferred("disabled", false)

func _process_mantle(delta: float) -> void:
	_mantle_elapsed = minf(_mantle_elapsed + delta, _mantle_duration)
	var progress := _mantle_elapsed / _mantle_duration
	var eased := progress * progress * (3.0 - 2.0 * progress)
	global_position = _mantle_start.lerp(_mantle_target, eased)
	velocity = Vector2.ZERO
	if _mantle_elapsed >= _mantle_duration:
		_is_mantling = false
		global_position = _mantle_target
		body_collision.set_deferred("disabled", false)
		_just_landed = true

func _emit_footstep_noise(delta: float) -> void:
	_footstep_timer = maxf(_footstep_timer - delta, 0.0)
	if not is_on_floor() or absf(velocity.x) < 35.0 or _footstep_timer > 0.0:
		return

	var loudness := 135.0 if is_crouching else 285.0
	_footstep_timer = 0.68 if is_crouching else 0.46
	GameManager.report_noise(global_position, loudness)

func _find_nearest_interactable() -> Node:
	var nearest: Node
	var nearest_distance := INF

	for node in get_tree().get_nodes_in_group("interactable"):
		if not is_instance_valid(node) or not node is Interactable:
			continue
		var interactable := node as Interactable
		if not interactable.can_interact(self):
			continue

		var distance := global_position.distance_to(interactable.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = interactable

	return nearest

func _update_interaction_prompt() -> void:
	_current_interactable = _find_nearest_interactable()
	if is_instance_valid(_current_interactable):
		interaction_prompt.text = _current_interactable.get_interaction_prompt(self)
		interaction_prompt.visible = not interaction_prompt.text.is_empty()
	else:
		interaction_prompt.visible = false

func _interact_with_nearest() -> bool:
	var target := _find_nearest_interactable()
	if not is_instance_valid(target):
		return false
	target.interact(self)
	return true

func _leave_hide_spot() -> void:
	if is_instance_valid(active_hide_spot):
		active_hide_spot.call("release_player", self)
	else:
		set_hidden_state(false, null)

func set_hidden_state(hidden: bool, spot: Node2D = null) -> void:
	is_hidden = hidden
	active_hide_spot = spot
	visuals.visible = not hidden
	if hidden:
		is_crouching = false
		velocity = Vector2.ZERO
	else:
		body_capsule.height = 48.0
		body_collision.position.y = -24.0
		visuals.scale.y = 1.0

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = vertical_motion_model.resolve_vertical_velocity(
			velocity.y,
			get_gravity().y,
			delta,
			Input.is_action_pressed("jump")
		)
	elif velocity.y > 0.0:
		velocity.y = 0.0

func _update_crouch() -> void:
	var wants_crouch := Input.is_action_pressed("crouch") and is_on_floor()
	if is_crouching and not wants_crouch and not _has_standing_clearance():
		wants_crouch = true
	if is_crouching == wants_crouch:
		return
	is_crouching = wants_crouch
	body_capsule.height = 32.0 if is_crouching else 48.0
	body_collision.position.y = -16.0 if is_crouching else -24.0

func _has_standing_clearance() -> bool:
	var space_state := get_world_2d().direct_space_state
	var ray_offsets: Array[float] = [-8.0, 0.0, 8.0]
	for offset in ray_offsets:
		var ray_start := global_position + Vector2(offset, -31.0)
		var ray_end := global_position + Vector2(offset, -50.0)
		var query := PhysicsRayQueryParameters2D.create(ray_start, ray_end, collision_mask, [get_rid()])
		query.collide_with_areas = false
		if not space_state.intersect_ray(query).is_empty():
			return false
	return true

func _push_rigid_bodies(direction: float) -> bool:
	if is_zero_approx(direction):
		return false

	var pushed := false
	for index in get_slide_collision_count():
		var collision := get_slide_collision(index)
		var body := collision.get_collider()
		if body is RigidBody2D and body.is_in_group("pushable"):
			var normal := collision.get_normal()
			if absf(normal.x) > 0.5 and normal.x * direction < 0.0:
				body.sleeping = false
				body.apply_central_impulse(Vector2(direction * PUSH_IMPULSE, -1.5))
				pushed = true
	return pushed

func _process(delta: float) -> void:
	if absf(velocity.x) > 1.0:
		visuals.scale.x = signf(velocity.x)
	visuals.call("update_pose", delta, velocity.x, velocity.y, is_on_floor(), is_crouching, _is_pushing, _just_landed, _is_mantling, _landing_response.x, _landing_response.y)
	_just_landed = false
