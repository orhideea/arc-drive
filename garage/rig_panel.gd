extends HBoxContainer
## The garage's SUIT and DRONE tabs: a turning model with its figures, and beside it the
## parts for each slot and the paint. Clicking a part fits it, buying it first if needed.

## Sent when credits have been spent.
signal bought

const RigStats := preload("res://garage/rig_stats.gd")
const StatBars := preload("res://garage/stat_bars.gd")
const SUIT := preload("res://characters/jax_suit.tscn")
const CONTROLS_WIDTH := 600.0
const TEXT_SIZE := 17
const SMALL_TEXT_SIZE := 15

## "suit" or "drone". Set before the panel is added.
var kind := "suit"
var turntable := Node3D.new()
var camera := Camera3D.new()
var model: Node3D
var stat_bars := StatBars.new()
var note: Label
var part_buttons := {}
## Seconds since the player last dragged the model; it starts turning by itself again after a while.
var time_since_drag := 10.0


func _ready() -> void:
	add_theme_constant_override("separation", 16)
	add_child(make_stage())
	add_child(make_controls())
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			refresh())
	refresh()


func _process(delta: float) -> void:
	time_since_drag += delta
	if visible and time_since_drag > 3.0:
		turntable.rotate_y(delta * 0.4)


func design() -> Dictionary:
	return Game.suit_design if kind == "suit" else Game.drone_design


## The model and its figures.
func make_stage() -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var container := SubViewportContainer.new()
	container.stretch = true
	container.custom_minimum_size = Vector2(260, 180)
	container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.gui_input.connect(_on_stage_input)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.03, 0.03, 0.05)
	environment.ambient_light_color = Color(0.5, 0.55, 0.65)
	environment.ambient_light_energy = 0.8
	environment.glow_enabled = true
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	viewport.add_child(world_environment)
	# One light from the camera's side and one from behind.
	for yaw: float in [PI - 0.6, 0.6]:
		var light := DirectionalLight3D.new()
		light.rotation = Vector3(-0.6, yaw, 0)
		light.light_energy = 1.8
		viewport.add_child(light)

	viewport.add_child(turntable)
	viewport.add_child(camera)
	camera.fov = 40.0
	if kind == "suit":
		camera.look_at_from_position(Vector3(0, 1.3, -3.2), Vector3(0, 0.95, 0))
	else:
		camera.look_at_from_position(Vector3(0, 0.8, -2.0), Vector3(0, 0, 0))
	column.add_child(container)
	column.add_child(stat_bars)
	return column


func _on_stage_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		turntable.rotate_y(event.relative.x * 0.01)
		time_since_drag = 0.0


## The parts for each slot, then the paint.
func make_controls() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(CONTROLS_WIDTH, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 4)
	scroll.add_child(column)

	note = make_label("", SMALL_TEXT_SIZE)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(0, 44)
	note.add_theme_color_override("font_color", Color(0.6, 0.9, 1))
	column.add_child(note)

	for slot: String in RigStats.SLOTS[kind]:
		if slot.begins_with("aug_") and not Game.has_flag("has_augments"):
			continue
		var title := make_label(RigStats.SLOT_LABELS[slot], SMALL_TEXT_SIZE)
		title.modulate = Color(1, 0.75, 0.3)
		column.add_child(title)
		var grid := GridContainer.new()
		grid.columns = 2
		for id: String in RigStats.PARTS:
			var part: Dictionary = RigStats.PARTS[id]
			# Black market stock only shows once it has been bought.
			if part.slot != slot or (part.get("market", false) and not Game.owns_rig_part(id)):
				continue
			var button := Button.new()
			button.toggle_mode = true
			button.clip_text = true
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.add_theme_font_size_override("font_size", TEXT_SIZE)
			button.pressed.connect(choose.bind(id))
			button.mouse_entered.connect(preview.bind(id))
			button.mouse_exited.connect(refresh)
			part_buttons[id] = button
			grid.add_child(button)
		column.add_child(grid)

	var looks := HBoxContainer.new()
	add_colour(looks, "PAINT", "paint")
	if kind == "suit":
		add_colour(looks, "PLATES", "plating")
	add_colour(looks, "NEON", "neon")
	if kind == "suit":
		var visor := CheckBox.new()
		visor.text = "VISOR"
		visor.button_pressed = Game.suit_design.visor
		visor.add_theme_font_size_override("font_size", TEXT_SIZE)
		visor.toggled.connect(set_look.bind("visor"))
		looks.add_child(visor)
	column.add_child(looks)
	return scroll


func make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


func add_colour(row: HBoxContainer, title: String, key: String) -> void:
	row.add_child(make_label(title, SMALL_TEXT_SIZE))
	var picker := ColorPickerButton.new()
	picker.color = design()[key]
	picker.edit_alpha = false
	picker.custom_minimum_size = Vector2(60, 36)
	picker.color_changed.connect(set_look.bind(key))
	row.add_child(picker)


func set_look(value: Variant, key: String) -> void:
	design()[key] = value
	show_model()


## Redraws the buttons, the figures and the model for what is fitted now.
func refresh() -> void:
	for id: String in part_buttons:
		var part: Dictionary = RigStats.PARTS[id]
		var is_fitted: bool = Game.rig.get(part.slot, RigStats.standard(part.slot)) == id
		var status := "FITTED" if is_fitted else ("OWNED" if Game.owns_rig_part(id) else "%d cr" % part.price)
		part_buttons[id].text = "%s  ·  %s" % [part.name, status]
		part_buttons[id].set_pressed_no_signal(is_fitted)
	note.text = "Point at a part to compare it. Click to fit it, or to buy and fit it."
	var stats := RigStats.of(kind, Game.rig)
	stat_bars.show_stats(stats, stats, RigStats.ROWS[kind])
	show_model()


## Shows what fitting a part would change.
func preview(id: String) -> void:
	var part: Dictionary = RigStats.PARTS[id]
	note.text = part.text
	var changed: Dictionary = Game.rig.duplicate()
	changed[part.slot] = id
	stat_bars.show_stats(RigStats.of(kind, changed), RigStats.of(kind, Game.rig), RigStats.ROWS[kind])


func choose(id: String) -> void:
	if not Game.owns_rig_part(id):
		if not Game.buy_rig_part(id):
			refresh()
			note.text = "Not enough credits."
			return
		bought.emit()
	Game.fit_rig_part(id)
	refresh()


func show_model() -> void:
	if model:
		model.free()
	if kind == "suit":
		model = SUIT.instantiate()
		turntable.add_child(model)
		RigStats.paint_suit(model, Game.suit_design, Game.rig)
	else:
		model = Node3D.new()
		turntable.add_child(model)
		var frame := RigStats.fitted("frame", Game.rig)
		RigStats.build_drone(model, Game.drone_design.paint, Game.drone_design.neon, frame.get("size", 1.0))
