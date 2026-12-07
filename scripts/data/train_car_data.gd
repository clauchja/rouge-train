class_name TrainCarData
extends Resource
## Data asset describing a train car. Keep runtime behavior in separate systems.

@export var id: StringName
@export var display_name: String = ""
@export var category: StringName
@export_multiline var description: String = ""
@export var visual_color: Color = Color.WHITE
@export var ability_ids: Array[StringName] = []
