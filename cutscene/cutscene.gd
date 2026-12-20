extends Control
## Plays the current story cutscene as comic panels.
## Each panel is a shot of Kettle Street or the garage with captions and speech under it.
## Click, Space, E or the right arrow shows the next line. Right click, Backspace or the
## left arrow goes back a line. Esc twice, or the SKIP button, skips the cutscene.

const CUTSCENES_PATH := "res://story/cutscenes.json"
const SET_SCENE := "res://hub/hub.tscn"

## Camera position and the point it looks at, for each named shot.
const SHOTS := {
	"city": [Vector3(-30, 2, 22), Vector3(10, 16, -60)],
	"garage": [Vector3(5, 3.5, -5.5), Vector3(-3, 1, -12)],
	"bench": [Vector3(5, 1.9, -9), Vector3(7.1, 1.1, -11)],
	"core": [Vector3(6.3, 1.6, -9.4), Vector3(7.1, 1.25, -10.2)],
	"terminal": [Vector3(-5.5, 1.6, -14.8), Vector3(-5.5, 1.3, -17.15)],
	"street": [Vector3(8, 1.8, 14), Vector3(0, 2, -4)],
	"doorway": [Vector3(0, 2.2, -14), Vector3(0, 1.5, -4)],
	"traffic_camera": [Vector3(4, 5, 16), Vector3(0, 1, -4)],
	"car": [Vector3(-0.5, 1.6, -7), Vector3(-3, 1, -11)],
	"exosuit": [Vector3(3.5, 1.7, -13.5), Vector3(5.8, 1, -16)],
	"overpass": [Vector3(-10, 1.5, 18), Vector3(0, 10, 8)],
	"tower": [Vector3(0, 1, 20), Vector3(0, 40, -80)],
}
const SPEAKER_COLORS := {
	"KESTREL": Color(0, 0.9, 1),
	"OVERCLOCK": Color(1, 0.15, 0.7),
	"MESSAGE": Color(1, 0.15, 0.7),
	"JAX": Color(1, 0.75, 0.3),
	"ROOK": Color(0.5, 1, 0.5),
	"MARR": Color(0.8, 0.7, 1),
	"VEY": Color(1, 0.35, 0.3),
}

var panels: Array = []
var panel_index := -1
var lines: Array = []
var line_index := 0
var wants_skip := false
var camera_tween: Tween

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


## Uses Kettle Street as the film set, without the player, HUD or hub script.
func build_set() -> void:
	var street: Node3D = load(SET_SCENE).instantiate()
	street.set_script(null)
	for node_name in ["Player", "HubHud", "ChaseCamera"]:
		street.get_node(node_name).free()
	set_root.add_child(street)


func open_panel(index: int, first_line: int) -> void:
	panel_index = index
	var panel: Dictionary = panels[panel_index]
	lines = panel.lines.filter(should_show_line)
	line_index = clampi(first_line, 0, maxi(lines.size() - 1, 0))
	%Page.text = "%d / %d" % [panel_index + 1, panels.size()]
	%Sound.text = panel.sfx.to_upper()
	show_shot(panel.shot)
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


func show_shot(shot_name: String) -> void:
	%View.visible = SHOTS.has(shot_name)
	if not %View.visible:
		return
	var shot: Array = SHOTS[shot_name]
	var start: Vector3 = shot[0]
	var focus: Vector3 = shot[1]
	# A slow push towards the subject keeps the still panel alive.
	var end := start.lerp(focus, 0.08)
	if camera_tween:
		camera_tween.kill()
	camera.look_at_from_position(start, focus)
	camera_tween = create_tween()
	camera_tween.tween_property(camera, "position", end, 8.0).set_trans(Tween.TRANS_SINE)
	%View.modulate = Color(3, 3, 3)
	create_tween().tween_property(%View, "modulate", Color.WHITE, 0.3)


func show_line() -> void:
	%Caption.hide()
	%Speech.hide()
	%Back.disabled = panel_index == 0 and line_index == 0
	if lines.is_empty():
		return
	var text: String = lines[line_index].text
	var speaker := text.get_slice(":", 0)
	var words := text.substr(speaker.length() + 1).strip_edges()
	if speaker == "CAPTION":
		%Caption.show()
		%CaptionText.text = words
	else:
		%Speech.show()
		%Speaker.text = speaker
		%Speaker.modulate = SPEAKER_COLORS.get(speaker, Color.WHITE)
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
