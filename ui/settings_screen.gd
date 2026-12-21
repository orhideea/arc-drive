extends Control
## Volume, mouse and display settings. Used by the main menu and the pause menu.

signal closed

## Setting name, label, lowest value, highest value, step.
const SLIDERS := [
	["master_volume", "MASTER VOLUME", 0.0, 1.0, 0.05],
	["music_volume", "MUSIC", 0.0, 1.0, 0.05],
	["effects_volume", "EFFECTS", 0.0, 1.0, 0.05],
	["mouse_sensitivity", "MOUSE SENSITIVITY", 0.5, 10.0, 0.25],
]
const CHECKBOXES := [
	["invert_mouse_y", "INVERT MOUSE Y"],
	["fullscreen", "FULLSCREEN"],
	["subtitles", "SUBTITLES"],
]
@onready var rows: GridContainer = %Rows


func _ready() -> void:
	for slider_info in SLIDERS:
		var slider := HSlider.new()
		slider.min_value = slider_info[2]
		slider.max_value = slider_info[3]
		slider.step = slider_info[4]
		slider.value = Game.settings[slider_info[0]]
		slider.custom_minimum_size.x = 320
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(change_setting.bind(slider_info[0]))
		add_row(slider_info[1], slider)
	for checkbox_info in CHECKBOXES:
		var checkbox := CheckBox.new()
		checkbox.button_pressed = Game.settings[checkbox_info[0]]
		checkbox.toggled.connect(change_setting.bind(checkbox_info[0]))
		add_row(checkbox_info[1], checkbox)
	%Back.pressed.connect(close)
	hide()


func add_row(label_text: String, control: Control) -> void:
	var label := Label.new()
	label.text = label_text
	rows.add_child(label)
	rows.add_child(control)


func change_setting(value: Variant, setting: String) -> void:
	Game.settings[setting] = value
	Game.apply_settings()


func open() -> void:
	show()
	%Back.grab_focus()


func close() -> void:
	Game.save_settings()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()
