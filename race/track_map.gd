extends Control
## A small map of the track in the corner of the race screen, with a dot for every car.
## The player's car is the larger white dot.

var race: Node
var points := PackedVector2Array()
var map_scale := 1.0
var map_offset := Vector2.ZERO


## Reads the track's centre line once and fits it into this control.
func setup(race_node: Node) -> void:
	race = race_node
	var curve: Curve3D = race.race_line.curve
	var raw := PackedVector2Array()
	for point in curve.get_baked_points():
		var world: Vector3 = race.race_line.to_global(point)
		raw.append(Vector2(world.x, world.z))
	var bounds := Rect2(raw[0], Vector2.ZERO)
	for point in raw:
		bounds = bounds.expand(point)
	map_scale = minf((size.x - 16.0) / bounds.size.x, (size.y - 16.0) / bounds.size.y)
	map_offset = (size - bounds.size * map_scale) / 2.0 - bounds.position * map_scale
	for i in range(0, raw.size(), 4):
		points.append(to_map(raw[i]))
	points.append(points[0])


func to_map(world: Vector2) -> Vector2:
	return world * map_scale + map_offset


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not race:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.45))
	draw_polyline(points, Color(1, 1, 1, 0.25), 7.0, true)
	draw_polyline(points, Color(0.3, 0.9, 1, 0.9), 2.5, true)
	draw_circle(points[0], 4.0, Color(1, 1, 1))
	for racer in race.racers:
		var car: Car = racer.car
		var spot := to_map(Vector2(car.global_position.x, car.global_position.z))
		if racer == race.player_racer:
			draw_circle(spot, 7.0, Color.WHITE)
			draw_circle(spot, 4.5, car.neon_color)
		else:
			draw_circle(spot, 4.5, car.neon_color)
