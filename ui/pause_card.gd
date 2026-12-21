class_name PauseCard
extends CanvasLayer
## A full-screen card that pauses the game until the player presses E, Enter or clicks.
## The base for the controls cards and the character cards.

signal closed

const THEME := preload("res://ui/theme.tres")
## Text wraps at this width unless the card holds something wider.
const TEXT_WIDTH := 700.0

var opened_time := 0.0
## The card's contents go in here.
var rows: VBoxContainer
var mouse_mode_before := Input.MOUSE_MODE_VISIBLE


func _init() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.92)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.theme = THEME
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 20)
	# Long cards scroll inside this instead of growing past the screen.
	var scroll := FitScroll.new()
	panel.add_child(scroll)
	rows.custom_minimum_size.x = TEXT_WIDTH
	scroll.add_child(rows)


## Adds a line of text to the card.
func add_text(text: String, font_size: int, color := Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(label)
	return label


func add_continue_hint(text := "Press E, Enter or click to continue.") -> void:
	add_text(text, 18, Color(1, 1, 1, 0.65))


func _ready() -> void:
	get_tree().paused = true
	# Menus need a pointer. The mouse goes back to how it was when the card closes.
	mouse_mode_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Closes the card: gives the mouse back as it was, unpauses and tells whoever opened it.
func dismiss() -> void:
	Input.mouse_mode = mouse_mode_before
	get_tree().paused = false
	closed.emit()
	queue_free()


func _process(delta: float) -> void:
	opened_time += delta


func _input(event: InputEvent) -> void:
	# A short delay, so a key held from the moment before doesn't close the card unread.
	if opened_time < 0.6:
		return
	var pressed_key := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if pressed_key or clicked:
		get_viewport().set_input_as_handled()
		dismiss()
