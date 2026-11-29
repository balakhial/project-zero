extends RefCounted
class_name ChapterCatalog

const CHAPTERS: Dictionary = {
	"chapter_01": preload("res://resources/chapters/chapter_01.tres")
}

static func get_definition(target_chapter_id: String) -> ChapterDefinition:
	var definition: Variant = CHAPTERS.get(target_chapter_id)
	if definition is ChapterDefinition:
		return definition
	return null

static func get_chapter_ids() -> Array[String]:
	var chapter_ids: Array[String] = []
	for chapter_id in CHAPTERS.keys():
		chapter_ids.append(str(chapter_id))
	chapter_ids.sort()
	return chapter_ids

static func has_chapter(target_chapter_id: String) -> bool:
	return CHAPTERS.has(target_chapter_id)


static func validate_next_chapter(definition: ChapterDefinition) -> String:
	if definition == null:
		return "Chapter definition is missing."
	if definition.next_chapter_id.is_empty():
		return ""
	if not has_chapter(definition.next_chapter_id):
		return "Next chapter '%s' is not registered in ChapterCatalog." % definition.next_chapter_id
	if definition.next_chapter_id == definition.chapter_id:
		return "A chapter cannot transition to itself."
	return ""
