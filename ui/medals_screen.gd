extends PanelContainer
## The MEDALS page: the best medal won in each event.

signal back

const COLORS := [Color.WHITE, Color(0.85, 0.55, 0.35), Color(0.8, 0.85, 0.9), Color(1, 0.8, 0.25), Color(0.6, 0.95, 1)]

var rows := VBoxContainer.new()


func _ready() -> void:
	var scroll := FitScroll.new()
	add_child(scroll)
	rows.custom_minimum_size.x = 620
	rows.add_theme_constant_override("separation", 8)
	scroll.add_child(rows)
	add_line("MEDALS", 36, Color(0, 0.9, 1))
	add_line("Races: your place and time. Fights: the health you have left. Time trials: your best lap.", 16)
	if Game.medals.is_empty():
		add_line("None yet. Win a race or a fight to earn one.", 20)
	for event: String in Game.medals:
		var medal: Dictionary = Game.medals[event]
		var kind: String = {"race": "Race", "fight": "Fight", "bout": "Side bout", "trial": "Time trial"}[event.get_slice(":", 0)]
		add_line("%s   %s   (%s)" % [Game.MEDAL_NAMES[medal.level], medal.name, kind], 20, COLORS[medal.level])
	var button := Button.new()
	button.text = "← BACK"
	button.pressed.connect(back.emit)
	rows.add_child(button)
	button.grab_focus()


func add_line(text: String, font_size: int, color := Color.WHITE) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(label)
