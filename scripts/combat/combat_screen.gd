class_name CombatScreen
extends Control

signal ability_requested(ability_id: StringName)
signal end_turn_requested
signal continue_requested
signal restart_requested
signal menu_requested

@onready var _encounter_title_label: Label = $Margin/Layout/Header/Title
@onready var _enemy_name_label: Label = $Margin/Layout/EnemyStatus/EnemyRow/EnemyInfo/EnemyName
@onready var _enemy_health_label: Label = $Margin/Layout/EnemyStatus/EnemyRow/EnemyInfo/EnemyHealth
@onready var _enemy_health_bar: ProgressBar = $Margin/Layout/EnemyStatus/EnemyRow/EnemyInfo/EnemyHealthBar
@onready var _intent_label: Label = $Margin/Layout/EnemyStatus/EnemyRow/IntentInfo/IntentName
@onready var _intent_description: Label = $Margin/Layout/EnemyStatus/EnemyRow/IntentInfo/IntentDescription
@onready var train_cards: HBoxContainer = $Margin/Layout/Battlefield/TrainPanel/TrainContent/TrainCars
@onready var enemy_placeholder: PanelContainer = $Margin/Layout/Battlefield/EnemyPanel
@onready var enemy_placeholder_name: Label = $Margin/Layout/Battlefield/EnemyPanel/EnemyContent/EnemyPlaceholderName
@onready var enemy_placeholder_body: Label = $Margin/Layout/Battlefield/EnemyPanel/EnemyContent/EnemyPlaceholderBody
@onready var health_label: Label = $Margin/Layout/PlayerStats/Health
@onready var armor_label: Label = $Margin/Layout/PlayerStats/Armor
@onready var steam_label: Label = $Margin/Layout/PlayerStats/Steam
@onready var turn_label: Label = $Margin/Layout/PlayerStats/Turn
@onready var ability_groups: HBoxContainer = $Margin/Layout/AbilityPanel/AbilityContent/AbilityGroups
@onready var log_text: RichTextLabel = $Margin/Layout/CombatLog/LogContent/LogText
@onready var end_turn_button: Button = $Margin/Layout/TurnControls/EndTurnButton
@onready var continue_button: Button = $Margin/Layout/TurnControls/ContinueButton

var _end_turn_click_locked: bool = false
var _current_encounter: CombatEncounter


func present(train: Array[TrainCarData], encounter: CombatEncounter, ability_catalog: AbilityCatalog, route: RouteData, encounter_index: int, allow_continue: bool = false) -> void:
	_current_encounter = encounter
	_encounter_title_label.text = "%s — Encounter %d / %d" % [route.display_name, encounter_index + 1, route.encounter_enemy_ids.size()]
	_enemy_name_label.text = encounter.enemy.display_name
	_enemy_health_label.text = "Health: %d / %d" % [encounter.enemy_health, encounter.enemy.max_health]
	_enemy_health_bar.max_value = encounter.enemy.max_health
	_enemy_health_bar.value = encounter.enemy_health
	_intent_label.text = "TELEGRAPH: %s" % encounter.current_intent.display_name
	_intent_description.text = _intent_summary(encounter.current_intent, encounter.enemy)
	_render_train(train)
	var enemy_style := StyleBoxFlat.new()
	enemy_style.bg_color = encounter.enemy.visual_color.darkened(0.68)
	enemy_style.border_color = encounter.enemy.visual_color.lightened(0.2)
	enemy_style.set_border_width_all(2)
	enemy_style.set_corner_radius_all(9)
	enemy_placeholder.add_theme_stylebox_override("panel", enemy_style)
	enemy_placeholder_name.text = encounter.enemy.display_name
	enemy_placeholder_body.text = "HOSTILE\n%d HP" % encounter.enemy_health
	health_label.text = "Health  %d / %d" % [encounter.player_health, CombatEncounter.MAX_HEALTH]
	armor_label.text = "Armor  %d" % encounter.player_armor
	steam_label.text = "Steam  %d / %d" % [encounter.steam, CombatEncounter.MAX_STEAM]
	turn_label.text = "Turn %d" % encounter.turn_number
	if encounter.is_finished:
		turn_label.text += "  •  VICTORY" if encounter.outcome == &"victory" else "  •  DEFEAT"
	end_turn_button.disabled = _end_turn_click_locked or encounter.is_finished or not encounter.is_player_turn
	end_turn_button.text = "End Turn" if not encounter.is_finished else "Encounter Ended"
	continue_button.visible = encounter.is_finished and encounter.outcome == &"victory" and allow_continue
	end_turn_button.visible = not continue_button.visible
	_render_abilities(train, encounter, ability_catalog)
	_render_log(encounter.recent_log)


func _render_train(train: Array[TrainCarData]) -> void:
	_clear_children(train_cards)
	for i in range(train.size()):
		var car: TrainCarData = train[i]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var style := StyleBoxFlat.new()
		style.bg_color = car.visual_color.darkened(0.66)
		style.border_color = car.visual_color.lightened(0.2)
		style.set_border_width_all(1)
		style.set_corner_radius_all(7)
		style.content_margin_left = 6.0
		style.content_margin_right = 6.0
		style.content_margin_top = 5.0
		style.content_margin_bottom = 5.0
		card.add_theme_stylebox_override("panel", style)
		var content := VBoxContainer.new()
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 3)
		card.add_child(content)
		var position_label := Label.new()
		position_label.text = "CAR %d" % (i + 1)
		position_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		position_label.add_theme_font_size_override("font_size", 12)
		content.add_child(position_label)
		var swatch := ColorRect.new()
		swatch.color = car.visual_color
		swatch.custom_minimum_size = Vector2(0, 20)
		content.add_child(swatch)
		var car_name := Label.new()
		car_name.text = car.display_name
		car_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		car_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		car_name.add_theme_font_size_override("font_size", 14)
		content.add_child(car_name)
		train_cards.add_child(card)


func _render_abilities(train: Array[TrainCarData], encounter: CombatEncounter, ability_catalog: AbilityCatalog) -> void:
	_clear_children(ability_groups)
	for car in train:
		var group := PanelContainer.new()
		group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var group_style := StyleBoxFlat.new()
		group_style.bg_color = car.visual_color.darkened(0.74)
		group_style.set_corner_radius_all(7)
		group_style.content_margin_left = 6.0
		group_style.content_margin_right = 6.0
		group_style.content_margin_top = 5.0
		group_style.content_margin_bottom = 5.0
		group.add_theme_stylebox_override("panel", group_style)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 4)
		group.add_child(content)
		var car_title := Label.new()
		car_title.text = car.display_name
		car_title.tooltip_text = "%s — %s" % [String(car.category).capitalize(), car.description]
		car_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		car_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		car_title.custom_minimum_size.y = 24
		car_title.add_theme_font_size_override("font_size", 14)
		content.add_child(car_title)
		for ability_id in car.ability_ids:
			var ability: AbilityData = ability_catalog.get_ability(ability_id)
			if ability == null:
				continue
			var reason: String = encounter.get_ability_block_reason(ability)
			var button := Button.new()
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.custom_minimum_size = Vector2(0, 62)
			button.text = "%s  •  %d steam\n%s\n%s" % [ability.display_name, ability.steam_cost, ability.description, reason]
			button.add_theme_font_size_override("font_size", 12)
			button.disabled = reason != "Ready"
			button.tooltip_text = "%s\nCost: %d steam\n%s" % [ability.display_name, ability.steam_cost, reason]
			button.pressed.connect(_emit_ability_requested.bind(ability.id))
			content.add_child(button)
		ability_groups.add_child(group)


func _render_log(entries: Array[String]) -> void:
	var visible_lines: Array[String] = []
	var first: int = maxi(0, entries.size() - 5)
	for i in range(first, entries.size()):
		visible_lines.append(entries[i])
	log_text.text = "\n".join(visible_lines)
	log_text.scroll_to_line(maxi(0, log_text.get_line_count() - 1))


func _intent_summary(intent: EnemyIntentData, enemy: EnemyData) -> String:
	match intent.effect:
		EnemyIntentData.Effect.ATTACK:
			var damage: int = enemy.attack_damage if intent.value <= 0 else intent.value
			return "%s — %d damage" % [intent.description, damage]
		EnemyIntentData.Effect.DRAIN_STEAM:
			return "%s — up to %d steam" % [intent.description, intent.value]
		EnemyIntentData.Effect.REMOVE_ARMOR:
			return "%s — all player armor" % intent.description
	return intent.description


func _clear_children(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


func _emit_ability_requested(ability_id: StringName) -> void:
	ability_requested.emit(ability_id)


func _on_end_turn_button_pressed() -> void:
	if _end_turn_click_locked:
		return
	_end_turn_click_locked = true
	end_turn_button.disabled = true
	end_turn_requested.emit()
	await get_tree().create_timer(0.35).timeout
	_end_turn_click_locked = false
	if is_inside_tree() and _current_encounter != null:
		end_turn_button.disabled = _current_encounter.is_finished or not _current_encounter.is_player_turn


func _on_continue_button_pressed() -> void:
	continue_requested.emit()


func _on_restart_button_pressed() -> void:
	restart_requested.emit()


func _on_menu_button_pressed() -> void:
	menu_requested.emit()
