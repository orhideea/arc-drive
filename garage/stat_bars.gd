extends VBoxContainer
## The car's figures from CarStats as labelled bars, with the change in green (better)
## or red (worse) beside each one.

## Each row: label, stat, the value that fills the bar, whether lower is better,
## how to write it, and what to multiply it by first.
const ROWS := [
	["TOP SPEED", "top_speed", 300.0, false, "%d km/h", 1.0],
	["0-100", "zero_to_100", 8.0, true, "%.1f s", 1.0],
	["BRAKING", "braking", 70.0, true, "%d m", 1.0],
	["GRIP", "grip", 150.0, false, "%d%%", 1.0],
	["WEIGHT", "mass", 1800.0, true, "%d kg", 1.0],
	["ARMOUR", "armour", 60.0, false, "%d%%", 1.0],
	# Only the parts change these, so the design tab leaves them out.
	["BOOST", "boost_power", 4800.0, false, "%d", 1.0],
	["BOOST REFILL", "boost_refill", 0.2, false, "%d%%", 100.0],
	["SHIELDING", "shielding", 1.0, false, "%d%%", 100.0],
]
## How many of the rows the design can change.
const DESIGN_ROWS := 6
const TEXT_SIZE := 16


## Shows the figures in `stats`, compared with those in `before`.
func show_stats(stats: Dictionary, before: Dictionary, row_count := ROWS.size()) -> void:
	add_theme_constant_override("separation", 0)
	for child in get_children():
		child.queue_free()
	for info: Array in ROWS.slice(0, row_count):
		var stat: String = info[1]
		var row := HBoxContainer.new()
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = info[2]
		bar.step = 0.0
		bar.value = stats[stat]
		bar.custom_minimum_size = Vector2(60, 12)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER

		var value: float = stats[stat] * info[5]
		var difference: float = value - before[stat] * info[5]
		var change := make_label("", 62)
		# A change too small to show in the figure isn't worth colouring.
		if absf(difference) >= (0.05 if info[4] == "%.1f s" else 0.5):
			var better: bool = (difference > 0.0) != info[3]
			change.text = ("+" if difference > 0.0 else "-") + (info[4] % absf(difference)).get_slice(" ", 0)
			change.modulate = Color(0.4, 1, 0.5) if better else Color(1, 0.4, 0.4)

		row.add_child(make_label(info[0], 118))
		row.add_child(bar)
		row.add_child(make_label(info[4] % value, 88))
		row.add_child(change)
		add_child(row)


func make_label(text: String, width: float) -> Label:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(width, 0)
	label.add_theme_font_size_override("font_size", TEXT_SIZE)
	return label
