class_name RouteCompleteScreen
extends Control

signal reward_selected(reward_id: StringName)
signal continue_requested
signal menu_requested

@onready var route_name_label: Label = $Margin/Layout/RouteName
@onready var message_label: Label = $Margin/Layout/Message
@onready var scrap_label: Label = $Margin/Layout/ScrapSummary
@onready var health_label: Label = $Margin/Layout/HealthSummary
@onready var feedback_label: Label = $Margin/Layout/Feedback
@onready var reward_cards: HBoxContainer = $Margin/Layout/RewardCards
@onready var continue_button: Button = $Margin/Layout/Actions/ContinueButton


func present(
	route: RouteData,
	junction_number: int,
	completion_scrap: int,
	bonus_scrap: int,
	repair_amount: int,
	scrap_total: int,
	current_health: int,
	max_health: int,
	recruit: TrainCarData,
	reward_claimed: bool,
	selected_reward: StringName,
	selection_feedback: String
) -> void:
	route_name_label.text = route.display_name
	message_label.text = "Both encounters cleared at Junction %d. Choose one reward. Health resets at the start of each encounter." % junction_number
	scrap_label.text = "Route completion reward: +%d scrap     Current total: %d scrap" % [completion_scrap, scrap_total]
	health_label.text = "Current health: %d / %d" % [current_health, max_health]
	feedback_label.text = selection_feedback if reward_claimed else "Select exactly one reward. Your assembled train and its order stay unchanged."
	continue_button.visible = reward_claimed
	continue_button.text = "Continue to Junction %d" % (junction_number + 1)
	_clear_cards()
	var repair_description: String
	if reward_claimed:
		repair_description = "Selected. Health is now %d / %d." % [current_health, max_health] if selected_reward == &"repair" else "Not selected. Current health remains %d / %d." % [current_health, max_health]
	elif current_health >= max_health:
		repair_description = "Already at full health; this has no effect."
	else:
		repair_description = "Restore %d health, up to %d." % [repair_amount, max_health]
	reward_cards.add_child(_make_reward_card(
		"Repair",
		repair_description,
		&"repair", reward_claimed, selected_reward, true
	))
	var recruit_description: String
	var recruit_available: bool = recruit != null
	if reward_claimed and selected_reward == &"recruit" and recruit_available:
		recruit_description = "%s joined your collection and will appear in future train drafts." % recruit.display_name
	elif reward_claimed:
		recruit_description = "Not selected. %s remains eligible for a future route reward." % recruit.display_name if recruit_available else "Not selected. No eligible recruitable train cars remain."
	elif recruit_available:
		recruit_description = "Add %s to your collection for future train drafts. It will not change the assembled train." % recruit.display_name
	else:
		recruit_description = "No eligible recruitable train cars remain in the recruit pool."
	reward_cards.add_child(_make_reward_card(
		"Recruit a Train Car", recruit_description,
		&"recruit", reward_claimed, selected_reward, recruit_available
	))
	var scrap_description := "Gain %d additional scrap. Total after selection: %d." % [bonus_scrap, scrap_total + bonus_scrap]
	if reward_claimed:
		scrap_description = "Selected: current total is %d scrap." % scrap_total if selected_reward == &"take_scrap" else "Not selected. Current total remains %d scrap." % scrap_total
	reward_cards.add_child(_make_reward_card(
		"Take Scrap",
		scrap_description,
		&"take_scrap", reward_claimed, selected_reward, true
	))


func _make_reward_card(
	title: String,
	description: String,
	reward_id: StringName,
	reward_claimed: bool,
	selected_reward: StringName,
	reward_available: bool
) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.21, 0.26, 1)
	style.border_color = Color(0.91, 0.75, 0.43, 1) if selected_reward == reward_id else Color(0.35, 0.43, 0.49, 1)
	style.set_border_width_all(3 if selected_reward == reward_id else 1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	panel.add_child(content)
	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 20)
	content.add_child(title_label)
	var description_label := Label.new()
	description_label.text = description
	description_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description_label)
	var choose_button := Button.new()
	choose_button.custom_minimum_size.y = 44
	choose_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if reward_claimed:
		choose_button.text = "Selected" if selected_reward == reward_id else "Reward already chosen"
		choose_button.disabled = true
	else:
		choose_button.text = "Choose Reward" if reward_available else "Unavailable"
		choose_button.disabled = not reward_available
		choose_button.pressed.connect(_emit_reward_selected.bind(reward_id))
	content.add_child(choose_button)
	return panel


func _clear_cards() -> void:
	for child in reward_cards.get_children():
		reward_cards.remove_child(child)
		child.queue_free()


func _emit_reward_selected(reward_id: StringName) -> void:
	reward_selected.emit(reward_id)


func _on_continue_pressed() -> void:
	continue_requested.emit()


func _on_menu_pressed() -> void:
	menu_requested.emit()
