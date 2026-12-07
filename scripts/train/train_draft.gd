class_name TrainDraft
extends RefCounted
## Owns the selection and reroll rules, independent of the builder UI.

const TRAIN_SIZE: int = 5
const MAX_REROLLS: int = 2

var catalog: Array[TrainCarData]
var visible_cars: Array[TrainCarData] = []
var kept_ids: Array[StringName] = []
var rerolls_remaining: int = MAX_REROLLS
var _rng := RandomNumberGenerator.new()


func _init(car_catalog: Array[TrainCarData], random_seed: int = -1) -> void:
	catalog = car_catalog.duplicate()
	if random_seed < 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	if catalog.size() < TRAIN_SIZE:
		push_error("Train car catalog must contain at least %d cars." % TRAIN_SIZE)
		return
	visible_cars = _draw_unique(catalog, TRAIN_SIZE)


func toggle_kept(car_id: StringName) -> bool:
	if _visible_index(car_id) < 0:
		return false
	if kept_ids.has(car_id):
		kept_ids.erase(car_id)
	else:
		kept_ids.append(car_id)
	return true


func reroll_unkept() -> bool:
	if rerolls_remaining <= 0:
		return false
	var replace_indices: Array[int] = []
	var excluded_ids: Array[StringName] = kept_ids.duplicate()
	for i in range(visible_cars.size()):
		var car_id: StringName = visible_cars[i].id
		if kept_ids.has(car_id):
			continue
		replace_indices.append(i)
		excluded_ids.append(car_id)
	if replace_indices.is_empty():
		return false
	var candidates: Array[TrainCarData] = []
	for car in catalog:
		if not excluded_ids.has(car.id):
			candidates.append(car)
	var replacements := _draw_unique(candidates, replace_indices.size())
	if replacements.size() != replace_indices.size():
		push_error("Not enough unique train cars to complete the reroll.")
		return false
	for i in range(replace_indices.size()):
		visible_cars[replace_indices[i]] = replacements[i]
	rerolls_remaining -= 1
	return true


func can_confirm() -> bool:
	return kept_ids.size() == TRAIN_SIZE and _kept_cars().size() == TRAIN_SIZE


func get_kept_cars() -> Array[TrainCarData]:
	return _kept_cars()


func _kept_cars() -> Array[TrainCarData]:
	var result: Array[TrainCarData] = []
	for car in visible_cars:
		if kept_ids.has(car.id):
			result.append(car)
	return result


func _visible_index(car_id: StringName) -> int:
	for i in range(visible_cars.size()):
		if visible_cars[i].id == car_id:
			return i
	return -1


func _draw_unique(source: Array[TrainCarData], count: int) -> Array[TrainCarData]:
	var pool: Array[TrainCarData] = source.duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var swap_index: int = _rng.randi_range(0, i)
		var temporary: TrainCarData = pool[i]
		pool[i] = pool[swap_index]
		pool[swap_index] = temporary
	var result: Array[TrainCarData] = []
	for i in range(mini(count, pool.size())):
		result.append(pool[i])
	return result
