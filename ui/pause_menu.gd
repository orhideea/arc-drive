extends CanvasLayer
const KettleMap := preload("res://ui/kettle_map.gd")
const MedalsScreen := preload("res://ui/medals_screen.gd")
## Esc pauses the game on Kettle Street, in places, in races and in fights.
## Added to the project as the "PauseMenu" autoload.

var mouse_mode_before_pause := Input.MOUSE_MODE_VISIBLE
var confirm_action := Callable()
var medals_screen: Control
## A pause button in the top right corner, for players who don't know about Esc.
var pause_button: Button
## Next to it, a button that changes the camera view, for players who don't know about V.
var view_button: Button
## On foot, a button that opens the map of Kettle Street.
var map_button: Button


func _ready() -> void:
	hide()
	add_pause_button()
	%Resume.pressed.connect(resume)
	%Restart.pressed.connect(ask.bind("Restart this event?", "RESTART", restart_event))
	%Settings.pressed.connect(open_settings)
	%Medals.pressed.connect(open_medals)
	%SkipTraining.pressed.connect(skip_training)
	%QuitToGarage.pressed.connect(ask.bind("Leave this event and go back to the garage?", "LEAVE", go_to.bind(Game.HUB)))
	%QuitToMenu.pressed.connect(ask.bind("Quit to the main menu? Progress is saved after every event.", "QUIT", go_to.bind(Game.MAIN_MENU)))
	%Confirm.pressed.connect(func() -> void: confirm_action.call())
	%Cancel.pressed.connect(show_buttons)
	$SettingsScreen.closed.connect(show_buttons)


func add_pause_button() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	pause_button = Button.new()
	pause_button.text = "II"
	pause_button.tooltip_text = "Pause (Esc)"
	pause_button.theme = preload("res://ui/theme.tres")
	pause_button.add_theme_font_size_override("font_size", 26)
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -80.0
	pause_button.offset_top = 20.0
	pause_button.offset_right = -24.0
	pause_button.offset_bottom = 76.0
	pause_button.pressed.connect(pause)
	layer.add_child(pause_button)
	view_button = Button.new()
	view_button.text = "VIEW"
	view_button.tooltip_text = "Change the camera (V or middle mouse)"
	view_button.theme = pause_button.theme
	view_button.add_theme_font_size_override("font_size", 22)
	view_button.focus_mode = Control.FOCUS_NONE
	view_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	view_button.offset_left = -190.0
	view_button.offset_top = 20.0
	view_button.offset_right = -92.0
	view_button.offset_bottom = 76.0
	view_button.pressed.connect(change_view)
	layer.add_child(view_button)
	map_button = Button.new()
	map_button.text = "MAP"
	map_button.tooltip_text = "Map of Kettle Street (N)"
	map_button.theme = pause_button.theme
	map_button.add_theme_font_size_override("font_size", 22)
	map_button.focus_mode = Control.FOCUS_NONE
	map_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	map_button.offset_left = -300.0
	map_button.offset_top = 20.0
	map_button.offset_right = -202.0
	map_button.offset_bottom = 76.0
	map_button.pressed.connect(open_map)
	layer.add_child(map_button)
	get_tree().root.add_child.call_deferred(layer)


func _process(_delta: float) -> void:
	# The buttons would sit on top of the garage, codex and other full screens.
	var screen_open := get_tree().get_nodes_in_group("menu_screens").any(func(screen: Control) -> bool: return screen.visible)
	pause_button.visible = can_pause() and not get_tree().paused and not screen_open
	view_button.visible = pause_button.visible
	map_button.visible = pause_button.visible and can_show_map()


func can_pause() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	# Every race and fight is a level.
	return scene.scene_file_path in [Game.HUB, Game.PLACE] or scene.scene_file_path.begins_with("res://levels/")


## The map is for walking about, when nobody is talking or using a screen.
func can_show_map() -> bool:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path not in [Game.HUB, Game.PLACE] or not scene.player.can_move:
		return false
	# The Crown isn't on the map of Kettle Street.
	return scene.scene_file_path == Game.HUB or not scene.data.get("dressing", []).has("crown")


func open_map() -> void:
	KettleMap.open_over(get_tree().current_scene)


func change_view() -> void:
	get_tree().call_group("chase_camera", "next_view")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map") and not get_tree().paused and can_show_map():
		get_viewport().set_input_as_handled()
		open_map()
		return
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
	var in_event := get_tree().current_scene.scene_file_path not in [Game.HUB, Game.PLACE]
	%Next.text = "NEXT:  " + Game.objective if Game.objective != "" else ""
	if Game.objective != "" and Game.why != "":
		%Next.text += "\n" + Game.why
	%Restart.visible = in_event
	%QuitToGarage.visible = in_event and Game.trial.is_empty()
	%SkipTraining.visible = get_tree().current_scene.scene_file_path == Game.SUIT_TEST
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
	if medals_screen:
		medals_screen.queue_free()
		medals_screen = null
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


func open_medals() -> void:
	%Buttons.hide()
	medals_screen = MedalsScreen.new()
	medals_screen.back.connect(show_buttons)
	$Center.add_child(medals_screen)


func skip_training() -> void:
	resume()
	Game.complete_step()


func restart_event() -> void:
	go_to(get_tree().current_scene.scene_file_path)


func go_to(path: String) -> void:
	hide()
	Loading.go_to(path)
