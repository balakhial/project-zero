extends Resource
class_name ChapterDefinition

@export var chapter_id: String = "chapter_01"
@export var chapter_title: String = "CHAPTER 01"
@export var chapter_subtitle: String = "THE SILENT STATION"
@export var next_chapter_id: String = ""
@export_multiline var objective: String = "OBJECTIVE  /  Open the shutter and reach the exit\nCROUCH to stay quiet  |  E at cabinets to hide"
@export var world_size: Vector2 = Vector2(2600.0, 720.0)
@export var floor_y: float = 690.0
@export var spawn_position: Vector2 = Vector2(120.0, 620.0)
@export var exit_position: Vector2 = Vector2(2500.0, 640.0)
@export var save_bounds: Rect2 = Rect2(0.0, 0.0, 2600.0, 720.0)
@export var camera_bounds: Rect2 = Rect2(0.0, 0.0, 2600.0, 720.0)
