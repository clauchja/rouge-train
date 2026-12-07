class_name EnemyCatalog
extends Resource
## Data collection for the initial combat enemies.

@export var enemies: Array[EnemyData] = []
@export var intents: Array[EnemyIntentData] = []


func get_enemy(enemy_id: StringName) -> EnemyData:
	for enemy in enemies:
		if enemy.id == enemy_id:
			return enemy
	return null


func get_intent(intent_id: StringName) -> EnemyIntentData:
	for intent in intents:
		if intent.id == intent_id:
			return intent
	return null
