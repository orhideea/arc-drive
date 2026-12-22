extends Area3D
## A floating item box on the track. Driving through it gives the car a random pickup,
## added to any it is already carrying. It comes back a few seconds later.

@export var respawn_time := 6.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	$Box.rotate_y(delta * 1.5)


func _on_body_entered(body: Node3D) -> void:
	if not visible or not body is Car:
		return
	var item: String = Car.ITEMS.pick_random()
	body.held_items.append(item)
	body.item_picked.emit(body, item)
	hide()
	set_deferred("monitoring", false)
	await get_tree().create_timer(respawn_time).timeout
	show()
	monitoring = true
