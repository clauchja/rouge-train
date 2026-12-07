class_name EnemyData
extends Resource
## Data asset describing an enemy archetype.

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export_range(1, 999, 1) var max_health: int = 20
@export_range(0, 99, 1) var attack_damage: int = 5
@export var visual_color: Color = Color(0.62, 0.28, 0.24, 1)
@export var intent_ids: Array[StringName] = []
