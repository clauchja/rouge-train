class_name RouteCatalog
extends Resource
## Data collection for the routes available at each junction.

@export var routes: Array[RouteData] = []


func get_route(route_id: StringName) -> RouteData:
	for route in routes:
		if route.id == route_id:
			return route
	return null
