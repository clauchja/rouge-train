extends Node
## Holds the assembled train while the player moves between scenes.

var assembled_train: Array[TrainCarData] = []
var junction_number: int = 1
var current_route: RouteData
var current_encounter_index: int = -1
var route_completed: bool = false


func set_assembled_train(cars: Array[TrainCarData]) -> void:
	assembled_train = cars.duplicate()


func begin_new_run() -> void:
	assembled_train.clear()
	junction_number = 1
	current_route = null
	current_encounter_index = -1
	route_completed = false


func choose_route(route: RouteData) -> bool:
	if route == null or route.encounter_enemy_ids.is_empty() or route_completed:
		return false
	current_route = route
	current_encounter_index = 0
	return true


func get_current_enemy_id() -> StringName:
	if current_route == null or current_encounter_index < 0 or current_encounter_index >= current_route.encounter_enemy_ids.size():
		return &""
	return current_route.encounter_enemy_ids[current_encounter_index]


func has_next_encounter() -> bool:
	return current_route != null and not route_completed and current_encounter_index + 1 < current_route.encounter_enemy_ids.size()


func advance_to_next_encounter() -> bool:
	if not has_next_encounter():
		return false
	current_encounter_index += 1
	return true


func complete_current_route() -> bool:
	if current_route == null or route_completed or current_encounter_index != current_route.encounter_enemy_ids.size() - 1:
		return false
	route_completed = true
	return true


func advance_to_next_junction() -> bool:
	if not route_completed:
		return false
	junction_number += 1
	current_route = null
	current_encounter_index = -1
	route_completed = false
	return true
