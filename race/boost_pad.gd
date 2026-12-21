extends Area3D
## A glowing strip on the road. Cars that drive over it get a kick of speed.


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Car:
		body.speed_burst()
