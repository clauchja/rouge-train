class_name EnemyIntentData
extends Resource
## An enemy action that is selected and shown before it resolves.

enum Effect { ATTACK, DRAIN_STEAM, REMOVE_ARMOR }

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var effect: Effect = Effect.ATTACK
## For attacks, zero uses the enemy's attack_damage value.
@export_range(0, 99, 1) var value: int = 0
