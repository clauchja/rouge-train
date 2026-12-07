extends Control

@onready var screen: RouteCompleteScreen = $RouteCompleteScreen


func _ready() -> void:
	if RunState.current_route == null or not RunState.route_completed:
		SceneManager.open_route_selection()
		return
	screen.next_junction_requested.connect(_on_next_junction_requested)
	screen.menu_requested.connect(_on_menu_requested)
	screen.present(RunState.current_route, RunState.junction_number)


func _on_next_junction_requested() -> void:
	if RunState.advance_to_next_junction():
		SceneManager.open_route_selection()


func _on_menu_requested() -> void:
	SceneManager.open_main_menu()
