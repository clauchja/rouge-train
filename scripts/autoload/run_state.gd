extends Node
## Holds the assembled train while the player moves between scenes.

const CAR_CATALOG: TrainCarCatalog = preload("res://data/cars/train_car_catalog.tres")
const STARTING_SCRAP: int = 0
const ROUTE_COMPLETION_SCRAP: int = 5
const TAKE_SCRAP_BONUS: int = 5
const REPAIR_AMOUNT: int = 8
const MAX_HEALTH: int = 30

var assembled_train: Array[TrainCarData] = []
var car_collection: Array[TrainCarData] = []
var scrap: int = STARTING_SCRAP
var junction_number: int = 1
var current_route: RouteData
var current_encounter_index: int = -1
var route_completed: bool = false
var route_reward_health: int = MAX_HEALTH
var route_reward_claimed: bool = false
var selected_route_reward: StringName = &""
var last_route_reward_feedback: String = ""
var selected_recruited_car: TrainCarData


func _ready() -> void:
	if car_collection.is_empty():
		car_collection = CAR_CATALOG.cars.duplicate()


func set_assembled_train(cars: Array[TrainCarData]) -> void:
	assembled_train = cars.duplicate()


func begin_new_run() -> void:
	assembled_train.clear()
	if car_collection.is_empty():
		car_collection = CAR_CATALOG.cars.duplicate()
	scrap = STARTING_SCRAP
	junction_number = 1
	current_route = null
	current_encounter_index = -1
	route_completed = false
	route_reward_health = MAX_HEALTH
	route_reward_claimed = false
	selected_route_reward = &""
	last_route_reward_feedback = ""
	selected_recruited_car = null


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


func complete_current_route(remaining_health: int) -> bool:
	if current_route == null or route_completed or current_encounter_index != current_route.encounter_enemy_ids.size() - 1:
		return false
	route_completed = true
	scrap += ROUTE_COMPLETION_SCRAP
	route_reward_health = clampi(remaining_health, 0, MAX_HEALTH)
	route_reward_claimed = false
	selected_route_reward = &""
	last_route_reward_feedback = ""
	selected_recruited_car = null
	return true


func get_next_recruitable_car() -> TrainCarData:
	for car in CAR_CATALOG.recruitable_cars:
		if not _collection_has_car(car.id):
			return car
	return null


func claim_route_reward(reward_id: StringName) -> bool:
	if not route_completed or route_reward_claimed:
		return false
	match reward_id:
		&"repair":
			var health_before: int = route_reward_health
			route_reward_health = mini(MAX_HEALTH, route_reward_health + REPAIR_AMOUNT)
			var restored: int = route_reward_health - health_before
			last_route_reward_feedback = "Repair restored %d health." % restored if restored > 0 else "Repair had no effect because health was already full."
		&"recruit":
			var recruit: TrainCarData = get_next_recruitable_car()
			if recruit == null or _collection_has_car(recruit.id):
				return false
			car_collection.append(recruit)
			selected_recruited_car = recruit
			last_route_reward_feedback = "%s joined your train collection." % recruit.display_name
		&"take_scrap":
			scrap += TAKE_SCRAP_BONUS
			last_route_reward_feedback = "You took %d bonus scrap." % TAKE_SCRAP_BONUS
		_:
			return false
	selected_route_reward = reward_id
	route_reward_claimed = true
	return true


func advance_to_next_junction() -> bool:
	if not route_completed or not route_reward_claimed:
		return false
	junction_number += 1
	current_route = null
	current_encounter_index = -1
	route_completed = false
	route_reward_claimed = false
	selected_route_reward = &""
	last_route_reward_feedback = ""
	selected_recruited_car = null
	route_reward_health = MAX_HEALTH
	return true


func _collection_has_car(car_id: StringName) -> bool:
	for car in car_collection:
		if car.id == car_id:
			return true
	return false
