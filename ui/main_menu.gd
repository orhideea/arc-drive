extends Node3D
## Title screen. The camera circles Jax's car while the player picks an option.

const ORBIT_SPEED := 0.12

var confirm_action := Callable()

@onready var camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Car.freeze = true
	$Car.apply_design(Game.car_design)
	%Continue.disabled = not Game.has_save()
	%NewGame.pressed.connect(_on_new_game_pressed)
	%Continue.pressed.connect(_on_continue_pressed)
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
		ask("Start a new game? Your current progress will be lost.", "START", "CANCEL", Game.new_game)
	else:
		Game.new_game()


func _on_continue_pressed() -> void:
	Game.load_game()
	Game.continue_story()


func show_buttons() -> void:
	$Menu/SettingsScreen.hide()
	%Question.hide()
	%Buttons.show()
	if %Continue.disabled:
		%NewGame.grab_focus()
	else:
		%Continue.grab_focus()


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
