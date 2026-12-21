class_name Place
extends Node3D
## A place the player can walk around, built from its entry in story/places.json:
## a room or an open yard with solid floor and walls, props, signs, lights, people to
## talk to, things to examine, scenes that play when the player walks somewhere, and a
## way back to Kettle Street. Every act's places use this one scene, so a new place is
## new data, not new code.

const PLACES_PATH := "res://story/places.json"
const CHARACTER_FOLDER := "res://characters/%s.tscn"
const PROPS := preload("res://cutscene/cutscene_props.gd")
const NIGHT := preload("res://levels/night_environment.tres")
## How tall the invisible walls around an open-air place are.
const WALL_HEIGHT := 4.0

var data: Dictionary
var people := {}
var scenes_waiting: Array = []

@onready var player: Player = $Player


## Every place, by id.
static func load_places() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PLACES_PATH))


## Whether a place can be visited at this point in the story.
static func is_open(place: Dictionary, game: Node) -> bool:
	var open: Dictionary = place.get("open", {})
	if open.get("race_only", false):
		return game.current_step().kind == "race"
	if game.story_step < open.get("from_step", 0) or game.story_step >= open.get("before_step", 999):
		return false
	return open.get("after_flag", "") == "" or game.has_flag(open.after_flag)


func _ready() -> void:
	Messages.clear()
	data = load_places()[Game.place_id]
	build_room()
	for prop: Dictionary in data.get("props", []):
		add_prop(prop)
	for sign_info: Dictionary in data.get("signs", []):
		add_sign(sign_info)
	for light: Dictionary in data.get("lights", []):
		add_light(light)
	for person: Dictionary in data.get("people", []):
		add_person(person)
	for look: Dictionary in data.get("looks", []):
		var spot := add_spot(look.at, look.prompt)
		spot.first_look = PackedStringArray(look.lines)
	for scene: Dictionary in data.get("scenes", []):
		if not Game.has_flag(scene.flag):
			scenes_waiting.append(scene)
	if data.has("race_at"):
		add_spot(data.race_at.at, data.race_at.prompt).interacted.connect(_on_race)
	add_spot(data.exit.at, data.exit.prompt).interacted.connect(leave)

	player.position = to_vector(data.spawn)
	player.rotation.y = deg_to_rad(data.get("facing", 0.0))
	$ChaseCamera.look_yaw = player.rotation.y
	Game.objective = data.get("next", "")
	$Hud/Name.text = data.name
	$Hud/Next.text = "NEXT:  " + Game.objective


func _process(_delta: float) -> void:
	if scenes_waiting.is_empty() or Messages.is_busy() or not player.can_move:
		return
	for scene: Dictionary in scenes_waiting:
		var spot := to_vector(scene.at)
		if Vector2(player.global_position.x - spot.x, player.global_position.z - spot.z).length() < scene.radius:
			scenes_waiting.erase(scene)
			play_scene(scene)
			return


## Shows anyone new on a character card, then plays the scene's lines.
func play_scene(scene: Dictionary) -> void:
	Game.set_flag(scene.flag)
	player.can_move = false
	for card_name: String in scene.get("cards", []):
		var card := CharacterCard.show_once(self, card_name)
		if card:
			await card.closed
	Messages.play_conversation(scene.lines)
	await Messages.conversation_finished
	for id: String in scene.get("hide_after", []):
		people[id].hide()
		people[id].process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = true
	Messages.say("KESTREL: " + Game.objective)


## The floor, and walls with a ceiling indoors. Open-air places get invisible walls instead.
func build_room() -> void:
	var size := to_vector(data.size)
	var outdoor: bool = data.get("outdoor", false)
	var environment := WorldEnvironment.new()
	if outdoor:
		environment.environment = NIGHT
	else:
		environment.environment = Environment.new()
		environment.environment.background_mode = Environment.BG_COLOR
		environment.environment.background_color = Color.BLACK
		environment.environment.glow_enabled = true
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.html(data.ambient[0])
	environment.environment.ambient_light_energy = data.ambient[1]
	add_child(environment)

	add_box(Vector3(size.x, 0.2, size.z), Vector3(0, -0.1, 0), Color.html(data.floor))
	var height := WALL_HEIGHT if outdoor else size.y
	var wall_color := Color.html(data.get("walls", "#000000"))
	var half := size / 2.0
	for side: float in [-1.0, 1.0]:
		var long_wall := add_box(Vector3(size.x, height, 0.2), Vector3(0, height / 2.0, side * (half.z + 0.1)), wall_color)
		var short_wall := add_box(Vector3(0.2, height, size.z), Vector3(side * (half.x + 0.1), height / 2.0, 0), wall_color)
		long_wall.get_node("Mesh").visible = not outdoor
		short_wall.get_node("Mesh").visible = not outdoor
	if not outdoor:
		add_box(Vector3(size.x, 0.2, size.z), Vector3(0, size.y + 0.1, 0), wall_color.darkened(0.3))


func add_prop(prop: Dictionary) -> void:
	var color := Color.html(prop.get("color", "#808080"))
	if prop.has("car"):
		var car: Node3D = PROPS.car(prop)
		add_child(car)
		car.position = to_vector(prop.at)
		car.rotation.y = deg_to_rad(prop.get("yaw", 0.0))
	elif prop.has("grid"):
		# A block of the same box repeated: rows of headstones, a row of lights.
		for column in prop.count[0]:
			for row in prop.count[1]:
				var at := to_vector(prop.from) + to_vector(prop.step) * Vector3(column, 1, row)
				add_box(to_vector(prop.grid), at, color, prop.get("glow", false), prop.get("solid", true))
	else:
		add_box(to_vector(prop.box), to_vector(prop.at), color, prop.get("glow", false), prop.get("solid", true))


## A coloured box, solid unless told otherwise. Glowing boxes light up in their own colour.
func add_box(size: Vector3, at: Vector3, color: Color, glow := false, solid := true) -> Node3D:
	var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
	holder.position = at
	var mesh := MeshInstance3D.new()
	mesh.name = "Mesh"
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.7
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.0
	box.material = material
	mesh.mesh = box
	holder.add_child(mesh)
	if solid:
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
		holder.add_child(shape)
	add_child(holder)
	return holder


func add_sign(info: Dictionary) -> void:
	var label := Label3D.new()
	label.text = info.text
	label.position = to_vector(info.at)
	label.rotation.y = deg_to_rad(info.get("yaw", 0.0))
	label.pixel_size = info.get("size", 0.01)
	label.font_size = 64
	label.modulate = Color.html(info.get("color", "#ffffff"))
	label.outline_size = 0
	add_child(label)


func add_light(info: Dictionary) -> void:
	var light := OmniLight3D.new()
	light.position = to_vector(info.at)
	light.light_color = Color.html(info.color)
	light.light_energy = info.energy
	light.omni_range = info.range
	add_child(light)


## A character from characters/, with any changes the place asks for, and [E] to talk.
func add_person(info: Dictionary) -> void:
	var person: Person = load(CHARACTER_FOLDER % info.scene).instantiate()
	for property: String in info.get("set", {}):
		var value: Variant = info.set[property]
		person.set(property, Color.html(value) if value is String and value.begins_with("#") else value)
	person.solid = true
	if info.has("pose"):
		person.idle_animation = info.pose
	person.position = to_vector(info.at)
	person.rotation.y = deg_to_rad(info.get("yaw", 0.0))
	add_child(person)
	people[info.id] = person
	var lines: Array = info.talk
	if Game.story_step >= 4 and info.has("talk_after_qualifier"):
		lines = info.talk_after_qualifier
	var spot := add_spot(info.at, "Talk to " + info.id.capitalize())
	spot.position.y = 1.0
	spot.first_look = PackedStringArray(lines)
	spot.later_look = PackedStringArray(info.get("talk_again", []))


## Something to use with [E].
func add_spot(at: Array, prompt: String) -> Interactable:
	var spot := Interactable.new()
	spot.prompt = prompt
	spot.collision_layer = 8
	spot.collision_mask = 0
	spot.monitoring = false
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = 1.0
	spot.add_child(shape)
	spot.position = to_vector(at)
	add_child(spot)
	return spot


func _on_race() -> void:
	if Game.current_step().kind == "race":
		Game.start_event()
	else:
		Messages.say("ROOK: No race tonight, Spark.")


func leave() -> void:
	Game.arrive_at = data.exit.spot
	Loading.go_to(Game.HUB)


static func to_vector(values: Array) -> Vector3:
	return Vector3(values[0], values[1], values[2])
