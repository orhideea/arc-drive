extends Control
## Volume, mouse and display settings, and a list of the controls. Used by the main menu and
## the pause menu. The panel always fits the window: the two pages are chosen with the
## arrows, and each page scrolls if it is still too tall.

signal closed

## Setting name, label, lowest value, highest value, step.
const SLIDERS := [
	["master_volume", "MASTER VOLUME", 0.0, 1.0, 0.05],
	["music_volume", "MUSIC", 0.0, 1.0, 0.05],
	["effects_volume", "EFFECTS", 0.0, 1.0, 0.05],
	["mouse_sensitivity", "LOOK SENSITIVITY", 0.5, 10.0, 0.25],
]
const CHECKBOXES := [
	["muted", "MUTE  (M)"],
	["fullscreen", "FULLSCREEN  (F11)"],
	["invert_mouse_y", "INVERT LOOK UP/DOWN"],
	["subtitles", "SUBTITLES"],
	["high_detail", "HIGH DETAIL GRAPHICS"],
	["guide_trail", "GUIDE TRAIL  (G shows it again)"],
]
const PAGE_NAMES := ["OPTIONS", "CONTROLS"]
const LABEL_SIZE := 20
## The panel takes this share of the window, up to a largest size.
const WINDOW_SHARE := Vector2(0.9, 0.85)
const MAX_PANEL_SIZE := Vector2(1000, 640)

var page := 0
var checkboxes := {}
var difficulty := OptionButton.new()
var pages: Array[Control] = []

@onready var rows: GridContainer = %Rows


func _ready() -> void:
	for slider_info in SLIDERS:
		var slider := HSlider.new()
		slider.min_value = slider_info[2]
		slider.max_value = slider_info[3]
		slider.step = slider_info[4]
		slider.value = Game.settings[slider_info[0]]
		slider.custom_minimum_size.x = 240
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(change_setting.bind(slider_info[0]))
		add_row(slider_info[1], slider)
	for checkbox_info in CHECKBOXES:
		var checkbox := CheckBox.new()
		checkbox.button_pressed = Game.settings[checkbox_info[0]]
		checkbox.toggled.connect(change_setting.bind(checkbox_info[0]))
		checkboxes[checkbox_info[0]] = checkbox
		add_row(checkbox_info[1], checkbox)
	for id: String in Game.DIFFICULTIES:
		difficulty.add_item(Game.DIFFICULTIES[id].name)
		difficulty.set_item_tooltip(difficulty.item_count - 1, Game.DIFFICULTIES[id].about)
	difficulty.item_selected.connect(func(index: int) -> void:
		change_setting(Game.DIFFICULTIES.keys()[index], "difficulty"))
	add_row("DIFFICULTY", difficulty)
	rows.move_child(rows.get_child(-2), 0)
	rows.move_child(difficulty, 1)
	pages = [%Options, %Keys]
	%Back.pressed.connect(close)
	%PreviousPage.pressed.connect(show_page.bind(-1))
	%NextPage.pressed.connect(show_page.bind(1))
	resized.connect(fit_panel)
	Game.settings_changed.connect(update_checkboxes)
	hide()


func add_row(label_text: String, control: Control) -> void:
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", LABEL_SIZE)
	rows.add_child(label)
	rows.add_child(control)


func change_setting(value: Variant, setting: String) -> void:
	Game.settings[setting] = value
	Game.apply_settings()


## Makes the tick boxes match settings changed by a keyboard shortcut.
func update_checkboxes() -> void:
	for setting: String in checkboxes:
		checkboxes[setting].set_pressed_no_signal(Game.settings[setting])
	difficulty.select(Game.DIFFICULTIES.keys().find(Game.settings.difficulty))


## Changes page by `step` pages, wrapping round.
func show_page(step: int) -> void:
	page = posmod(page + step, pages.size())
	for i in pages.size():
		pages[i].visible = i == page
	%PageName.text = PAGE_NAMES[page]


func fit_panel() -> void:
	%Panel.custom_minimum_size = (size * WINDOW_SHARE).min(MAX_PANEL_SIZE)


func open() -> void:
	update_checkboxes()
	show()
	fit_panel()
	show_page(-page)
	%Back.grab_focus()


func close() -> void:
	Game.save_settings()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()
