class_name ChoiceCard
extends PauseCard
## A pause card with a list of buttons, such as the mag-rail stops.
## Emits `chosen` with the picked id, or with "" if the player backs out with Esc.

signal chosen(id: String)


## Adds a button. A choice that isn't open yet shows greyed out, with why underneath.
func add_choice(id: String, label: String, open := true, note := "") -> void:
	var button := Button.new()
	button.text = label
	button.disabled = not open
	button.add_theme_font_size_override("font_size", 24)
	button.custom_minimum_size = Vector2(520, 56)
	button.pressed.connect(pick.bind(id))
	rows.add_child(button)
	if note != "":
		add_text(note, 16, Color(1, 1, 1, 0.55))
	if rows.get_children().filter(func(child: Node) -> bool: return child is Button).size() == 1:
		button.grab_focus.call_deferred()


func pick(id: String) -> void:
	get_tree().paused = false
	chosen.emit(id)
	closed.emit()
	queue_free()


# Buttons are clicked, so unlike other cards a click anywhere doesn't close this one. Esc backs out.
func _input(event: InputEvent) -> void:
	if opened_time > 0.3 and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		pick("")
