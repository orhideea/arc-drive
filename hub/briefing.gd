extends Control
## The briefing card for the next event, opened from the event board.

signal closed


func _ready() -> void:
	%Back.pressed.connect(close)
	%Start.pressed.connect(_on_start_pressed)
	%Garage.pressed.connect(_on_garage_pressed)
	hide()


func open() -> void:
	var step: Dictionary = Game.current_step()
	%Title.text = step.get("title", "")
	%Subtitle.text = step.get("subtitle", "")
	%Body.text = step.get("body", "")
	%Tip.text = step.get("tip", "")
	%Objective.text = "OBJECTIVE:  %s" % step.get("objective", "")
	%Prize.text = "PRIZE:  1,500 / 900 / 500 / 200 credits"
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	%Start.grab_focus()


func close() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func _on_start_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Game.start_event()


func _on_garage_pressed() -> void:
	hide()
	closed.emit()
	get_parent().get_node("GarageScreen").open()
