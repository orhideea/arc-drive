extends Area3D
## A floating item box on the track. Driving through it gives the car a random pickup,
## if the car isn't already carrying one. It comes back a few seconds later.

@export var respawn_time := 6.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	$Box.rotate_y(delta * 1.5)


func _on_body_entered(body: Node3D) -> void:
	if not visible or not body is Car or body.held_item != "":
		return
	body.held_item = Car.ITEMS.pick_random()
	body.item_picked.emit(body, body.held_item)
	hide()
	set_deferred("monitoring", false)
	await get_tree().create_timer(respawn_time).timeout
	show()
	monitoring = true
