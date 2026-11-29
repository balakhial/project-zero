extends Node

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const CHAPTER: ChapterDefinition = preload("res://resources/chapters/chapter_01.tres")
const CHAPTER_CATALOG_SCRIPT = preload("res://scripts/chapter_catalog.gd")
const GUARD_STATE_MACHINE_SCRIPT = preload("res://scripts/guard_state_machine.gd")
const GUARD_MOVEMENT_COMPONENT_SCRIPT = preload("res://scripts/guard_movement_component.gd")
const GUARD_ALERT_PRESENTER_SCRIPT = preload("res://scripts/guard_alert_presenter.gd")
const PLAYER_MOTION_MODEL_SCRIPT = preload("res://scripts/player_motion_model.gd")
const PLAYER_VERTICAL_MOTION_MODEL_SCRIPT = preload("res://scripts/player_vertical_motion_model.gd")
const PLAYER_IMPACT_MODEL_SCRIPT = preload("res://scripts/player_impact_model.gd")
const PLAYER_CAMERA_RIG_SCRIPT = preload("res://scripts/player_camera_rig.gd")
const INTERACTION_SENSOR_SCRIPT = preload("res://scripts/interaction_sensor.gd")

const WATCHDOG_SECONDS := 45.0

var _failed := false
var _finished := false

func _ready() -> void:
	call_deferred("_run")
	_watchdog()

func _run() -> void:
	var required_autoloads := {
		"EventBus": "*res://scripts/event_bus.gd",
		"SaveService": "*res://scripts/save_service.gd",
		"GameManager": "*res://scripts/game_manager.gd"
	}
	for autoload_name in required_autoloads:
		var setting_path := "autoload/" + autoload_name
		_expect(ProjectSettings.has_setting(setting_path), "Autoload configuration must register %s in project.godot" % autoload_name)
		_expect(
			str(ProjectSettings.get_setting(setting_path, "")) == str(required_autoloads[autoload_name]),
			"Autoload %s must resolve to its canonical script path" % autoload_name
		)
		_expect(
			ResourceLoader.exists(str(required_autoloads[autoload_name]).trim_prefix("*")),
			"Autoload %s script resource must exist" % autoload_name
		)
	_expect(CHAPTER_CATALOG_SCRIPT.has_chapter("chapter_01"), "Chapter catalog must register Chapter 01")
	_expect(CHAPTER_CATALOG_SCRIPT.get_definition("chapter_01") == CHAPTER, "Catalog must return the Chapter 01 resource")
	_expect(CHAPTER_CATALOG_SCRIPT.get_definition("missing_chapter") == null, "Catalog must reject unknown chapter IDs")
	_expect(CHAPTER.validate_definition().is_empty(), "Chapter 01 definition must pass validation")
	_expect(CHAPTER_CATALOG_SCRIPT.validate_next_chapter(CHAPTER).is_empty(), "Chapter 01 must have a valid next-chapter reference")
	var invalid_next := CHAPTER.duplicate() as ChapterDefinition
	invalid_next.next_chapter_id = "missing_chapter"
	_expect(not CHAPTER_CATALOG_SCRIPT.validate_next_chapter(invalid_next).is_empty(), "Catalog must reject unregistered next chapters")
	var invalid_layout := CHAPTER.duplicate() as ChapterDefinition
	invalid_layout.crate_position = Vector2(CHAPTER.world_size.x + 10.0, CHAPTER.floor_y)
	_expect(not invalid_layout.validate_definition().is_empty(), "Chapter validation must reject gameplay objects outside world bounds")
	var invalid_camera_bounds := CHAPTER.duplicate() as ChapterDefinition
	invalid_camera_bounds.camera_bounds = Rect2(-10.0, 0.0, 200.0, 200.0)
	_expect(not invalid_camera_bounds.validate_definition().is_empty(), "Chapter validation must reject camera bounds outside world bounds")
	_expect(CHAPTER.builder_script != null, "Chapter 01 must declare its builder script")
	_expect(CHAPTER.objectives.size() == 3, "Chapter 01 must declare three data-driven objectives")
	for objective in CHAPTER.objectives:
		_expect(is_instance_valid(objective), "Every chapter objective resource must load")
		if is_instance_valid(objective):
			_expect(objective.validate_definition().is_empty(), "Every chapter objective must pass validation")
	_expect(is_instance_valid(SaveService), "SaveService autoload must be registered")
	_expect(SaveService.has_method("load_chapter_progress") and SaveService.has_method("save_chapter_progress"), "SaveService must expose chapter-scoped load and save contracts")
	_expect(is_instance_valid(EventBus), "EventBus autoload must be registered")
	_expect(EventBus.has_signal("noise_emitted") and EventBus.has_signal("security_alert"), "EventBus must expose shared gameplay event contracts")
	_expect(EventBus.has_method("publish_noise") and EventBus.has_method("publish_security_alert"), "EventBus must expose validated publisher methods")
	_expect(load("res://scripts/save_service.gd") != null, "Dedicated persistence service script must be available")
	_expect(load("res://scripts/interactable.gd") != null, "Shared Interactable contract must be available")
	_expect(load("res://scripts/objective_tracker.gd") != null, "Reusable ObjectiveTracker must be available")
	_expect(load("res://scripts/chapter_lifecycle.gd") != null, "ChapterLifecycle service must be available")
	_expect(load("res://scripts/perception_component.gd") != null, "Reusable PerceptionComponent script must be available")
	_expect(load("res://scripts/guard_state_machine.gd") != null, "Reusable GuardStateMachine script must be available")
	_expect(load("res://scripts/guard_movement_component.gd") != null, "Reusable GuardMovementComponent script must be available")
	_expect(load("res://scripts/guard_alert_presenter.gd") != null, "Reusable GuardAlertPresenter script must be available")
	_expect(load("res://scripts/player_motion_model.gd") != null, "Reusable PlayerMotionModel script must be available")
	_expect(load("res://scripts/player_vertical_motion_model.gd") != null, "Reusable PlayerVerticalMotionModel script must be available")
	_expect(load("res://scripts/player_impact_model.gd") != null, "Reusable PlayerImpactModel script must be available")
	_expect(load("res://scripts/player_camera_rig.gd") != null, "Reusable PlayerCameraRig script must be available")
	_expect(load("res://scripts/cinematic_director.gd") != null, "Reusable CinematicDirector script must be available")
	_expect(load("res://scripts/station_depth_layer.gd") != null, "Reusable StationDepthLayer script must be available")
	_expect(load("res://scripts/interaction_sensor.gd") != null, "Reusable InteractionSensor script must be available")
	var sensor_actor := Node2D.new()
	add_child(sensor_actor)
	var sensor := INTERACTION_SENSOR_SCRIPT.new() as InteractionSensor
	sensor_actor.add_child(sensor)
	sensor.configure(sensor_actor, 96.0)
	_expect(sensor.get_nearest_interactable(true) == null, "InteractionSensor must safely return no target when no interactable is in range")
	_expect(sensor.interaction_radius == 96.0, "InteractionSensor must preserve its configured interaction radius")
	var range_target := Node2D.new()
	range_target.set_script(load("res://tests/fixtures/range_test_interactable.gd"))
	range_target.position = Vector2(32.0, 0.0)
	sensor_actor.add_child(range_target)
	_expect(sensor.get_nearest_interactable(true) == range_target, "InteractionSensor must select a valid target inside its configured radius")
	_expect(sensor.get_interaction_prompt() == "TEST INTERACT", "InteractionSensor must resolve the selected target prompt")
	range_target.position = Vector2(120.0, 0.0)
	_expect(sensor.get_nearest_interactable(true) == null, "InteractionSensor must reject targets outside its configured radius")
	range_target.queue_free()
	sensor_actor.queue_free()
	var state_machine := GUARD_STATE_MACHINE_SCRIPT.new() as GuardStateMachine
	_expect(state_machine.current_state == GuardStateMachine.PATROL, "GuardStateMachine must initialize in patrol state")
	_expect(state_machine.transition_to(GuardStateMachine.INVESTIGATE), "GuardStateMachine must allow patrol-to-investigate")
	_expect(state_machine.transition_to(GuardStateMachine.CHASE), "GuardStateMachine must allow investigate-to-chase")
	_expect(not state_machine.can_transition_to(GuardStateMachine.INVESTIGATE), "GuardStateMachine must reject chase-to-investigate")
	_expect(state_machine.current_state == GuardStateMachine.CHASE, "Rejected transition queries must preserve the current guard state")
	_expect(state_machine.transition_to(GuardStateMachine.PATROL), "GuardStateMachine must allow chase-to-patrol")
	state_machine.free()
	var movement_test_actor := CharacterBody2D.new()
	var movement_test := GUARD_MOVEMENT_COMPONENT_SCRIPT.new() as GuardMovementComponent
	movement_test.configure(movement_test_actor, 100.0, 200.0, -1.0)
	movement_test_actor.global_position = Vector2(150.0, 0.0)
	movement_test.patrol(72.0)
	_expect(is_equal_approx(movement_test_actor.velocity.x, -72.0), "Guard movement must apply patrol speed in its facing direction")
	movement_test_actor.global_position.x = 99.0
	movement_test.patrol(72.0)
	_expect(movement_test.facing == 1.0, "Guard movement must turn at the left patrol boundary")
	_expect(movement_test.move_toward_x(180.0, 95.0, 18.0) == false, "Guard movement must continue toward a distant investigation point")
	_expect(is_equal_approx(movement_test_actor.velocity.x, 95.0), "Investigation movement must apply its configured speed")
	_expect(movement_test.move_toward_x(105.0, 95.0, 18.0), "Guard movement must report arrival inside its stop radius")
	var movement_test_target := Node2D.new()
	movement_test_target.position = Vector2(250.0, 0.0)
	_expect(movement_test.chase_target(movement_test_target, 178.0), "Guard movement must accept a valid chase target")
	_expect(is_equal_approx(movement_test_actor.velocity.x, 178.0), "Chase movement must apply its configured speed")
	movement_test_actor.velocity.y = 10.0
	movement_test.apply_gravity(0.5, 980.0)
	_expect(is_equal_approx(movement_test_actor.velocity.y, 500.0), "Guard movement must integrate gravity for airborne actors")
	movement_test.stop_horizontal()
	_expect(is_zero_approx(movement_test_actor.velocity.x), "Guard movement must expose a horizontal stop operation")
	movement_test.free()
	movement_test_actor.free()
	movement_test_target.free()

	var player_motion := PLAYER_MOTION_MODEL_SCRIPT.new() as PlayerMotionModel
	var initial_acceleration := player_motion.resolve_horizontal_velocity(0.0, 1.0, 245.0, 1.0 / 60.0, true)
	_expect(initial_acceleration > 0.0 and initial_acceleration < 245.0, "Ground movement must accelerate instead of instantly reaching top speed")
	var accelerated_velocity := initial_acceleration
	for _frame in range(30):
		accelerated_velocity = player_motion.resolve_horizontal_velocity(accelerated_velocity, 1.0, 245.0, 1.0 / 60.0, true)
	_expect(is_equal_approx(accelerated_velocity, 245.0), "Ground movement must reach its configured maximum speed")
	var braking_velocity := player_motion.resolve_horizontal_velocity(200.0, -1.0, 245.0, 0.05, true)
	_expect(braking_velocity > -245.0 and braking_velocity < 200.0, "Ground direction reversal must brake before accelerating in the opposite direction")
	var friction_velocity := player_motion.resolve_horizontal_velocity(100.0, 0.0, 245.0, 0.05, true)
	_expect(friction_velocity > 0.0 and friction_velocity < 100.0, "Ground movement must decelerate smoothly after input release")
	var airborne_velocity := player_motion.resolve_horizontal_velocity(0.0, 1.0, 245.0, 1.0 / 60.0, false)
	_expect(airborne_velocity < initial_acceleration, "Air control must be weaker than grounded acceleration")
	_expect(is_equal_approx(player_motion.resolve_horizontal_velocity(80.0, 1.0, 245.0, 0.0, true), 80.0), "Zero-delta motion updates must preserve velocity")

	var vertical_motion := PLAYER_VERTICAL_MOTION_MODEL_SCRIPT.new() as PlayerVerticalMotionModel
	var held_jump_velocity := vertical_motion.resolve_vertical_velocity(-300.0, 980.0, 1.0 / 60.0, true)
	var released_jump_velocity := vertical_motion.resolve_vertical_velocity(-300.0, 980.0, 1.0 / 60.0, false)
	_expect(released_jump_velocity > held_jump_velocity, "Releasing jump must shorten the ascent")
	var falling_velocity := vertical_motion.resolve_vertical_velocity(200.0, 980.0, 1.0 / 60.0, true)
	var normal_gravity_velocity := 200.0 + 980.0 / 60.0
	_expect(falling_velocity > normal_gravity_velocity, "Falling gravity must be stronger than neutral gravity")
	_expect(is_equal_approx(vertical_motion.resolve_vertical_velocity(890.0, 980.0, 0.1, true), PlayerVerticalMotionModel.MAX_FALL_SPEED), "Fall speed must respect its terminal-velocity cap")
	_expect(is_equal_approx(vertical_motion.resolve_vertical_velocity(-200.0, 980.0, 0.0, false), -200.0), "Zero-delta vertical updates must preserve velocity")

	var impact_model := PLAYER_IMPACT_MODEL_SCRIPT.new() as PlayerImpactModel
	var soft_landing := impact_model.evaluate_landing(80.0)
	var hard_landing := impact_model.evaluate_landing(620.0)
	_expect(soft_landing.x < hard_landing.x, "Hard landings must use a longer recovery duration than soft landings")
	_expect(soft_landing.y < hard_landing.y, "Hard landings must produce stronger body compression than soft landings")
	_expect(is_equal_approx(impact_model.evaluate_landing(0.0).x, PlayerImpactModel.MIN_RECOVERY_DURATION), "Zero-impact landings must use the minimum recovery duration")
	_expect(is_equal_approx(impact_model.evaluate_landing(900.0).y, PlayerImpactModel.MAX_COMPRESSION), "Landing compression must clamp at the maximum response")
	_expect(impact_model.evaluate_landing(INF).x > 0.0, "Non-finite landing input must safely resolve to a bounded response")

	var visuals_test := Node2D.new()
	visuals_test.set_script(load("res://scripts/player_visuals.gd"))
	visuals_test.call("update_pose", 1.0 / 60.0, 120.0, 0.0, true, false, false, false)
	_expect(float(visuals_test.get("_motion_lean")) > 0.0, "Player pose must anticipate forward acceleration")
	visuals_test.call("update_pose", 1.0 / 60.0, 0.0, 0.0, true, false, false, false)
	_expect(float(visuals_test.get("_motion_lean")) < 0.0, "Player pose must counter-lean when braking to a stop")
	visuals_test.free()

	var duplicate_objectives := CHAPTER.duplicate() as ChapterDefinition
	var duplicate_objective_list: Array[ObjectiveDefinition] = CHAPTER.objectives.duplicate()
	duplicate_objective_list.append(CHAPTER.objectives[0])
	duplicate_objectives.objectives = duplicate_objective_list
	_expect(not duplicate_objectives.validate_definition().is_empty(), "Chapter validation must reject duplicate objective IDs")

	var main := MAIN_SCENE.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().physics_frame

	_expect(main.get("chapter_definition") == CHAPTER, "Main scene must load the chapter selected through the catalog")
	var lifecycle := main.get_node_or_null("ChapterLifecycle")
	_expect(is_instance_valid(lifecycle), "Main scene must own a dedicated ChapterLifecycle service")
	if is_instance_valid(lifecycle):
		_expect(lifecycle.get("current_definition") == CHAPTER, "ChapterLifecycle must own the active chapter definition")
		_expect(lifecycle.has_signal("chapter_loaded") and lifecycle.has_signal("chapter_unloaded") and lifecycle.has_signal("chapter_load_failed"), "ChapterLifecycle must expose chapter lifecycle signals")
		_expect(lifecycle.has_method("load_chapter") and lifecycle.has_method("unload_current_chapter"), "ChapterLifecycle must expose chapter load and unload operations")
	var builder := lifecycle.get_node_or_null("LevelBuilder") if is_instance_valid(lifecycle) else null
	_expect(is_instance_valid(builder), "Main scene must create LevelBuilder")
	_expect(main.get("level_builder") == builder, "Main must mirror the active builder supplied by ChapterLifecycle")
	if is_instance_valid(lifecycle):
		_expect(lifecycle.get("current_builder") == builder, "ChapterLifecycle must own the same active builder instance")
	if not is_instance_valid(builder):
		_finish()
		return

	var player := get_tree().get_first_node_in_group("player")
	var depth_layer := builder.get_node_or_null("StationDepthLayer")
	_expect(is_instance_valid(depth_layer) and depth_layer is Parallax2D, "Chapter must create its layered parallax station backdrop")
	if is_instance_valid(depth_layer):
		_expect(is_equal_approx(depth_layer.scroll_scale.x, 0.28), "Station backdrop must scroll at a slower parallax rate than gameplay")
		_expect(float(depth_layer.get("_world_width")) > CHAPTER.world_size.x, "Station backdrop must extend beyond camera bounds to prevent edge gaps")
	var guard := builder.get_node_or_null("StationGuard")
	var gate := builder.get_node_or_null("Gate")
	var generator := builder.get_node_or_null("GeneratorPanel")
	var breaker := builder.get_node_or_null("AuxiliaryCircuitBreaker")
	var objective_tracker := builder.get_node_or_null("ObjectiveTracker")

	_expect(is_instance_valid(player), "Chapter must create a player in the player group")
	if is_instance_valid(player):
		_expect(player.get("motion_model") is PlayerMotionModel, "Player must delegate horizontal locomotion to PlayerMotionModel")
		_expect(player.get("vertical_motion_model") is PlayerVerticalMotionModel, "Player must delegate jump and fall response to PlayerVerticalMotionModel")
		_expect(player.get("impact_model") is PlayerImpactModel, "Player must delegate landing response to PlayerImpactModel")
		var interaction_sensor := player.get_node_or_null("InteractionSensor")
		_expect(is_instance_valid(interaction_sensor) and interaction_sensor is InteractionSensor, "Player must delegate interaction discovery to a reusable InteractionSensor")
		_expect(is_instance_valid(interaction_sensor) and interaction_sensor.has_method("interact_with_nearest"), "InteractionSensor must expose a validated interaction operation")
		var camera_rig := player.get_node_or_null("PlayerCameraRig")
		_expect(is_instance_valid(camera_rig) and camera_rig is PlayerCameraRig, "Player must own a dedicated PlayerCameraRig")
		if is_instance_valid(camera_rig):
			_expect(camera_rig.is_current(), "PlayerCameraRig must become the active gameplay camera")
			_expect(camera_rig.get("target_actor") == player, "PlayerCameraRig must track its configured actor")
			_expect(camera_rig.has_method("add_trauma") and camera_rig.has_method("snap_to_target"), "PlayerCameraRig must expose bounded shake and snap controls")
			var cinematic_director := builder.get_node_or_null("CinematicDirector")
			_expect(is_instance_valid(cinematic_director) and cinematic_director.has_method("get_actor_camera"), "CinematicDirector must resolve the player's dedicated camera rig")
			if is_instance_valid(cinematic_director):
				_expect(cinematic_director.call("get_actor_camera", player) == camera_rig, "CinematicDirector must target the active PlayerCameraRig")
	_expect(is_instance_valid(guard), "Chapter must create the named StationGuard")
	_expect(is_instance_valid(guard) and guard.is_in_group("security_guard"), "StationGuard must join the security_guard group")
	_expect(is_instance_valid(gate), "Chapter must create the security gate")
	_expect(is_instance_valid(generator), "Chapter must create the generator panel")
	_expect(is_instance_valid(breaker), "Chapter must create the auxiliary circuit breaker")
	_expect(is_instance_valid(objective_tracker), "Chapter must create an independent ObjectiveTracker")
	if is_instance_valid(objective_tracker):
		_expect(objective_tracker.get("objective_definitions").size() == CHAPTER.objectives.size(), "ObjectiveTracker must receive the chapter objective resources")
		_expect(objective_tracker.call("is_objective_completed", "open_shutter") == bool(gate.get("is_open")), "Shutter objective must initialize from the live gate state")
	for interactable in get_tree().get_nodes_in_group("interactable"):
		_expect(interactable is Interactable, "Every registered interactable must implement the shared Interactable contract")
		_expect(interactable.has_method("can_interact") and interactable.has_method("get_interaction_prompt") and interactable.has_method("interact"), "Interactables must expose the complete interaction contract")

	if is_instance_valid(generator) and is_instance_valid(breaker):
		_expect(bool(breaker.get("supply_available")) == bool(generator.call("is_power_available")), "Auxiliary breaker must receive generator power state")

	var camera_count := 0
	for index in range(CHAPTER.security_camera_positions.size()):
		var camera_name := "SecurityCamera_%02d" % (index + 1)
		var camera := builder.get_node_or_null(camera_name)
		_expect(is_instance_valid(camera), "Chapter must create %s" % camera_name)
		if is_instance_valid(camera):
			camera_count += 1
			_expect(not _has_property(camera, &"guard"), "%s must not hold a direct guard dependency" % camera_name)
			if is_instance_valid(breaker):
				_expect(bool(camera.get("powered")) == bool(breaker.call("is_circuit_active")), "%s must inherit auxiliary-circuit power" % camera_name)

	_expect(camera_count == CHAPTER.security_camera_positions.size(), "All configured security cameras must be instantiated")
	if is_instance_valid(guard):
		var alert_presenter := guard.get_node_or_null("GuardAlertPresenter")
		_expect(is_instance_valid(alert_presenter) and alert_presenter is GuardAlertPresenter, "StationGuard must own a reusable GuardAlertPresenter")
		_expect(alert_presenter.has_method("show_detected") and alert_presenter.has_method("show_investigating") and alert_presenter.has_method("clear_alert") and alert_presenter.has_method("show_caught"), "GuardAlertPresenter must expose all alert presentation states")
		var guard_movement := guard.get_node_or_null("GuardMovementComponent")
		_expect(is_instance_valid(guard_movement) and guard_movement is GuardMovementComponent, "StationGuard must own a reusable GuardMovementComponent")
		_expect(guard.get("movement") == guard_movement, "StationGuard must delegate locomotion to its GuardMovementComponent")
		var guard_machine := guard.get_node_or_null("GuardStateMachine")
		_expect(is_instance_valid(guard_machine) and guard_machine is GuardStateMachine, "StationGuard must own a reusable GuardStateMachine")
		_expect(guard.get("state_machine") == guard_machine, "StationGuard must delegate state ownership to its GuardStateMachine")
		var perception := guard.get_node_or_null("PerceptionComponent")
		_expect(is_instance_valid(perception) and perception is PerceptionComponent, "StationGuard must own a reusable PerceptionComponent")
		_expect(perception.has_method("can_see_target") and perception.has_method("can_hear_position"), "PerceptionComponent must expose vision and hearing contracts")
		_expect(EventBus.security_alert.is_connected(Callable(guard, "on_security_alert")), "StationGuard must receive security-camera alerts through EventBus")
		_expect(EventBus.noise_emitted.is_connected(Callable(guard, "_on_noise_emitted")), "StationGuard must receive hearing events through EventBus")
	var audio_director := main.get_node_or_null("AudioDirector")
	_expect(is_instance_valid(audio_director) and EventBus.noise_emitted.is_connected(Callable(audio_director, "_on_noise_emitted")), "AudioDirector must receive world-noise events through EventBus")

	await lifecycle.unload_current_chapter()
	_expect(lifecycle.get("current_builder") == null and lifecycle.get("current_definition") == null, "Unloading a chapter must clear lifecycle ownership")
	_expect(main.get("level_builder") == null and main.get("chapter_definition") == null, "Main must clear mirrored chapter references after unload")
	_expect(lifecycle.get_child_count() == 0, "Unloading a chapter must dispose of its builder node")
	main.queue_free()
	await get_tree().process_frame
	_finish()

func _watchdog() -> void:
	await get_tree().create_timer(WATCHDOG_SECONDS).timeout
	if _finished:
		return
	push_error("PROJECT ZERO SMOKE TEST TIMED OUT after %.1f seconds" % WATCHDOG_SECONDS)
	get_tree().quit(1)

func _has_property(target: Object, property_name: StringName) -> bool:
	for property in target.get_property_list():
		if StringName(property.name) == property_name:
			return true
	return false

func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error("PROJECT ZERO SMOKE TEST: " + message)

func _finish() -> void:
	if _finished:
		return
	_finished = true
	if _failed:
		push_error("PROJECT ZERO SMOKE TEST FAILED")
		get_tree().quit(1)
	else:
		print("PROJECT ZERO SMOKE TEST PASSED")
		get_tree().quit(0)
