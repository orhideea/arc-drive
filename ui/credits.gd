extends Control
## Scrolls the credits at the end of an act. Any key or click speeds it up.
## After the last act it returns to the main menu; otherwise the next act begins.

const SCROLL_SPEED := 60.0
const FAST_SCROLL_SPEED := 400.0

@onready var text: Label = $Text


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	text.position.y = size.y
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
	if Game.story_step < Game.STORY.size() - 1:
		Game.complete_step()
	else:
		Loading.go_to(Game.MAIN_MENU)
