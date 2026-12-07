class_name AbilityCatalog
extends Resource
## Data collection for combat abilities.

@export var abilities: Array[AbilityData] = []


func get_ability(ability_id: StringName) -> AbilityData:
	for ability in abilities:
		if ability.id == ability_id:
			return ability
	return null
