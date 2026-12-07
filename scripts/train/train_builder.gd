extends Control

const CAR_CATALOG: TrainCarCatalog = preload("res://data/cars/train_car_catalog.tres")
const TrainDraftState = preload("res://scripts/train/train_draft.gd")

@onready var selection_screen: CarSelectionScreen = $SelectionScreen
@onready var assembly_screen: TrainAssemblyScreen = $AssemblyScreen

var _draft: TrainDraft
var _train_order: Array[TrainCarData] = []


func _ready() -> void:
	_draft = TrainDraftState.new(CAR_CATALOG.cars)
	selection_screen.keep_toggled.connect(_on_keep_toggled)
	selection_screen.reroll_requested.connect(_on_reroll_requested)
	selection_screen.confirm_requested.connect(_on_selection_confirmed)
	selection_screen.back_requested.connect(_return_to_menu)
	assembly_screen.move_requested.connect(_on_move_requested)
	assembly_screen.confirm_requested.connect(_on_train_confirmed)
	assembly_screen.route_selection_requested.connect(_open_route_selection)
	assembly_screen.back_requested.connect(_return_to_menu)
	_refresh_selection()


func _refresh_selection() -> void:
	selection_screen.present_options(_draft.visible_cars, _draft.kept_ids, _draft.rerolls_remaining)


func _on_keep_toggled(car_id: StringName) -> void:
	_draft.toggle_kept(car_id)
	_refresh_selection()


func _on_reroll_requested() -> void:
	if _draft.reroll_unkept():
		_refresh_selection()


func _on_selection_confirmed() -> void:
	if not _draft.can_confirm():
		return
	_train_order = _draft.get_kept_cars()
	selection_screen.hide()
	assembly_screen.show()
	assembly_screen.show_assembly(_train_order)


func _on_move_requested(position_index: int, direction: int) -> void:
	var destination: int = position_index + direction
	if position_index < 0 or destination < 0 or position_index >= _train_order.size() or destination >= _train_order.size():
		return
	var car: TrainCarData = _train_order[position_index]
	_train_order[position_index] = _train_order[destination]
	_train_order[destination] = car
	assembly_screen.show_assembly(_train_order)


func _on_train_confirmed() -> void:
	if _train_order.size() != TrainDraft.TRAIN_SIZE:
		return
	assembly_screen.show_final(_train_order)


func _return_to_menu() -> void:
	SceneManager.open_main_menu()


func _open_route_selection() -> void:
	if _train_order.size() != TrainDraft.TRAIN_SIZE:
		return
	RunState.set_assembled_train(_train_order)
	SceneManager.open_route_selection()
