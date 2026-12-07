class_name CombatEncounter
extends RefCounted
## Combat rules and state, separate from the combat screen.

const TRAIN_SIZE: int = 5
const STARTING_HEALTH: int = 30
const MAX_HEALTH: int = 30
const STARTING_STEAM: int = 3
const MAX_STEAM: int = 6
const STEAM_PER_TURN: int = 3

var train: Array[TrainCarData] = []
var enemy: EnemyData
var player_health: int = STARTING_HEALTH
var player_armor: int = 0
var steam: int = STARTING_STEAM
var enemy_health: int = 0
var turn_number: int = 0
var is_player_turn: bool = false
var is_finished: bool = false
var outcome: StringName = &""
var current_intent: EnemyIntentData
var recent_log: Array[String] = []

var _intent_catalog: Array[EnemyIntentData] = []
var _used_ability_counts: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func start(assembled_cars: Array[TrainCarData], enemy_data: EnemyData, intents: Array[EnemyIntentData]) -> bool:
	if assembled_cars.size() != TRAIN_SIZE:
		push_error("Combat requires exactly %d train cars." % TRAIN_SIZE)
		return false
	var seen_ids: Array[StringName] = []
	for car in assembled_cars:
		if seen_ids.has(car.id):
			push_error("Combat train contains a duplicate car ID: %s." % car.id)
			return false
		seen_ids.append(car.id)
	if enemy_data == null or intents.is_empty():
		push_error("Combat requires an enemy with at least one intent.")
		return false
	train = assembled_cars.duplicate()
	enemy = enemy_data
	_intent_catalog = intents.duplicate()
	enemy_health = enemy.max_health
	_rng.randomize()
	recent_log.clear()
	_add_log("Encounter begins: %s (%d health)." % [enemy.display_name, enemy_health])
	_begin_player_turn(true)
	_choose_next_intent()
	return true


func get_ability_block_reason(ability: AbilityData) -> String:
	if is_finished or player_health <= 0 or enemy_health <= 0:
		return "Combat ended"
	if not is_player_turn:
		return "Enemy turn"
	if ability == null or not _train_owns_ability(ability.id):
		return "Not on this train"
	var used_count: int = int(_used_ability_counts.get(ability.id, 0))
	if used_count >= ability.uses_per_turn:
		return "Already used this turn"
	if steam < ability.steam_cost:
		return "Need %d steam" % ability.steam_cost
	return "Ready"


func activate_ability(ability: AbilityData) -> bool:
	if get_ability_block_reason(ability) != "Ready":
		return false
	steam -= ability.steam_cost
	_used_ability_counts[ability.id] = int(_used_ability_counts.get(ability.id, 0)) + 1
	match ability.effect:
		AbilityData.Effect.DAMAGE_ENEMY:
			var damage: int = mini(ability.value, enemy_health)
			enemy_health = maxi(0, enemy_health - ability.value)
			_add_log("%s dealt %d damage." % [ability.display_name, damage])
		AbilityData.Effect.GAIN_ARMOR:
			player_armor += ability.value
			_add_log("%s gained %d armor." % [ability.display_name, ability.value])
		AbilityData.Effect.RESTORE_HEALTH:
			var health_before: int = player_health
			player_health = mini(MAX_HEALTH, player_health + ability.value)
			_add_log("%s restored %d health." % [ability.display_name, player_health - health_before])
		AbilityData.Effect.GENERATE_STEAM:
			var steam_before: int = steam
			steam = mini(MAX_STEAM, steam + ability.value)
			_add_log("%s generated %d steam." % [ability.display_name, steam - steam_before])
		AbilityData.Effect.SELF_DAMAGE:
			var self_damage: int = mini(ability.value, player_health)
			player_health = maxi(0, player_health - ability.value)
			_add_log("%s caused %d self-damage." % [ability.display_name, self_damage])
		AbilityData.Effect.OVERPRESSURE:
			var pressure_steam_before: int = steam
			steam = mini(MAX_STEAM, steam + ability.value)
			var pressure_self_damage: int = mini(ability.secondary_value, player_health)
			player_health = maxi(0, player_health - ability.secondary_value)
			_add_log("%s generated %d steam and caused %d self-damage." % [ability.display_name, steam - pressure_steam_before, pressure_self_damage])
	_check_combat_end()
	return true


func end_player_turn() -> bool:
	if is_finished or not is_player_turn:
		return false
	_check_combat_end()
	if is_finished:
		return false
	is_player_turn = false
	_resolve_enemy_intent()
	_check_combat_end()
	if is_finished:
		return true
	_begin_player_turn(false)
	_choose_next_intent()
	return true


func _begin_player_turn(is_initial: bool) -> void:
	turn_number += 1
	player_armor = 0
	_used_ability_counts.clear()
	if not is_initial:
		var steam_before: int = steam
		steam = mini(MAX_STEAM, steam + STEAM_PER_TURN)
		_add_log("Turn %d begins: armor and ability uses reset; regenerated %d steam (%d/%d)." % [turn_number, steam - steam_before, steam, MAX_STEAM])
	else:
		_add_log("Turn 1 begins: armor and ability uses reset; steam %d/%d." % [steam, MAX_STEAM])
	is_player_turn = true


func _choose_next_intent() -> void:
	current_intent = _intent_catalog[_rng.randi_range(0, _intent_catalog.size() - 1)]
	_add_log("%s telegraphs: %s — %s" % [enemy.display_name, current_intent.display_name, _intent_description(current_intent)])


func _resolve_enemy_intent() -> void:
	match current_intent.effect:
		EnemyIntentData.Effect.ATTACK:
			var damage: int = enemy.attack_damage if current_intent.value <= 0 else current_intent.value
			var absorbed: int = mini(player_armor, damage)
			player_armor -= absorbed
			var health_damage: int = mini(player_health, damage - absorbed)
			player_health -= health_damage
			_add_log("%s: %d damage; armor absorbed %d, health lost %d." % [current_intent.display_name, damage, absorbed, health_damage])
		EnemyIntentData.Effect.DRAIN_STEAM:
			var drained: int = mini(steam, current_intent.value)
			steam -= drained
			_add_log("%s drained %d steam." % [current_intent.display_name, drained])
		EnemyIntentData.Effect.REMOVE_ARMOR:
			var removed: int = player_armor
			player_armor = 0
			_add_log("%s removed %d armor." % [current_intent.display_name, removed])


func _intent_description(intent: EnemyIntentData) -> String:
	match intent.effect:
		EnemyIntentData.Effect.ATTACK:
			var damage: int = enemy.attack_damage if intent.value <= 0 else intent.value
			return "%s (%d damage)" % [intent.description, damage]
		EnemyIntentData.Effect.DRAIN_STEAM:
			return "%s (up to %d steam)" % [intent.description, intent.value]
		EnemyIntentData.Effect.REMOVE_ARMOR:
			return "%s (all armor)" % intent.description
	return intent.description


func _train_owns_ability(ability_id: StringName) -> bool:
	for car in train:
		if car.ability_ids.has(ability_id):
			return true
	return false


func _check_combat_end() -> void:
	if enemy_health <= 0:
		enemy_health = 0
		is_finished = true
		is_player_turn = false
		outcome = &"victory"
		_add_log("%s defeated. Train victory!" % enemy.display_name)
	elif player_health <= 0:
		player_health = 0
		is_finished = true
		is_player_turn = false
		outcome = &"defeat"
		_add_log("The train has been disabled. Encounter lost.")


func _add_log(message: String) -> void:
	recent_log.append(message)
