extends Control
## Plays the current story cutscene as comic panels.
## Each panel is a shot of Kettle Street or the garage with captions and speech under it.
## Click, Space, E or the right arrow shows the next line. Right click, Backspace or the
## left arrow goes back a line. Esc twice, or the SKIP button, skips the cutscene.

const CUTSCENES_PATH := "res://story/cutscenes.json"
const SET_SCENE := "res://hub/hub.tscn"

## The people who can be put on set, by the name the cutscene data uses.
const ACTORS := {
	"jax": preload("res://characters/jax.tscn"),
	"jax_suit": preload("res://characters/jax_suit.tscn"),
	"rook": preload("res://characters/rook.tscn"),
	"marr": preload("res://characters/marr.tscn"),
	"vey": preload("res://characters/vey.tscn"),
	"trooper": preload("res://characters/trooper.tscn"),
	"hex": preload("res://characters/hex.tscn"),
}
const OVERCLOCK_SCREEN := Color(1, 0.1, 0.5)
const SPEAKER_COLORS := {
	"KESTREL": Color(0, 0.9, 1),
	"OVERCLOCK": Color(1, 0.15, 0.7),
	"MESSAGE": Color(1, 0.15, 0.7),
	"JAX": Color(1, 0.75, 0.3),
	"ROOK": Color(0.5, 1, 0.5),
	"MARR": Color(0.8, 0.7, 1),
	"VEY": Color(1, 0.35, 0.3),
	"NOVA": Color(1, 0.4, 0.7),
	"HEX": Color(1, 0.15, 0.5),
}

var panels: Array = []
var panel_index := -1
var lines: Array = []
var line_index := 0
var wants_skip := false
var camera_tween: Tween
## Garage lights that go dark when a panel says the power is out.
var garage_lights: Array[Node] = []
var terminal_material: StandardMaterial3D

@onready var camera: Camera3D = %Camera
@onready var set_root: Node3D = %Set


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	build_set()
	var cutscenes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CUTSCENES_PATH))
	var cutscene: Dictionary = cutscenes[Game.current_step().id]
	%Title.text = cutscene.title.to_upper()
	panels = cutscene.panels
	%Back.pressed.connect(go_back)
	%Next.pressed.connect(advance)
	%Skip.pressed.connect(finish)
	open_panel(0, 0)


## Uses Kettle Street as the film set, without the player, HUD, hub script or
## Rook at his bench: the people in each panel are placed by the cutscene.
func build_set() -> void:
	var street: Node3D = load(SET_SCENE).instantiate()
	street.set_script(null)
	for node_name in ["Player", "HubHud", "ChaseCamera", "Garage/Rook"]:
		street.get_node(node_name).free()
	set_root.add_child(street)
	for light in street.get_node("Garage").find_children("*", "OmniLight3D"):
		if light.name != "CoreLight" and light.name != "GlyphLight":
			garage_lights.append(light)
	terminal_material = StandardMaterial3D.new()
	terminal_material.emission_enabled = true
	street.get_node("Garage/TerminalScreen").material_override = terminal_material


func open_panel(index: int, first_line: int) -> void:
	panel_index = index
	var panel: Dictionary = panels[panel_index]
	lines = panel.lines.filter(should_show_line)
	line_index = clampi(first_line, 0, maxi(lines.size() - 1, 0))
	%Page.text = "%d / %d" % [panel_index + 1, panels.size()]
	%Sound.text = panel.sfx.to_upper()
	%Place.text = panel.place
	show_shot(panel.camera)
	stage_cast(panel.cast)
	show_tags(panel.tags)
	for light in garage_lights:
		light.visible = panel.get("lights", "on") == "on"
	var screen_color := OVERCLOCK_SCREEN if panel.get("screen", "") == "overclock" else Color(0, 0.9, 1)
	terminal_material.albedo_color = screen_color
	terminal_material.emission = screen_color
	terminal_material.emission_energy_multiplier = 3.0
	show_line()


func should_show_line(line: Dictionary) -> bool:
	match line.get("if", ""):
		"won":
			return Game.last_place == 1
		"lost":
			return Game.last_place != 1
		"top3":
			return Game.last_place <= 3
		"not_top3":
			return Game.last_place > 3
	return true


## Points the camera from `shot[0]` at `shot[1]`. A panel with no shot is a plain black card.
func show_shot(shot) -> void:
	%View.visible = shot != null
	if shot == null:
		return
	var start := array_to_vector(shot[0])
	var focus := array_to_vector(shot[1])
	# A slow push towards the subject keeps the still panel alive.
	var end := start.lerp(focus, 0.08)
	if camera_tween:
		camera_tween.kill()
	camera.look_at_from_position(start, focus)
	camera_tween = create_tween()
	camera_tween.tween_property(camera, "position", end, 8.0).set_trans(Tween.TRANS_SINE)
	%View.modulate = Color(3, 3, 3)
	create_tween().tween_property(%View, "modulate", Color.WHITE, 0.3)


## Puts the panel's people on set, each in a pose, facing a point.
## Anyone introduced in this panel gets their name floating over their head.
func stage_cast(cast: Array) -> void:
	for actor in %Actors.get_children():
		actor.free()
	for info in cast:
		var person: Person = ACTORS[info.who].instantiate()
		person.idle_animation = info.pose
		%Actors.add_child(person)
		person.position = array_to_vector(info.at)
		var look := Vector3(info.look[0], person.position.y, info.look[1])
		# People face -Z, so looking_at turns them towards the point.
		person.basis = Basis.looking_at(look - person.position)
		if info.has("label"):
			var label := Label3D.new()
			label.text = info.label
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.no_depth_test = true
			label.fixed_size = true
			label.pixel_size = 0.0012
			label.font_size = 28
			label.outline_size = 8
			label.modulate = SPEAKER_COLORS.get(info.label.get_slice(" ", 0), Color.WHITE)
			label.position = Vector3(0, 2.1, 0)
			person.add_child(label)


## Name cards in the top right corner of the panel: who someone is, the first time we see them.
func show_tags(tags: Array) -> void:
	for card in %Tags.get_children():
		card.free()
	for tag in tags:
		var card := Label.new()
		card.text = "%s\n%s" % [tag.name, tag.role] if tag.role != "" else tag.name
		card.add_theme_font_size_override("font_size", 18)
		card.add_theme_color_override("font_color", Color.WHITE)
		card.add_theme_color_override("font_outline_color", Color.BLACK)
		card.add_theme_constant_override("outline_size", 8)
		card.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		%Tags.add_child(card)


static func array_to_vector(values: Array) -> Vector3:
	return Vector3(values[0], values[1], values[2])


func show_line() -> void:
	%Caption.hide()
	%Speech.hide()
	%Back.disabled = panel_index == 0 and line_index == 0
	if lines.is_empty():
		return
	var speaker: String = lines[line_index].speaker
	var words: String = lines[line_index].text
	if speaker == "CAPTION" or speaker == "ON-SCREEN TEXT":
		%Caption.show()
		%CaptionText.text = words
	else:
		%Speech.show()
		%Speaker.text = speaker
		%Speaker.modulate = SPEAKER_COLORS.get(speaker.get_slice(" ", 0), Color.WHITE)
		%SpeechText.text = words


func advance() -> void:
	wants_skip = false
	%Hint.text = ""
	if line_index + 1 < lines.size():
		line_index += 1
		show_line()
	elif panel_index + 1 < panels.size():
		open_panel(panel_index + 1, 0)
	else:
		finish()


func go_back() -> void:
	wants_skip = false
	%Hint.text = ""
	if line_index > 0:
		line_index -= 1
		show_line()
	elif panel_index > 0:
		# Opens the previous panel on its last line.
		open_panel(panel_index - 1, 999)


func finish() -> void:
	set_process_unhandled_input(false)
	Game.complete_step()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if wants_skip:
			finish()
		else:
			wants_skip = true
			%Hint.text = "press Esc again to skip the cutscene"
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var right_clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT
	if clicked or event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		advance()
	elif right_clicked or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_text_backspace"):
		get_viewport().set_input_as_handled()
		go_back()
