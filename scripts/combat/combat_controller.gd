extends Control

const ABILITY_CATALOG: AbilityCatalog = preload("res://data/abilities/ability_catalog.tres")
const ENEMY_CATALOG: EnemyCatalog = preload("res://data/enemies/enemy_catalog.tres")

@onready var screen: CombatScreen = $CombatScreen

var _train: Array[TrainCarData] = []
var _enemy_data: EnemyData
var _encounter: CombatEncounter


func _ready() -> void:
	_train = RunState.assembled_train.duplicate()
	screen.ability_requested.connect(_on_ability_requested)
	screen.end_turn_requested.connect(_on_end_turn_requested)
	screen.continue_requested.connect(_on_continue_requested)
	screen.restart_requested.connect(_on_restart_requested)
	screen.menu_requested.connect(_on_menu_requested)
	if _train.size() != CombatEncounter.TRAIN_SIZE or RunState.current_route == null:
		push_error("Combat opened without a complete train and selected route.")
		SceneManager.open_main_menu()
		return
	_enemy_data = ENEMY_CATALOG.get_enemy(RunState.get_current_enemy_id())
	if _enemy_data == null:
		push_error("The selected route references an unknown enemy.")
		SceneManager.open_route_selection()
		return
	_start_encounter()


func _start_encounter() -> void:
	var intents: Array[EnemyIntentData] = []
	for intent_id in _enemy_data.intent_ids:
		var intent: EnemyIntentData = ENEMY_CATALOG.get_intent(intent_id)
		if intent != null:
			intents.append(intent)
	_encounter = CombatEncounter.new()
	if not _encounter.start(_train, _enemy_data, intents):
		push_error("Could not start the combat encounter.")
		SceneManager.open_main_menu()
		return
	_refresh()


func _refresh() -> void:
	var is_victory: bool = _encounter.is_finished and _encounter.outcome == &"victory"
	var can_continue: bool = is_victory and RunState.has_next_encounter()
	screen.present(_train, _encounter, ABILITY_CATALOG, RunState.current_route, RunState.current_encounter_index, can_continue)
	if is_victory and not can_continue and RunState.complete_current_route(_encounter.player_health):
		SceneManager.open_route_complete()


func _on_ability_requested(ability_id: StringName) -> void:
	var ability: AbilityData = ABILITY_CATALOG.get_ability(ability_id)
	if ability != null:
		_encounter.activate_ability(ability)
		_refresh()


func _on_end_turn_requested() -> void:
	_encounter.end_player_turn()
	_refresh()


func _on_continue_requested() -> void:
	if not _encounter.is_finished or _encounter.outcome != &"victory" or not RunState.advance_to_next_encounter():
		return
	SceneManager.open_combat()


func _on_restart_requested() -> void:
	_start_encounter()


func _on_menu_requested() -> void:
	SceneManager.open_main_menu()
