extends Control
## Plays the current story cutscene as comic panels.
## Each panel is a shot of a set (Kettle Street and the garage, the Kettle Circuit, or the
## Helix ad's kitchen) with people, props and lighting placed by the cutscene data.
## Click, Space, E or the right arrow shows the next line. Right click, Backspace or the
## left arrow goes back a line. Esc twice, or the SKIP button, skips the cutscene.

const Props := preload("res://cutscene/cutscene_props.gd")
# Scripts are preloaded by path rather than used by class name, so the cutscene still loads
# when the editor's list of class names is out of date.
const PersonScript := preload("res://characters/person.gd")
const PlaceScript := preload("res://places/place.gd")
const StoryDataScript := preload("res://story/story_data.gd")
const CharacterCardScript := preload("res://ui/character_card.gd")
const SETS := {
	"street": "res://hub/hub.tscn",
	"circuit": "res://levels/circuit/circuit.tscn",
}
## Nodes that belong to gameplay, not to the film set.
const NOT_ON_SET := ["Player", "HubHud", "ChaseCamera", "Garage/Rook", "ObjectiveMarker",
		"RaceHud", "Race", "Overclock", "Pickups", "BoostPads", "Cars"]

## The people who can be put on set, by the name the cutscene data uses.
## They load when a panel needs them, so one broken character never stops the whole cutscene.
const ACTORS := {
	"jax": "res://characters/jax.tscn",
	"jax_suit": "res://characters/jax_suit.tscn",
	"rook": "res://characters/rook.tscn",
	"marr": "res://characters/marr.tscn",
	"vey": "res://characters/vey.tscn",
	"trooper": "res://characters/trooper.tscn",
	"warden_white": "res://characters/warden_white.tscn",
	"hex": "res://characters/hex.tscn",
	"sol": "res://characters/sol.tscn",
	"corin": "res://characters/corin.tscn",
	"nova": "res://characters/nova.tscn",
	"exec": "res://characters/helix_exec.tscn",
	"father": "res://characters/ad_father.tscn",
	"mother": "res://characters/ad_mother.tscn",
	"child": "res://characters/ad_child.tscn",
	"guild": "res://characters/guild_worker.tscn",
	"kade": "res://characters/kade.tscn",
	"dex": "res://characters/dex.tscn",
	"pip": "res://characters/pip.tscn",
	"holloway": "res://characters/holloway.tscn",
	"doctor": "res://characters/scientist.tscn",
	"moxie": "res://characters/moxie.tscn",
	"aurel": "res://characters/aurel.tscn",
	"solenne": "res://characters/solenne.tscn",
	"auntie_shu": "res://characters/auntie_shu.tscn",
	"puppet": "res://characters/puppet.tscn",
	"overclock_figure": "res://characters/overclock_figure.tscn",
	"globe_moxie": "res://characters/globe_moxie.tscn",
	"globe_aurel": "res://characters/globe_aurel.tscn",
	"kestrel_light": "res://characters/kestrel_light.tscn",
	"scientist": "res://characters/scientist.tscn",
	"miner": "res://characters/miner.tscn",
	"marshal": "res://characters/marshal.tscn",
	"marshal_woman": "res://characters/marshal_woman.tscn",
	"diner_docker": "res://characters/diner_docker.tscn",
	"diner_courier": "res://characters/diner_courier.tscn",
	"diner_eye": "res://characters/diner_eye.tscn",
	"diner_old": "res://characters/diner_old.tscn",
	"diner_student": "res://characters/diner_student.tscn",
	"neighbor_woman": "res://characters/neighbor_woman.tscn",
	"neighbor_man": "res://characters/neighbor_man.tscn",
	"guild_elder": "res://characters/guild_elder.tscn",
	"guild_woman": "res://characters/guild_woman.tscn",
	"miner_woman": "res://characters/miner_woman.tscn",
	"miner_old": "res://characters/miner_old.tscn",
	"child_girl": "res://characters/child_girl.tscn",
	"child_boy": "res://characters/child_boy.tscn",
	"child_tall": "res://characters/child_tall.tscn",
	"scientist_woman": "res://characters/scientist_woman.tscn",
	"scientist_old": "res://characters/scientist_old.tscn",
}
## How much to brighten or dim a panel on sets and in moods that would otherwise be too
## dark to read or burn out to white. A panel's own "exposure" comes first, then its set's.
const SET_EXPOSURE := {
	"place:hospital_act2": 0.65,
	"place:helix_tower": 0.7,
	"place:tower_office": 0.7,
	"place:tower_roof": 0.75,
	"place:mercy_infected": 0.75,
	"place:noodle_stall": 0.65,
	"place:pit_garage": 0.6,
	"place:sealed_forge": 1.1,
	"place:foundry_ruins": 1.7,
	"place:the_pit": 1.7,
	"place:old_lab": 1.1,
	"place:marr_lockup": 1.15,
}
const MOOD_EXPOSURE := {"crown": 0.75, "day": 0.75, "lab": 0.75}
## Dark places get extra lamps and details when they are used as a set.
const SET_FITTINGS := {
	"place:sealed_forge": "forge_fittings",
	"place:foundry_ruins": "ruin_fittings",
	"place:old_lab": "lab_fittings",
	"place:globe_heart": "globe_fittings",
}
## On dark sets a light behind each person picks out their outline.
const RIM_COLORS := {
	"studio": Color(0.6, 0.75, 1),
	"place:sealed_forge": Color(1, 0.65, 0.3),
	"place:foundry_ruins": Color(1, 0.65, 0.3),
	"place:old_lab": Color(0.5, 0.75, 1),
	"place:globe_heart": Color(0.2, 0.9, 1),
}
## How long one panel takes to fade into the next, and the whole cutscene to fade out.
const FADE_TIME := 0.3
const OVERCLOCK_COLOR := Color(1, 0.1, 0.5)
const KESTREL_COLOR := Color(0, 0.9, 1)
const SPEAKER_COLORS := {
	"KESTREL": KESTREL_COLOR,
	"OVERCLOCK": Color(1, 0.15, 0.7),
	"MESSAGE": Color(1, 0.15, 0.7),
	"JAX": Color(1, 0.75, 0.3),
	"ROOK": Color(0.5, 1, 0.5),
	"MARR": Color(0.8, 0.7, 1),
	"DR.": Color(0.8, 0.7, 1),
	"VEY": Color(1, 0.35, 0.3),
	"WARDEN": Color(1, 0.15, 0.55),
	"CORSO": Color(1, 0.35, 0.3),
	"NOVA": Color(1, 0.4, 0.7),
	"HEX": Color(1, 0.15, 0.5),
	"SOL": Color(1, 0.8, 0.35),
	"CORIN": Color(1, 0.85, 0.5),
	"NARRATOR": Color(0.9, 0.95, 1),
	"TROOPER": Color(1, 0.35, 0.3),
	"KADE": Color(1, 0.72, 0.3),
	"DEX": Color(0.35, 1, 0.5),
	"HOLLOWAY": Color(0.5, 0.7, 1),
	"PIP": Color(0.4, 0.95, 1),
	"MOXIE": Color(1, 0.55, 0.2),
	"AUREL": Color(1, 0.8, 0.45),
	"SOLENNE": Color(0.95, 0.95, 1),
	"JOURNAL": Color(1, 0.85, 0.6),
	"AUNTIE": Color(1, 0.6, 0.35),
	"PUPPETS": Color(1, 0.2, 0.6),
}
## Lines shown in the yellow caption box at the top of the panel instead of as speech.
const CAPTION_SPEAKERS := ["CAPTION", "ON-SCREEN", "BIG SCREEN", "SMALL PRINT", "SCREENS"]

var panels: Array = []
var panel_index := -1
var lines: Array = []
var line_index := 0
var wants_skip := false
var camera_tween: Tween
var fade_tween: Tween
## The cutscene is fading to black on its way out.
var leaving := false
## The player stopped the video and the camera move to read at their own speed.
var paused := false
## Seconds until the cutscene moves on by itself. Zero or less means it waits for a click.
var autoplay_left := 0.0
var sets := {}
var current_set: Node3D
## Things a panel changed on the street set, put back before the next panel.
var hidden_nodes: Array[Node3D] = []
var materials := {}
## Reads the narrator's lines in the videos aloud.
var voice := AudioStreamPlayer.new()
## A soft light beside the camera, so faces still read in dark panels.
var fill_light := OmniLight3D.new()

@onready var camera: Camera3D = %Camera
@onready var set_root: Node3D = %Set
@onready var old_view: TextureRect = %OldView


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# The buttons work first, so even a cutscene with broken data can be skipped.
	%Back.pressed.connect(go_back)
	%Next.pressed.connect(advance)
	%Skip.pressed.connect(leave)
	%Pause.pressed.connect(toggle_pause)
	add_child(voice)
	fill_light.position = Vector3(0.8, 0.5, 0)
	fill_light.omni_range = 9.0
	camera.add_child(fill_light)
	panels = load_panels(Game.lead_in if Game.lead_in != "" else Game.current_step().id)
	# Build every set this cutscene needs now, so changing panels never stalls.
	for panel: Dictionary in panels:
		var set_name: String = panel.get("set", "street")
		if not sets.has(set_name):
			sets[set_name] = build_set(set_name)
	open_panel(0, 0)


## The cutscene's panels from story/cutscenes.json. If they are missing, one title card
## stands in for them, so the player can still move on with the story.
func load_panels(id: String) -> Array:
	var cutscenes: Dictionary = StoryDataScript.load_file("cutscenes.json")
	var cutscene: Dictionary = cutscenes.get(id, {})
	if not cutscene.get("panels", []).is_empty():
		return cutscene.panels
	push_error("Cutscene \"%s\" has no panels." % id)
	return [{"camera": null, "lines": [{"speaker": "TITLE", "text": cutscene.get("title", "ARC//DRIVE")}]}]


func _process(delta: float) -> void:
	if autoplay_left > 0.0 and not paused:
		autoplay_left -= delta
		if autoplay_left <= 0.0:
			advance()
	var time := Time.get_ticks_msec() / 1000.0
	for light in get_tree().get_nodes_in_group("flicker"):
		light.light_energy = randf_range(4.0, 8.0)
	for light in get_tree().get_nodes_in_group("wave"):
		light.light_energy = maxf(0.0, sin((time - light.get_meta("delay")) * 4.0)) * 4.0
	# Props that move: cars driving, drones patrolling, arms flexing, cameras turning.
	for prop in get_tree().get_nodes_in_group("drive"):
		prop.position += prop.get_meta("velocity") * delta
	for joint in get_tree().get_nodes_in_group("swing"):
		var angle: float = sin(time * joint.get_meta("speed") + joint.get_meta("phase", 0.0)) * joint.get_meta("amount")
		joint.rotation[joint.get_meta("axis")] = angle


## Loads a level to use as a film set, without its player, HUD or game scripts.
## "studio" is the empty white room used for the Helix ad.
## Returns null if the set can't be built; its panels then show as title cards.
func build_set(set_name: String) -> Node3D:
	if set_name == "studio":
		return Node3D.new()
	# "place:lantern_market" uses a place from story/places.json as the set.
	if set_name.begins_with("place:"):
		var place: Node3D = PlaceScript.make_set(set_name.trim_prefix("place:"))
		if SET_FITTINGS.has(set_name):
			place.add_child(Props.make({"kind": SET_FITTINGS[set_name], "at": [0, 0, 0]}))
		fit_to_film(set_name, place)
		return place
	if not SETS.has(set_name):
		push_warning("Unknown cutscene set: " + set_name)
		return Node3D.new()
	var level: Node3D = load(SETS[set_name]).instantiate()
	level.set_script(null)
	for path in NOT_ON_SET:
		if level.has_node(path):
			level.get_node(path).free()
	if set_name == "street":
		materials.terminal = override_material(level.get_node_or_null("Garage/TerminalScreen"))
		materials.core = override_material(level.get_node_or_null("Garage/StableCore"))
		for i in 3:
			materials["lens%d" % i] = override_material(level.get_node_or_null("CameraLens%d" % (i + 1)))
	return level


## Changes to things a place already has, which would fill or burn out a close shot.
func fit_to_film(set_name: String, place: Node3D) -> void:
	if set_name == "place:old_lab":
		# The sign on the rack is shrunk to the width of the rack.
		for sign_label: Label3D in place.find_children("*", "Label3D", false, false):
			if sign_label.text.begins_with("TRAFFIC"):
				sign_label.pixel_size *= 0.42
	# Big glowing blocks, the forge's altar top and the Globe's cube, would show as blank shapes.
	for mesh: MeshInstance3D in place.find_children("Mesh", "MeshInstance3D", true, false):
		var box := mesh.mesh as BoxMesh
		var look: Material = mesh.mesh.material
		if look is StandardMaterial3D and look.emission_enabled and box.size.x > 0.65 and box.size.z > 0.65:
			look.emission_energy_multiplier = 0.7


## Gives a mesh its own glowing material, so changing it doesn't change the level for gameplay.
## A mesh the level no longer has gets a material that is simply not shown.
func override_material(mesh: MeshInstance3D) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.emission_enabled = true
	result.emission_energy_multiplier = 3.0
	if mesh:
		mesh.material_override = result
	return result


func open_panel(index: int, first_line: int) -> void:
	var old_picture := take_picture()
	panel_index = index
	# Anything a panel leaves out gets a safe default, so a panel with missing data still shows its words.
	var panel := {"lines": [], "cast": [], "props": [], "tags": [], "camera": null, "set": "street"}
	panel.merge(panels[panel_index], true)
	# Some panels are staged differently depending on a choice, such as how Nova was dealt with.
	for variant: Dictionary in panel.get("variants", []):
		if should_show_line(variant):
			panel.merge(variant, true)
			break
	lines = panel.lines.filter(should_show_line)
	line_index = clampi(first_line, 0, maxi(lines.size() - 1, 0))
	%Page.text = "%d / %d" % [panel_index + 1, panels.size()]
	# A video shows only its subtitles and title cards, with no labels on the picture.
	var is_video: bool = panel.get("video", false)
	if is_video and index == 0:
		%Page.text += "   ▶ plays by itself, click to go faster"
	# A set that couldn't be built shows the panel as a title card with its words on it.
	var has_set: bool = sets.get(panel.set) != null
	show_shot(panel.camera if has_set else null)
	fade_to_new_panel(old_picture)
	show_line()
	if panel.has("auto"):
		autoplay_left = panel.auto
	if not has_set:
		return
	use_set(panel.set)
	if panel.set == "street":
		dress_street(panel)
	if paused and camera_tween:
		camera_tween.pause()
	stage_cast(panel.cast)
	if RIM_COLORS.has(panel.set):
		add_rim_lights(RIM_COLORS[panel.set])
	place_props(panel.props)
	set_mood(panel.get("mood", ""))
	# A panel can be brightened or dimmed as a whole, and have its faces lit.
	var usual: float = SET_EXPOSURE.get(panel.set, MOOD_EXPOSURE.get(panel.get("mood", ""), 1.0))
	# The comic shader prints the picture 1.3 times brighter; this scales that.
	%View.material.set_shader_parameter("exposure", 1.3 * panel.get("exposure", usual))
	fill_light.light_energy = panel.get("fill", 0.0)
	show_tags(panel.tags, is_video)
	show_map_labels(panel, is_video)
	%Screen.visible = panel.has("overlay")
	%ScreenLabel.visible = not is_video
	%ScreenLabel.text = {"tv": "HELIX  ●  NEON HARBOR 1", "cctv": "●  REC    KETTLE ST 114    02:47:13"}.get(panel.get("overlay", ""), "")
	%Screen.material.set_shader_parameter("tint", Color(1, 0.2, 0.55, 0.25) if panel.get("overlay") == "cctv" else Color(1, 1, 1, 0.0))


func use_set(set_name: String) -> void:
	var wanted: Node3D = sets.get(set_name)
	if wanted == null:
		wanted = build_set(set_name)
		sets[set_name] = wanted
	if current_set == wanted:
		return
	if current_set:
		set_root.remove_child(current_set)
	set_root.add_child(wanted)
	current_set = wanted


## The garage and street change from panel to panel: lights, doors, the core,
## the terminal and the cameras across the road.
func dress_street(panel: Dictionary) -> void:
	for node in hidden_nodes:
		node.show()
	hidden_nodes.clear()
	var hide_paths: Array = panel.get("hide", []).duplicate()
	# Panels that roll the shutter up also need the new garage door out of the way.
	if hide_paths.has("Garage/ShutterRolled"):
		hide_paths.append("Garage/GarageDoor")
	for path: String in hide_paths:
		var node := current_set.get_node_or_null(path) as Node3D
		if node:
			node.hide()
			hidden_nodes.append(node)

	# "on": everything. "lamp": the work lamp only. "off": the garage is dark.
	# "blackout": the whole street has lost power.
	# The garage can be rebuilt for gameplay, so anything here may be missing and is skipped if so.
	var garage := current_set.get_node_or_null("Garage")
	var lights: String = panel.get("lights", "on")
	for light in current_set.find_children("*", "Light3D"):
		var keep := light.name in ["CoreLight", "GlyphLight", "BeaconGlow"] or light.name.begins_with("CameraGlow")
		var in_garage := garage != null and garage.is_ancestor_of(light)
		match lights:
			"on":
				light.visible = true
			"lamp":
				light.visible = keep or light.name in ["WorkLamp", "AlleyLamp"] or not in_garage
			"off":
				light.visible = keep or not in_garage
			"blackout":
				light.visible = keep

	var side_door := current_set.get_node_or_null("Garage/SideDoor") as Node3D
	if side_door:
		side_door.rotation_degrees.y = 100.0 if panel.get("door", "") == "open" else 0.0

	var core: String = panel.get("core", "on")
	var core_light := current_set.get_node_or_null("Garage/CoreLight") as OmniLight3D
	if core_light:
		core_light.visible = core != "dark"
		core_light.light_energy = 4.0 if core == "bright" else 1.5
		core_light.omni_range = 12.0 if core == "bright" else 5.0
	set_glow(materials.core, Color(0.6, 0.62, 0.66) if core == "dark" else KESTREL_COLOR, 0.0 if core == "dark" else 4.0)

	var screen: String = panel.get("screen", "")
	var screen_color := OVERCLOCK_COLOR if screen == "overclock" else KESTREL_COLOR
	set_glow(materials.terminal, Color.BLACK if screen == "off" else screen_color, 0.0 if screen == "off" else 1.5)
	var terminal_text := current_set.get_node_or_null("Garage/TerminalText") as Label3D
	if terminal_text:
		terminal_text.text = panel.get("screen_text", "KESTREL//TERM")

	var lens_color := Color.WHITE if panel.get("cameras", "") == "white" else OVERCLOCK_COLOR
	for i in 3:
		set_glow(materials["lens%d" % i], lens_color, 3.0)
		var glow := current_set.get_node_or_null("CameraGlow%d" % (i + 1)) as Light3D
		if glow:
			glow.light_color = lens_color


func set_glow(glow: StandardMaterial3D, color: Color, energy: float) -> void:
	glow.albedo_color = color
	glow.emission = color
	glow.emission_energy_multiplier = energy


static func should_show_line(line: Dictionary) -> bool:
	match line.get("if", ""):
		"won":
			return Game.last_place == 1
		"lost":
			return Game.last_place != 1
		"top3":
			return Game.last_place <= 3
		"not_top3":
			return Game.last_place > 3
	# Choices the player made, such as "flag:helped_dex" or "!flag:helped_dex".
	var condition: String = line.get("if", "")
	if condition.begins_with("flag:"):
		return Game.has_flag(condition.trim_prefix("flag:"))
	if condition.begins_with("!flag:"):
		return not Game.has_flag(condition.trim_prefix("!flag:"))
	return true


## Points the camera from `shot[0]` at `shot[1]`. A panel with no shot is a black title card.
func show_shot(shot) -> void:
	%View.visible = shot != null
	%Card.visible = shot == null
	if shot == null:
		return
	var start := array_to_vector(shot[0])
	var focus := array_to_vector(shot[1])
	# A slow push towards the subject keeps the still panel alive. Video shots move further.
	var is_video: bool = panels[panel_index].get("video", false)
	var end := start.lerp(focus, 0.22 if is_video else 0.1)
	if camera_tween:
		camera_tween.kill()
	camera.look_at_from_position(start, focus)
	camera_tween = create_tween()
	# Easing out only, so the camera is already moving as the panel fades in.
	camera_tween.tween_property(camera, "position", end, 14.0 if is_video else 8.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## The picture on screen now, to fade out over the next panel.
## There is none before the first panel, on a title card, or without a screen (in tests).
func take_picture() -> Texture2D:
	if panel_index < 0 or %Card.visible or DisplayServer.get_name() == "headless":
		return null
	return ImageTexture.create_from_image(%View.get_child(0).get_texture().get_image())


## Cross-fades from the old picture. With no picture, the new panel fades up from black.
func fade_to_new_panel(old_picture: Texture2D) -> void:
	if fade_tween:
		fade_tween.kill()
	%View.modulate = Color.WHITE
	%Card.modulate = Color.WHITE
	old_view.visible = old_picture != null and %View.visible
	# A character card pauses the game, and the fade still has to finish behind it.
	fade_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if old_view.visible:
		old_view.texture = old_picture
		# A copy of the material keeps the old panel's exposure.
		old_view.material = %View.material.duplicate()
		old_view.modulate = Color.WHITE
		fade_tween.tween_property(old_view, "modulate:a", 0.0, FADE_TIME)
		fade_tween.tween_callback(old_view.hide)
	else:
		var shown: Control = %Card if %Card.visible else %View
		shown.modulate = Color.BLACK
		fade_tween.tween_property(shown, "modulate", Color.WHITE, FADE_TIME)


## Puts the panel's people on set, each in a pose, facing a point.
## Anyone introduced in this panel gets their name floating over their head.
## People in a walking pose walk a few steps the way they face, then stop, so nobody
## walks on the spot or seems to drift backwards as the camera moves in.
func stage_cast(cast: Array) -> void:
	for actor in %Actors.get_children():
		actor.free()
	for info: Dictionary in cast:
		if not ACTORS.has(info.get("who", "")):
			push_warning("Unknown cutscene actor: %s" % info.get("who", ""))
			continue
		var person: PersonScript = load(ACTORS[info.who]).instantiate()
		var pose: String = info.get("pose", "Idle")
		person.idle_animation = pose
		# Someone seated on a stool or crate that is already there gets no chair.
		person.bring_chair = info.get("chair", true)
		# People keep their pose while a character card pauses the game in front of them.
		person.process_mode = Node.PROCESS_MODE_ALWAYS
		%Actors.add_child(person)
		person.position = array_to_vector(info.at)
		var look := Vector3(info.look[0], person.position.y, info.look[1])
		var body_scale: float = info.get("scale", 1.0)
		# People face -Z, so looking_at turns them towards the point.
		person.basis = Basis.looking_at(look - person.position).scaled(Vector3.ONE * body_scale)
		if pose.begins_with("Walk"):
			var distance: float = info.get("walk", 2.0)
			var ahead := -person.basis.z.normalized() * distance * body_scale
			var steps := person.create_tween()
			steps.tween_property(person, "position", person.position + ahead, distance / PersonScript.WALK_SPEED)
			steps.tween_callback(person.play_loop.bind("Idle"))
		if info.has("implant"):
			add_implant(person, info.implant[0], Color.html(info.implant[1]))
		if info.has("label"):
			var label := Label3D.new()
			label.text = info.label
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.no_depth_test = true
			label.fixed_size = true
			label.pixel_size = 0.0016
			label.font_size = 32
			label.outline_size = 10
			label.modulate = SPEAKER_COLORS.get(info.label.get_slice(" ", 0), Color.WHITE)
			label.position = Vector3(0, 2.15, 0)
			person.add_child(label)


## A Helix eye or prosthetic hand that glows in `color`.
func add_implant(person: PersonScript, part: String, color: Color) -> void:
	if part == "eye":
		var eye: float = PersonScript.EYE_HEIGHT[person.female]
		person.attach("Head", person.sphere(0.017), color, Vector3(0.033, eye, 0.095), Vector3.ZERO, Vector3.ONE, true)
		return
	# The white plates of a Helix hand and wrist, with lights on the joints.
	var white := Color(0.93, 0.93, 0.96)
	person.attach("lowerarm_r", person.cylinder(0.05, 0.22), white, Vector3(-0.62, 1.44, -0.07), Vector3(0, 0, PI / 2))
	person.attach("hand_r", person.box(Vector3(0.11, 0.055, 0.11)), white, Vector3(-0.79, 1.44, -0.07))
	person.attach("lowerarm_r", person.cylinder(0.056, 0.035), color, Vector3(-0.71, 1.44, -0.07), Vector3(0, 0, PI / 2), Vector3.ONE, true)
	person.attach("hand_r", person.sphere(0.035), color, Vector3(-0.79, 1.48, -0.07), Vector3.ZERO, Vector3.ONE, true)


## A light just behind each person, as seen from the camera.
func add_rim_lights(color: Color) -> void:
	for person: Node3D in %Actors.get_children():
		var away := person.position - camera.position
		away.y = 0.0
		away = away.normalized()
		var light := OmniLight3D.new()
		light.light_color = color
		light.light_energy = 3.0
		light.omni_range = 2.2
		light.position = person.position + away * 0.5 + away.cross(Vector3.UP) * 0.35 + Vector3(0, 1.7, 0)
		%Actors.add_child(light)


func place_props(props: Array) -> void:
	for info: Dictionary in props:
		var prop := Props.make(info)
		if prop:
			%Actors.add_child(prop)


## Lighting for the panel's mood, over the set's own lighting.
func set_mood(mood: String) -> void:
	camera.environment = null
	if mood == "":
		return
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	environment.sky.sky_material = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# ACES with a high white point keeps white daylight scenes from burning out to blank white.
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_white = 6.0
	environment.glow_enabled = true
	environment.glow_hdr_threshold = 1.5
	# Soft shading where things meet, so people and furniture don't seem to float.
	environment.ssao_enabled = true
	environment.fog_enabled = true
	environment.fog_density = 0.004
	match mood:
		"day":
			# The Helix ad: perfect soft daylight.
			sky.sky_top_color = Color(0.35, 0.6, 0.95)
			sky.sky_horizon_color = Color(0.85, 0.9, 1)
			environment.ambient_light_color = Color(0.9, 0.92, 1)
			environment.ambient_light_energy = 0.5
			environment.fog_light_color = Color(0.85, 0.9, 1)
			environment.fog_density = 0.002
			%Actors.add_child(Props.make({"kind": "sun", "at": [0, 0, 0]}))
		"red":
			# Overclock takes over: a red-magenta night.
			sky.sky_top_color = Color(0.03, 0.0, 0.06)
			sky.sky_horizon_color = Color(0.35, 0.02, 0.18)
			environment.ambient_light_color = Color(0.75, 0.3, 0.65)
			environment.ambient_light_energy = 0.6
			environment.fog_light_color = Color(0.3, 0.02, 0.16)
			environment.fog_density = 0.006
		"fire":
			# A night sky, glowing orange low down where the fires are.
			sky.sky_top_color = Color(0.015, 0.02, 0.05)
			sky.sky_horizon_color = Color(0.45, 0.14, 0.04)
			environment.ambient_light_color = Color(0.7, 0.45, 0.4)
			environment.ambient_light_energy = 0.55
			environment.fog_light_color = Color(0.25, 0.09, 0.05)
			environment.fog_density = 0.006
		"flux":
			# Black, so only glowing things show: the Flux veins, the plaque.
			environment.background_mode = Environment.BG_COLOR
			environment.background_color = Color.BLACK
			environment.ambient_light_color = Color(0.2, 0.25, 0.35)
			environment.ambient_light_energy = 0.3
			environment.fog_enabled = false
		"night":
			# Night under floodlights: a dark sky, with no coloured fog.
			sky.sky_top_color = Color(0.01, 0.012, 0.025)
			sky.sky_horizon_color = Color(0.05, 0.06, 0.09)
			sky.ground_horizon_color = Color(0.05, 0.06, 0.09)
			environment.ambient_light_color = Color(0.3, 0.33, 0.4)
			environment.ambient_light_energy = 0.6
			environment.fog_light_color = Color(0.05, 0.06, 0.08)
			environment.fog_density = 0.006
		"kettle":
			# Under the Crown's deck: no sky at all, wet and dark, lit by neon.
			environment.background_mode = Environment.BG_COLOR
			environment.background_color = Color(0.01, 0.012, 0.02)
			environment.ambient_light_color = Color(0.25, 0.28, 0.38)
			environment.ambient_light_energy = 0.4
			environment.fog_light_color = Color(0.04, 0.05, 0.07)
			environment.fog_density = 0.01
		"crown":
			# The Crown: endless clean daylight.
			sky.sky_top_color = Color(0.3, 0.55, 0.95)
			sky.sky_horizon_color = Color(0.62, 0.78, 0.95)
			environment.ambient_light_color = Color(0.92, 0.95, 1)
			environment.ambient_light_energy = 0.3
			environment.fog_light_color = Color(0.6, 0.75, 0.92)
			environment.fog_density = 0.0004
			%Actors.add_child(Props.make({"kind": "sun", "at": [0, 0, 0]}))
		"forge":
			environment.background_mode = Environment.BG_COLOR
			environment.background_color = Color(0.03, 0.015, 0.01)
			environment.ambient_light_color = Color(0.55, 0.32, 0.15)
			environment.ambient_light_energy = 0.35
			environment.fog_light_color = Color(0.3, 0.14, 0.05)
			environment.fog_density = 0.012
		"mine":
			environment.background_mode = Environment.BG_COLOR
			environment.background_color = Color.BLACK
			environment.ambient_light_color = Color(0.3, 0.24, 0.18)
			environment.ambient_light_energy = 0.25
			environment.fog_light_color = Color(0.06, 0.05, 0.04)
			environment.fog_density = 0.03
		"lab":
			environment.background_mode = Environment.BG_COLOR
			environment.background_color = Color(0.9, 0.93, 0.97)
			environment.ambient_light_color = Color(0.95, 0.97, 1)
			environment.ambient_light_energy = 0.8
			environment.fog_enabled = false
			%Actors.add_child(Props.make({"kind": "sun", "at": [0, 0, 0]}))
		"cold":
			sky.sky_top_color = Color(0.02, 0.03, 0.06)
			sky.sky_horizon_color = Color(0.12, 0.15, 0.22)
			environment.ambient_light_color = Color(0.35, 0.4, 0.55)
			environment.ambient_light_energy = 0.6
			environment.fog_light_color = Color(0.1, 0.12, 0.18)
			environment.fog_density = 0.01
		"dawn":
			sky.sky_top_color = Color(0.3, 0.35, 0.5)
			sky.sky_horizon_color = Color(0.85, 0.6, 0.55)
			environment.ambient_light_color = Color(0.7, 0.72, 0.85)
			environment.ambient_light_energy = 1.0
			environment.fog_light_color = Color(0.6, 0.6, 0.7)
	camera.environment = environment


## Name cards in the top right corner of the panel: who someone is, the first time we see them.
## Name tags: a character card the first time a main character appears,
## or a small label in the corner for everyone else.
func show_tags(tags: Array, is_video: bool) -> void:
	for card in %Tags.get_children():
		card.free()
	for tag in tags:
		if CharacterCardScript.has_card(tag.name):
			var character_card := CharacterCardScript.show_once(self, tag.name)
			if character_card:
				await character_card.closed
			continue
		if is_video:
			continue
		var card := Label.new()
		card.text = "%s\n%s" % [tag.name, tag.role] if tag.role != "" else tag.name
		card.add_theme_font_size_override("font_size", 20)
		card.add_theme_color_override("font_color", SPEAKER_COLORS.get(tag.name.get_slice(" ", 0), Color.WHITE))
		card.add_theme_color_override("font_outline_color", Color.BLACK)
		card.add_theme_constant_override("outline_size", 8)
		card.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		%Tags.add_child(card)


## Map labels drawn over the panel, such as which half of the city is which.
func show_map_labels(panel: Dictionary, is_video: bool) -> void:
	for label in %MapLabels.get_children():
		label.free()
	if is_video:
		return
	var texts: Array = panel.get("map_labels", [])
	var spots: Array = panel.get("label_at", [])
	for i in mini(texts.size(), spots.size()):
		var label := Label.new()
		label.text = "▸ " + texts[i]
		label.add_theme_font_size_override("font_size", 26)
		label.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 10)
		label.position = Vector2(spots[i][0], spots[i][1]) * %MapLabels.size
		%MapLabels.add_child(label)


static func array_to_vector(values: Array) -> Vector3:
	return Vector3(values[0], values[1], values[2])


func show_line() -> void:
	%Caption.hide()
	%Speech.hide()
	%Back.disabled = panel_index == 0 and line_index == 0
	autoplay_left = 0.0
	voice.stop()
	if panels[panel_index].get("video", false):
		play_voice()
		autoplay_left = reading_time()
	# A title card shows all its words at once.
	if %Card.visible:
		var words := PackedStringArray()
		for line: Dictionary in lines:
			var speaker: String = line.get("speaker", "")
			var spoken := speaker not in CAPTION_SPEAKERS and speaker not in ["TITLE", "SUBTITLE", ""]
			words.append("%s: %s" % [speaker, line.text] if spoken else line.text)
		%CardText.text = "\n".join(words)
		# Long words on a card are set smaller, and the line under the title is left out.
		var is_long: bool = %CardText.text.length() > 60
		%CardText.add_theme_font_size_override("font_size", 28 if is_long else 40)
		%CardLine.visible = not is_long
		return
	if lines.is_empty():
		return
	var speaker: String = lines[line_index].speaker
	var words: String = lines[line_index].text
	if speaker in CAPTION_SPEAKERS:
		%Caption.show()
		%CaptionText.text = words
	else:
		%Speech.show()
		%Speaker.text = speaker
		%Speaker.modulate = SPEAKER_COLORS.get(speaker.get_slice(" ", 0), Color.WHITE)
		%SpeechText.text = words


## How long a video line stays up before the next one comes: long enough to read.
## Videos play by themselves, and clicking still moves on sooner.
func reading_time() -> float:
	var words := 0
	if %Card.visible:
		for line in lines:
			words += line.text.length()
	elif not lines.is_empty():
		words = lines[line_index].text.length()
	var wait := clampf(1.5 + words * 0.055, 3.0, 12.0)
	# A line read aloud stays up until the voice has finished.
	if voice.playing:
		wait = maxf(wait, voice.stream.get_length() + 0.6)
	return wait


## Stops or restarts the video's timer and the slow camera move.
func toggle_pause() -> void:
	paused = not paused
	voice.stream_paused = paused
	%Pause.text = "RESUME ▶" if paused else "PAUSE"
	if camera_tween:
		if paused:
			camera_tween.pause()
		else:
			camera_tween.play()


## Plays the recording of the current line, if it has one (see tools/make_voices.py).
func play_voice() -> void:
	if lines.is_empty():
		return
	# A title card shows all its lines at once, so any of them may be the one read aloud.
	for line: Dictionary in lines if %Card.visible else [lines[line_index]]:
		var path: String = line.get("voice", "")
		if path != "" and ResourceLoader.exists(path):
			voice.stream = load(path)
			voice.play()
			voice.stream_paused = paused


func advance() -> void:
	wants_skip = false
	%Hint.text = ""
	if line_index + 1 < lines.size() and not %Card.visible:
		line_index += 1
		show_line()
	elif panel_index + 1 < panels.size():
		open_panel(panel_index + 1, 0)
	else:
		leave()


func go_back() -> void:
	wants_skip = false
	%Hint.text = ""
	if line_index > 0 and not %Card.visible:
		line_index -= 1
		show_line()
	elif panel_index > 0:
		# Opens the previous panel on its last line.
		open_panel(panel_index - 1, 999)


## Fades to black, then moves on with the story.
func leave() -> void:
	if leaving:
		return
	leaving = true
	voice.stop()
	set_process(false)
	set_process_unhandled_input(false)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	tween.tween_callback(finish)


func finish() -> void:
	voice.stop()
	# Stops autoplay from finishing a second time while the next scene loads.
	set_process(false)
	set_process_unhandled_input(false)
	if Game.lead_in != "":
		Game.finish_lead_in()
	else:
		Game.complete_step()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if wants_skip:
			leave()
		else:
			wants_skip = true
			%Hint.text = "press Esc again to skip the cutscene"
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		toggle_pause()
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var right_clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT
	if clicked or event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		advance()
	elif right_clicked or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_text_backspace"):
		get_viewport().set_input_as_handled()
		go_back()
