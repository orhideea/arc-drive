extends CanvasLayer
## Esc pauses the game in the garage, in races and in fights.
## Added to the project as the "PauseMenu" autoload.

var mouse_mode_before_pause := Input.MOUSE_MODE_CAPTURED
var confirm_action := Callable()


func _ready() -> void:
	hide()
	%Resume.pressed.connect(resume)
	%Restart.pressed.connect(ask.bind("Restart this event?", "RESTART", restart_event))
	%Settings.pressed.connect(open_settings)
	%QuitToGarage.pressed.connect(ask.bind("Leave this event and go back to the garage?", "LEAVE", go_to.bind(Game.HUB)))
	%QuitToMenu.pressed.connect(ask.bind("Quit to the main menu? Progress is saved after every event.", "QUIT", go_to.bind(Game.MAIN_MENU)))
	%Confirm.pressed.connect(func() -> void: confirm_action.call())
	%Cancel.pressed.connect(show_buttons)
	$SettingsScreen.closed.connect(show_buttons)


func can_pause() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path in [Game.HUB, Game.RACE, Game.FIGHT]


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if visible:
		get_viewport().set_input_as_handled()
		if %Buttons.visible:
			resume()
		else:
			show_buttons()
	elif can_pause():
		get_viewport().set_input_as_handled()
		pause()


func pause() -> void:
	var in_event := get_tree().current_scene.scene_file_path != Game.HUB
	%Restart.visible = in_event
	%QuitToGarage.visible = in_event
	mouse_mode_before_pause = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	show()
	show_buttons()


func resume() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = mouse_mode_before_pause


func show_buttons() -> void:
	$SettingsScreen.hide()
	%Question.hide()
	%Buttons.show()
	%Resume.grab_focus()


func ask(question: String, confirm_text: String, action: Callable) -> void:
	%Buttons.hide()
	%QuestionText.text = question
	%Confirm.text = confirm_text
	confirm_action = action
	%Question.show()
	%Cancel.grab_focus()


func open_settings() -> void:
	%Buttons.hide()
	$SettingsScreen.open()


func restart_event() -> void:
	go_to(get_tree().current_scene.scene_file_path)


func go_to(path: String) -> void:
	hide()
	Loading.go_to(path)
