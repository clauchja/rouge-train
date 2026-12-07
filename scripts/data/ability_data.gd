class_name AbilityData
extends Resource
## Data asset describing an ability independently from its presentation.

enum Effect { DAMAGE_ENEMY, GAIN_ARMOR, RESTORE_HEALTH, GENERATE_STEAM, SELF_DAMAGE, OVERPRESSURE }

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var effect: Effect = Effect.DAMAGE_ENEMY
@export_range(0, 99, 1) var value: int = 0
@export_range(0, 99, 1) var secondary_value: int = 0
@export_range(0, 6, 1) var steam_cost: int = 0
@export_range(1, 10, 1) var uses_per_turn: int = 1
