class_name RouteCompleteScreen
extends Control

signal next_junction_requested
signal menu_requested

@onready var route_name_label: Label = $Margin/Layout/RouteName
@onready var message_label: Label = $Margin/Layout/Message
@onready var next_junction_button: Button = $Margin/Layout/Actions/NextJunctionButton


func present(route: RouteData, junction_number: int) -> void:
	route_name_label.text = route.display_name
	message_label.text = "Both encounters cleared at Junction %d. Your assembled train is ready for the next stretch." % junction_number
	next_junction_button.text = "Proceed to Junction %d" % (junction_number + 1)


func _on_next_junction_pressed() -> void:
	next_junction_requested.emit()


func _on_menu_pressed() -> void:
	menu_requested.emit()
