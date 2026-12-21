extends Control
## The codex: lore, people and memories the player has unlocked, grouped by category.

signal closed

var entries: Array = []

@onready var list: ItemList = %List
@onready var entry_title: Label = %EntryTitle
@onready var entry_text: Label = %EntryText


func _ready() -> void:
	add_to_group("menu_screens")
	list.item_selected.connect(_on_item_selected)
	%Back.pressed.connect(close)
	hide()


func open() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	list.clear()
	entries.clear()
	var category := ""
	var all_entries: Array = Game.load_codex()
	for entry in all_entries:
		if not Game.codex.has(entry.title):
			continue
		if entry.category != category:
			category = entry.category
			var header := list.add_item(category.to_upper(), null, false)
			list.set_item_custom_fg_color(header, Color(0.4, 0.9, 1))
			entries.append(null)
		list.add_item("   " + entry.title)
		entries.append(entry)
	%Count.text = "%d / %d found" % [Game.codex.size(), all_entries.size()]
	entry_title.text = "CODEX"
	entry_text.text = "Choose an entry on the left." if entries.size() > 0 else "Nothing here yet. Examine things around Neon Harbor to fill the codex."
	list.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("codex")):
		get_viewport().set_input_as_handled()
		close()


func _on_item_selected(index: int) -> void:
	var entry = entries[index]
	if entry == null:
		return
	entry_title.text = entry.title
	entry_text.text = entry.text
