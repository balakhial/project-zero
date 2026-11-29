extends Resource
class_name ChapterDefinition

@export var chapter_id: String = "chapter_01"
@export var chapter_title: String = "CHAPTER 01"
@export var chapter_subtitle: String = "THE SILENT STATION"
@export var next_chapter_id: String = ""
@export_multiline var objective: String = "OBJECTIVE  /  Open the shutter and reach the exit\nCROUCH to stay quiet  |  E at cabinets to hide"
@export var objectives: Array[ObjectiveDefinition] = []
@export var world_size: Vector2 = Vector2(2600.0, 720.0)
@export var floor_y: float = 690.0
@export var spawn_position: Vector2 = Vector2(120.0, 620.0)
@export var exit_position: Vector2 = Vector2(2500.0, 640.0)
@export var save_bounds: Rect2 = Rect2(0.0, 0.0, 2600.0, 720.0)
@export var camera_bounds: Rect2 = Rect2(0.0, 0.0, 2600.0, 720.0)
@export_group("Gameplay Layout")
@export var crate_position: Vector2 = Vector2(470.0, 634.0)
@export var gate_position: Vector2 = Vector2(1150.0, 660.0)
@export var pressure_plate_position: Vector2 = Vector2(760.0, 650.0)
@export var checkpoint_position: Vector2 = Vector2(1320.0, 660.0)
@export var lever_position: Vector2 = Vector2(1240.0, 660.0)
@export var generator_panel_position: Vector2 = Vector2(1030.0, 660.0)
@export var circuit_breaker_position: Vector2 = Vector2(870.0, 660.0)
@export var power_lamp_positions: Array[Vector2] = [Vector2(380.0, 145.0), Vector2(900.0, 145.0), Vector2(1450.0, 145.0), Vector2(2030.0, 145.0)]
@export var power_alarm_position: Vector2 = Vector2(1150.0, 610.0)
@export var security_camera_positions: Array[Vector2] = [Vector2(1450.0, 300.0), Vector2(2050.0, 300.0)]
@export var enemy_position: Vector2 = Vector2(1710.0, 620.0)
@export var hide_spot_positions: Array[Vector2] = [Vector2(1410.0, 660.0), Vector2(1990.0, 660.0)]
@export var cinematic_trigger_position: Vector2 = Vector2(1530.0, 640.0)
@export var cinematic_focus_position: Vector2 = Vector2(1740.0, 555.0)
@export var cinematic_caption: String = "A SHADOW MOVES BEYOND THE LIGHT"
@export var cinematic_camera_zoom: Vector2 = Vector2(1.12, 1.12)
@export var cinematic_pan_duration: float = 0.8
@export var cinematic_hold_duration: float = 1.2
@export var cinematic_trigger_radius: float = 76.0
@export var cinematic_once_flag: String = "chapter_01_first_reveal_seen"
@export_range(0.0, 1200.0, 10.0) var cinematic_reveal_noise: float = 520.0

@export_group("Chapter Assembly")
@export var builder_script: Script = preload("res://scripts/level_builder.gd")

func validate_definition() -> PackedStringArray:
	var errors := PackedStringArray()
	if chapter_id.strip_edges().is_empty():
		errors.append("Chapter ID cannot be empty.")
	if chapter_title.strip_edges().is_empty():
		errors.append("Chapter title cannot be empty.")
	if world_size.x <= 0.0 or world_size.y <= 0.0:
		errors.append("World size must be positive.")
	if save_bounds.size.x <= 0.0 or save_bounds.size.y <= 0.0:
		errors.append("Save bounds must have a positive size.")
	if camera_bounds.size.x <= 0.0 or camera_bounds.size.y <= 0.0:
		errors.append("Camera bounds must have a positive size.")
	if not save_bounds.has_point(spawn_position):
		errors.append("Spawn position must be inside save bounds.")
	if not Rect2(Vector2.ZERO, world_size).has_point(exit_position):
		errors.append("Exit position must be inside world bounds.")
	if builder_script == null:
		errors.append("A chapter builder script must be assigned.")
	if next_chapter_id == chapter_id:
		errors.append("A chapter cannot point to itself as its next chapter.")

	var objective_ids: Dictionary = {}
	for objective_definition in objectives:
		if not is_instance_valid(objective_definition):
			errors.append("Chapter contains an empty objective definition.")
			continue
		for objective_error in objective_definition.validate_definition():
			errors.append("Objective '%s': %s" % [objective_definition.objective_id, objective_error])
		if objective_ids.has(objective_definition.objective_id):
			errors.append("Duplicate objective ID '%s'." % objective_definition.objective_id)
		objective_ids[objective_definition.objective_id] = true
	return errors
