class_name FitScroll
extends ScrollContainer
## A scroll box that is as big as its content, but never bigger than the window.
## Put it inside a PanelContainer so long cards and menus scroll instead of running off the screen.

## How much of the window the box may fill.
const MAX_WIDTH_SHARE := 0.9
const MAX_HEIGHT_SHARE := 0.85


func _process(_delta: float) -> void:
	var window := get_viewport().get_visible_rect().size
	var content := Vector2.ZERO
	for child in get_children():
		if child is Control and child.visible:
			content = content.max(child.get_combined_minimum_size())
	var frame := Vector2.ZERO
	if get_parent() is PanelContainer:
		frame = get_parent().get_theme_stylebox("panel").get_minimum_size()
	custom_minimum_size = Vector2(
		minf(content.x, window.x * MAX_WIDTH_SHARE - frame.x),
		minf(content.y, window.y * MAX_HEIGHT_SHARE - frame.y))
