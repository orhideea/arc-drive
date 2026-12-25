extends Control
## Scrolls the credits at the end of an act. Any key or click speeds it up.
## At the end of an act the next one begins; after the last act, or when opened from the
## main menu, it returns to the menu.

const SCROLL_SPEED := 60.0
const FAST_SCROLL_SPEED := 400.0

@onready var text: Label = $Text


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Starts part way up, so the screen is never just black.
	text.position.y = size.y * 0.6
	if next_act_waiting():
		$Back.text = "CONTINUE →"
	$Back.pressed.connect(finish)


func _process(delta: float) -> void:
	var speed := SCROLL_SPEED
	if Input.is_anything_pressed():
		speed = FAST_SCROLL_SPEED
	text.position.y -= speed * delta
	if text.position.y + text.size.y < 0.0:
		finish()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		finish()


func finish() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	if next_act_waiting():
		Game.complete_step()
	else:
		Loading.go_to(Game.MAIN_MENU)


func next_act_waiting() -> bool:
	return Game.current_step().kind == "credits" and Game.story_step < Game.STORY.size() - 1
