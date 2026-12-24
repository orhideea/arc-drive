extends HBoxContainer
## The garage's DESIGN tab: shape, armour, material, paint and neon for Jax's car,
## with a turning preview of the car that updates as the player changes things.
## Drag the preview to turn the car, scroll to zoom. Changes go straight onto
## the car on the lift and are saved to Game.car_design.

const CAR_SCENE := preload("res://vehicles/car/car.tscn")
const CarStats := preload("res://vehicles/car/car_stats.gd")
const StatBars := preload("res://garage/stat_bars.gd")

## Each slider: design key, label, left end, right end.
const SLIDERS := [
	["nose", "NOSE", "short", "long, slips through air"],
	["width", "BODY WIDTH", "narrow, darts", "wide, grips"],
	["roof", "ROOF", "low, faster", "tall"],
	["spoiler", "SPOILER", "none, faster", "high, grips"],
	["armour", "ARMOUR THICKNESS", "light", "thick, tough"],
	["lights", "HEADLIGHTS", "low in the bumper", "high on the wings"],
]
const TOPS := ["canopy", "hardtop", "open"]
const WINDOWS := ["smoke", "dark", "cyan", "amber", "mirror"]
const LIGHT_COLOURS := ["white", "ice", "amber", "violet"]
const MATERIALS := ["steel", "carbon", "titanium"]
const FINISHES := ["gloss", "matte", "metallic"]
## Pip's drawing is offered once Jax has been to Rook's flat and seen them.
const STICKERS := ["none", "pip's drawing"]
const CONTROLS_WIDTH := 520.0
const TEXT_SIZE := 20
const SMALL_TEXT_SIZE := 16
const MATERIAL_NOTES := {
	"steel": "Steel: cheap, heavy, forgiving.",
	"carbon": "Carbon: 180 kg lighter and quicker, but cracks sooner.",
	"titanium": "Titanium: 90 kg lighter and tougher. Shrugs off EMPs.",
}

var preview_car: Car
var turntable: Node3D
var preview_camera: Camera3D
var camera_distance := 6.2
var material_label: Label
var stat_bars: StatBars
## The design as it was when the tab was opened, which the green and red compare with.
var opened_design: Dictionary = Game.car_design.duplicate()
## Seconds since the player last dragged the car; it starts turning by itself again after a while.
var time_since_drag := 10.0


func _ready() -> void:
	add_theme_constant_override("separation", 16)
	add_child(make_stage())
	add_child(make_controls())
	visibility_changed.connect(_on_visibility_changed)
	update_preview()


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		opened_design = Game.car_design.duplicate()
		update_preview()


func _process(delta: float) -> void:
	time_since_drag += delta
	if visible and time_since_drag > 3.0:
		turntable.rotate_y(delta * 0.4)


func _on_preview_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		turntable.rotate_y(event.relative.x * 0.01)
		time_since_drag = 0.0
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_distance = maxf(camera_distance - 0.4, 4.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_distance = minf(camera_distance + 0.4, 10.0)
		place_camera()


func place_camera() -> void:
	var direction := Vector3(1, 0.45, 1).normalized()
	preview_camera.look_at_from_position(direction * camera_distance + Vector3(0, 0.3, 0), Vector3(0, 0.6, 0))


## The turning car, with how to move it and the figures for the design under it.
func make_stage() -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(make_preview())
	var hint := make_label("Drag to turn, scroll to zoom.", SMALL_TEXT_SIZE)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate = Color(1, 1, 1, 0.65)
	column.add_child(hint)
	stat_bars = StatBars.new()
	column.add_child(stat_bars)
	return column


## A small 3D stage with its own world, lights and camera, showing the car on a turntable.
func make_preview() -> Control:
	var container := SubViewportContainer.new()
	container.stretch = true
	container.custom_minimum_size = Vector2(260, 200)
	container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.gui_input.connect(_on_preview_input)

	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.03, 0.03, 0.05)
	environment.ambient_light_color = Color(0.5, 0.55, 0.65)
	environment.ambient_light_energy = 0.6
	environment.glow_enabled = true
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	viewport.add_child(world_environment)

	var key_light := DirectionalLight3D.new()
	key_light.rotation = Vector3(-0.7, 0.6, 0)
	key_light.light_energy = 2.0
	viewport.add_child(key_light)
	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(-4, 3, -4)
	rim_light.light_color = Color(0.6, 0.75, 1)
	rim_light.light_energy = 0.8
	rim_light.omni_range = 10.0
	viewport.add_child(rim_light)

	var floor_mesh := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 3.4
	disc.bottom_radius = 3.4
	disc.height = 0.05
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.08, 0.08, 0.1)
	floor_material.metallic = 0.6
	floor_material.roughness = 0.2
	disc.material = floor_material
	floor_mesh.mesh = disc
	viewport.add_child(floor_mesh)

	turntable = Node3D.new()
	viewport.add_child(turntable)
	preview_car = CAR_SCENE.instantiate()
	preview_car.player_controlled = false
	preview_car.freeze = true
	turntable.add_child(preview_car)

	preview_camera = Camera3D.new()
	preview_camera.fov = 50.0
	# Keep the whole car in frame however narrow the panel gets.
	preview_camera.keep_aspect = Camera3D.KEEP_WIDTH
	viewport.add_child(preview_camera)
	place_camera()
	return container


## The sliders and pickers, in a scroll box in case the window is very short.
func make_controls() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(CONTROLS_WIDTH, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	scroll.add_child(column)

	var sliders := make_grid(2, 2)
	for info in SLIDERS:
		var key: String = info[0]
		var title := VBoxContainer.new()
		title.custom_minimum_size = Vector2(220, 0)
		title.add_theme_constant_override("separation", -4)
		title.add_child(make_label(info[1], TEXT_SIZE))
		var ends := make_label("%s / %s" % [info[2], info[3]], SMALL_TEXT_SIZE)
		ends.modulate = Color(1, 1, 1, 0.65)
		title.add_child(ends)
		sliders.add_child(title)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = Game.car_design[key]
		slider.custom_minimum_size = Vector2(0, 24)
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(set_value.bind(key))
		sliders.add_child(slider)
	column.add_child(sliders)

	var pickers := make_grid(4, 6)
	add_choice(pickers, "MATERIAL", MATERIALS, "material")
	add_choice(pickers, "FINISH", FINISHES, "finish")
	add_choice(pickers, "TOP", TOPS, "top")
	add_choice(pickers, "WINDOWS", WINDOWS, "windows")
	add_choice(pickers, "LIGHTS", LIGHT_COLOURS, "light_colour")
	if Game.has_flag("seen_rook_flat"):
		add_choice(pickers, "STICKER", STICKERS, "sticker")
	add_colour(pickers, "PAINT", "paint")
	add_colour(pickers, "NEON", "neon")
	column.add_child(pickers)

	var bottom := HBoxContainer.new()
	material_label = make_label("", SMALL_TEXT_SIZE)
	material_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	material_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	material_label.add_theme_color_override("font_color", Color(0.6, 0.9, 1))
	bottom.add_child(material_label)
	var reset := Button.new()
	reset.text = "RESET DESIGN"
	reset.add_theme_font_size_override("font_size", TEXT_SIZE)
	reset.pressed.connect(reset_design)
	bottom.add_child(reset)
	column.add_child(bottom)
	return scroll


func make_grid(columns: int, row_gap: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", row_gap)
	return grid


func make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


func add_choice(grid: GridContainer, title: String, options: Array, key: String) -> void:
	grid.add_child(make_label(title, SMALL_TEXT_SIZE))
	var picker := OptionButton.new()
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.add_theme_font_size_override("font_size", TEXT_SIZE)
	for option in options:
		picker.add_item(option.to_upper())
	picker.selected = options.find(Game.car_design[key])
	picker.item_selected.connect(func(index: int) -> void: set_value(options[index], key))
	grid.add_child(picker)


func add_colour(grid: GridContainer, title: String, key: String) -> void:
	grid.add_child(make_label(title, SMALL_TEXT_SIZE))
	var picker := ColorPickerButton.new()
	picker.color = Game.car_design[key]
	picker.edit_alpha = false
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.custom_minimum_size = Vector2(0, 36)
	picker.color_changed.connect(set_value.bind(key))
	grid.add_child(picker)


func set_value(value: Variant, key: String) -> void:
	Game.car_design[key] = value
	update_preview()


func reset_design() -> void:
	Game.car_design = Game.DEFAULT_DESIGN.duplicate()
	for child in get_children():
		child.queue_free()
	add_child(make_stage())
	add_child(make_controls())
	update_preview()


func update_preview() -> void:
	var design: Dictionary = Game.car_design
	preview_car.apply_design(design)
	# The car on the garage lift changes too, so the edit is on the real car.
	var scene := get_tree().current_scene
	if scene and scene.has_node("Garage/ProjectCar"):
		scene.get_node("Garage/ProjectCar").apply_design(design)
	material_label.text = MATERIAL_NOTES[design.material]
	var parts := Game.equipped_parts()
	stat_bars.show_stats(CarStats.of(design, parts), CarStats.of(opened_design, parts), StatBars.ROWS.slice(0, StatBars.DESIGN_ROWS))
