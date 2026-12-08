class_name RouteSelectionScreen
extends Control

signal route_selected(route_id: StringName)
signal menu_requested

@onready var junction_label: Label = $Margin/Layout/Header/JunctionNumber
@onready var route_cards: HBoxContainer = $Margin/Layout/RouteCards


func present(routes: Array[RouteData], enemy_catalog: EnemyCatalog, junction_number: int, scrap: int) -> void:
	junction_label.text = "JUNCTION %d   •   SCRAP %d" % [junction_number, scrap]
	_clear_cards()
	for route in routes:
		route_cards.add_child(_make_route_card(route, enemy_catalog))


func _make_route_card(route: RouteData, enemy_catalog: EnemyCatalog) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = route.visual_color.darkened(0.72)
	panel_style.border_color = route.visual_color.lightened(0.22)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(10)
	panel_style.content_margin_left = 16.0
	panel_style.content_margin_right = 16.0
	panel_style.content_margin_top = 16.0
	panel_style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", panel_style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	var route_title := Label.new()
	route_title.text = route.display_name
	route_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	route_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	route_title.add_theme_font_size_override("font_size", 24)
	content.add_child(route_title)
	var difficulty := Label.new()
	difficulty.text = "Difficulty: %s" % String(route.difficulty).capitalize()
	difficulty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	difficulty.add_theme_color_override("font_color", route.visual_color.lightened(0.5))
	difficulty.add_theme_font_size_override("font_size", 18)
	content.add_child(difficulty)
	var focus := Label.new()
	focus.text = "Focus: %s" % route.enemy_focus
	focus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	focus.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(focus)
	var description := Label.new()
	description.text = route.description
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(description)
	var encounter_names := PackedStringArray()
	for enemy_id in route.encounter_enemy_ids:
		var enemy: EnemyData = enemy_catalog.get_enemy(enemy_id)
		encounter_names.append(enemy.display_name if enemy != null else String(enemy_id))
	var encounters := Label.new()
	encounters.text = "%d encounters\n%s" % [route.encounter_enemy_ids.size(), "  →  ".join(encounter_names)]
	encounters.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	encounters.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	encounters.add_theme_color_override("font_color", Color(0.86, 0.87, 0.89))
	content.add_child(encounters)
	var select_button := Button.new()
	select_button.text = "Select Route"
	select_button.custom_minimum_size.y = 48
	select_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	select_button.pressed.connect(_emit_route_selected.bind(route.id))
	content.add_child(select_button)
	return panel


func _clear_cards() -> void:
	for child in route_cards.get_children():
		route_cards.remove_child(child)
		child.queue_free()


func _emit_route_selected(route_id: StringName) -> void:
	route_selected.emit(route_id)


func _on_main_menu_pressed() -> void:
	menu_requested.emit()
