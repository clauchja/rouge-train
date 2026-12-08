extends Control

@onready var screen: RouteCompleteScreen = $RouteCompleteScreen


func _ready() -> void:
	if RunState.current_route == null or not RunState.route_completed:
		SceneManager.open_route_selection()
		return
	screen.reward_selected.connect(_on_reward_selected)
	screen.continue_requested.connect(_on_continue_requested)
	screen.menu_requested.connect(_on_menu_requested)
	_refresh_screen()


func _refresh_screen() -> void:
	screen.present(
		RunState.current_route,
		RunState.junction_number,
		RunState.ROUTE_COMPLETION_SCRAP,
		RunState.TAKE_SCRAP_BONUS,
		RunState.REPAIR_AMOUNT,
		RunState.scrap,
		RunState.route_reward_health,
		RunState.MAX_HEALTH,
		RunState.selected_recruited_car if RunState.selected_route_reward == &"recruit" else RunState.get_next_recruitable_car(),
		RunState.route_reward_claimed,
		RunState.selected_route_reward,
		RunState.last_route_reward_feedback
	)


func _on_reward_selected(reward_id: StringName) -> void:
	if RunState.claim_route_reward(reward_id):
		_refresh_screen()


func _on_continue_requested() -> void:
	if RunState.advance_to_next_junction():
		SceneManager.open_route_selection()


func _on_menu_requested() -> void:
	SceneManager.open_main_menu()
