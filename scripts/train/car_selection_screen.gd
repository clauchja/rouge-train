class_name CarSelectionScreen
extends Control

signal keep_toggled(car_id: StringName)
signal reroll_requested
signal confirm_requested
signal back_requested

@onready var cards_row: HBoxContainer = $Layout/CarCards
@onready var kept_count_label: Label = $Layout/Actions/KeptCount
@onready var reroll_button: Button = $Layout/Actions/RerollButton
@onready var confirm_button: Button = $Layout/Actions/ConfirmButton


func present_options(cars: Array[TrainCarData], kept_ids: Array[StringName], rerolls_left: int) -> void:
	for child in cards_row.get_children():
		cards_row.remove_child(child)
		child.queue_free()
	for car in cars:
		cards_row.add_child(_make_car_card(car, kept_ids.has(car.id)))
	kept_count_label.text = "Kept: %d / %d" % [kept_ids.size(), TrainDraft.TRAIN_SIZE]
	reroll_button.text = "Reroll unkept (%d left)" % rerolls_left
	reroll_button.disabled = rerolls_left <= 0 or kept_ids.size() >= cars.size()
	confirm_button.disabled = kept_ids.size() != TrainDraft.TRAIN_SIZE


func _make_car_card(car: TrainCarData, is_kept: bool) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = car.visual_color.darkened(0.68)
	style.border_color = Color(0.94, 0.78, 0.40) if is_kept else car.visual_color.lightened(0.18)
	style.set_border_width_all(4 if is_kept else 1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	var keep_button := Button.new()
	keep_button.custom_minimum_size.y = 40
	keep_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keep_button.toggle_mode = true
	keep_button.button_pressed = is_kept
	keep_button.text = "✓ Kept" if is_kept else "Keep this car"
	keep_button.pressed.connect(_emit_keep_toggled.bind(car.id))
	content.add_child(keep_button)
	var name_label := Label.new()
	name_label.text = car.display_name
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 21)
	content.add_child(name_label)
	var category_label := Label.new()
	category_label.text = String(car.category).capitalize()
	category_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	category_label.add_theme_color_override("font_color", car.visual_color.lightened(0.45))
	content.add_child(category_label)
	var swatch := ColorRect.new()
	swatch.color = car.visual_color
	swatch.custom_minimum_size = Vector2(0, 34)
	swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(swatch)
	var description_label := Label.new()
	description_label.text = car.description
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(description_label)
	return panel


func _emit_keep_toggled(car_id: StringName) -> void:
	keep_toggled.emit(car_id)


func _on_reroll_button_pressed() -> void:
	reroll_requested.emit()


func _on_confirm_button_pressed() -> void:
	confirm_requested.emit()


func _on_back_button_pressed() -> void:
	back_requested.emit()
