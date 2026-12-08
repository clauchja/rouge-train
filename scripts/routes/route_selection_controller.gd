extends Control

const ROUTE_CATALOG: RouteCatalog = preload("res://data/routes/route_catalog.tres")
const ENEMY_CATALOG: EnemyCatalog = preload("res://data/enemies/enemy_catalog.tres")

@onready var screen: RouteSelectionScreen = $RouteSelectionScreen


func _ready() -> void:
	screen.route_selected.connect(_on_route_selected)
	screen.menu_requested.connect(_on_menu_requested)
	screen.present(ROUTE_CATALOG.routes, ENEMY_CATALOG, RunState.junction_number, RunState.scrap)


func _on_route_selected(route_id: StringName) -> void:
	var route: RouteData = ROUTE_CATALOG.get_route(route_id)
	if RunState.choose_route(route):
		SceneManager.open_combat()


func _on_menu_requested() -> void:
	SceneManager.open_main_menu()
