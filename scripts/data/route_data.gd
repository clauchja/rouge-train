class_name RouteData
extends Resource
## Data asset describing a route and its encounter content.

@export var id: StringName
@export var display_name: String = ""
@export var difficulty: StringName = &"medium"
@export var enemy_focus: String = ""
@export_multiline var description: String = ""
@export var encounter_enemy_ids: Array[StringName] = []
@export var visual_color: Color = Color(0.4, 0.55, 0.7, 1)
