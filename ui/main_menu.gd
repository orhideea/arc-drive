extends Node3D
## Title screen. The camera circles Jax's car while the player picks an option.

const RACE_HUD := preload("res://race/race_hud.gd")
const ORBIT_SPEED := 0.12
const ACT_NAMES := ["Clean Lines", "Glitch", "Hijack", "Contagion", "The Globe"]

var confirm_action := Callable()

@onready var camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
	get_tree().paused = false
	Game.trial = {}
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Car.freeze = true
	$Car.apply_design(Game.car_design)
	%Continue.disabled = not Game.has_save()
	%NewGame.pressed.connect(_on_new_game_pressed)
	%Continue.pressed.connect(_on_continue_pressed)
	%ActSelect.pressed.connect(open_acts)
	%ActsBack.pressed.connect(show_buttons)
	%DifficultiesBack.pressed.connect(show_buttons)
	for id: String in Game.DIFFICULTIES:
		add_difficulty_button(id)
	for i in ACT_NAMES.size():
		add_act_button(i + 1)
	%TimeTrials.disabled = Game.raced_tracks().is_empty()
	%TimeTrials.pressed.connect(open_tracks)
	%TracksBack.pressed.connect(show_buttons)
	for track: String in Game.raced_tracks():
		add_track_button(track)
	%Settings.pressed.connect(open_settings)
	%Credits.pressed.connect(Loading.go_to.bind(Game.CREDITS))
	%Quit.pressed.connect(ask.bind("Leave Neon Harbor?", "QUIT", "STAY", get_tree().quit))
	%Confirm.pressed.connect(func() -> void: confirm_action.call())
	%Cancel.pressed.connect(show_buttons)
	$Menu/SettingsScreen.closed.connect(show_buttons)
	show_buttons()


func _process(delta: float) -> void:
	camera_pivot.rotation.y += ORBIT_SPEED * delta


func _on_new_game_pressed() -> void:
	if Game.has_save():
		ask("Start a new game? Your current progress will be lost.", "START", "CANCEL", open_difficulties)
	else:
		open_difficulties()


func add_difficulty_button(id: String) -> void:
	var info: Dictionary = Game.DIFFICULTIES[id]
	var button := Button.new()
	button.text = info.name
	button.tooltip_text = info.about
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(func() -> void:
		Game.settings.difficulty = id
		Game.save_settings()
		Game.new_game())
	%Difficulties.add_child(button)
	%Difficulties.move_child(button, -3)


## New Game asks how hard it should be. The choice can be changed later in Settings.
func open_difficulties() -> void:
	%Buttons.hide()
	%Question.hide()
	%Difficulties.show()
	# The one chosen last time is ready to press.
	%Difficulties.get_child(Game.DIFFICULTIES.keys().find(Game.settings.difficulty)).grab_focus()


func _on_continue_pressed() -> void:
	Game.load_game()
	Game.continue_story()


func add_act_button(act: int) -> void:
	var button := Button.new()
	button.text = "ACT %d: %s" % [act, ACT_NAMES[act - 1].to_upper()]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(_on_act_pressed.bind(act))
	%Acts.add_child(button)
	%Acts.move_child(button, act - 1)


func add_track_button(track: String) -> void:
	var button := Button.new()
	button.text = Game.TRACKS[track]
	if Game.best_laps.has(track):
		button.text += "   best %s" % RACE_HUD.format_time(Game.best_laps[track])
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(Game.start_trial.bind(track))
	%Tracks.add_child(button)
	%Tracks.move_child(button, -2)


func open_tracks() -> void:
	%Buttons.hide()
	%Tracks.show()
	%Tracks.get_child(1).grab_focus()


func open_acts() -> void:
	%Buttons.hide()
	%Acts.show()
	%Acts.get_child(0).grab_focus()


func _on_act_pressed(act: int) -> void:
	if Game.has_save():
		%Acts.hide()
		ask("Start Act %d fresh? Your current progress will be lost." % act, "START", "CANCEL", Game.start_act.bind(act))
	else:
		Game.start_act(act)


func show_buttons() -> void:
	$Menu/SettingsScreen.hide()
	%Question.hide()
	%Acts.hide()
	%Difficulties.hide()
	%Tracks.hide()
	%Buttons.show()
	if %Continue.disabled:
		%NewGame.grab_focus()
	else:
		%Continue.grab_focus()


## Esc goes back to the main buttons. The settings screen closes itself.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not %Buttons.visible and not $Menu/SettingsScreen.visible:
		get_viewport().set_input_as_handled()
		show_buttons()


func ask(question: String, confirm_text: String, cancel_text: String, action: Callable) -> void:
	%Buttons.hide()
	%QuestionText.text = question
	%Confirm.text = confirm_text
	%Cancel.text = cancel_text
	confirm_action = action
	%Question.show()
	%Cancel.grab_focus()


func open_settings() -> void:
	%Buttons.hide()
	$Menu/SettingsScreen.open()
