class_name TrainAssemblyScreen
extends Control

signal move_requested(position_index: int, direction: int)
signal confirm_requested
signal route_selection_requested
signal back_requested

@onready var message_label: Label = $Layout/Message
@onready var positions_list: VBoxContainer = $Layout/Positions
@onready var confirm_button: Button = $Layout/Actions/ConfirmButton

var _is_final: bool = false


func show_assembly(cars: Array[TrainCarData]) -> void:
	_is_final = false
	message_label.text = "Use the arrows to arrange your five unique cars."
	confirm_button.text = "Confirm Train"
	confirm_button.disabled = false
	_render_positions(cars, true)


func show_final(cars: Array[TrainCarData]) -> void:
	_is_final = true
	message_label.text = "Train confirmed — your five cars are shown in order."
	confirm_button.text = "Choose a Route"
	confirm_button.disabled = false
	_render_positions(cars, false)


func _render_positions(cars: Array[TrainCarData], can_reorder: bool) -> void:
	for child in positions_list.get_children():
		positions_list.remove_child(child)
		child.queue_free()
	for i in range(cars.size()):
		var car: TrainCarData = cars[i]
		var row := PanelContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row_style := StyleBoxFlat.new()
		row_style.bg_color = car.visual_color.darkened(0.72)
		row_style.border_color = car.visual_color.lightened(0.2)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(7)
		row_style.content_margin_left = 10.0
		row_style.content_margin_right = 10.0
		row_style.content_margin_top = 5.0
		row_style.content_margin_bottom = 5.0
		row.add_theme_stylebox_override("panel", row_style)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 14)
		row.add_child(line)
		var number := Label.new()
		number.custom_minimum_size.x = 110
		number.text = "Position %d" % (i + 1)
		number.add_theme_font_size_override("font_size", 19)
		line.add_child(number)
		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(34, 34)
		swatch.color = car.visual_color
		line.add_child(swatch)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 1)
		line.add_child(details)
		var car_name := Label.new()
		car_name.text = car.display_name
		car_name.add_theme_font_size_override("font_size", 18)
		details.add_child(car_name)
		var category := Label.new()
		category.text = "%s — %s" % [String(car.category).capitalize(), car.description]
		category.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		category.add_theme_color_override("font_color", Color(0.78, 0.80, 0.82))
		details.add_child(category)
		if can_reorder:
			var up := Button.new()
			up.text = "↑"
			up.tooltip_text = "Move car earlier"
			up.disabled = i == 0
			up.pressed.connect(_emit_move_requested.bind(i, -1))
			line.add_child(up)
			var down := Button.new()
			down.text = "↓"
			down.tooltip_text = "Move car later"
			down.disabled = i == cars.size() - 1
			down.pressed.connect(_emit_move_requested.bind(i, 1))
			line.add_child(down)
		positions_list.add_child(row)


func _emit_move_requested(position_index: int, direction: int) -> void:
	move_requested.emit(position_index, direction)


func _on_confirm_button_pressed() -> void:
	if _is_final:
		route_selection_requested.emit()
	else:
		confirm_requested.emit()


func _on_back_button_pressed() -> void:
	back_requested.emit()
