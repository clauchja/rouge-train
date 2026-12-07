extends Node
## Central entry point for changing between high-level game scenes.

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
const TRAIN_BUILDER_SCENE: String = "res://scenes/train/train_builder.tscn"
const COMBAT_SCENE: String = "res://scenes/combat/combat_scene.tscn"
const ROUTE_SELECTION_SCENE: String = "res://scenes/routes/route_selection_scene.tscn"
const ROUTE_COMPLETE_SCENE: String = "res://scenes/routes/route_complete_scene.tscn"


func open_main_menu() -> void:
	_change_scene(MAIN_MENU_SCENE)


func open_train_builder() -> void:
	_change_scene(TRAIN_BUILDER_SCENE)


func open_combat() -> void:
	_change_scene(COMBAT_SCENE)


func open_route_selection() -> void:
	_change_scene(ROUTE_SELECTION_SCENE)


func open_route_complete() -> void:
	_change_scene(ROUTE_COMPLETE_SCENE)


func _change_scene(scene_path: String) -> void:
	var result: Error = get_tree().change_scene_to_file(scene_path)
	if result != OK:
		push_error("Could not open scene '%s' (error %d)." % [scene_path, result])
