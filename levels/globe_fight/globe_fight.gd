extends Node3D
## Act 5, the final boss, phase 1: "The Garage". Overclock fights through constructs built
## from Jax's memories: hunters, then a Vey construct. A Hex construct joins Vey unless
## Corin is awake, and every ally Jax woke takes some of the hits.

const ARENA := preload("res://levels/arena/arena.gd")
const ATTACK_TOKENS := 2
## Constructs glow in Overclock's colours: drawn in light, not built.
const CONSTRUCT_BODY := Color(0.05, 0.05, 0.08)
const CONSTRUCT_LINES := Color(1, 0.1, 0.55)
const ACT_5 := preload("res://story/act5/steps.gd")
## What awake allies shout as the waves come, by the flag that says they're awake.
const ALLY_BARKS := {
	"rook_awake": "ROOK: Invoice incoming!",
	"nova_awake": "NOVA: On your six!",
	"corin_awake": "CORIN: It's slow on the right. It always was.",
	"route_signal": "KESTREL: Squad, Jax's target. Now.",
}

const WAVES := [
	{
		"enemies": ["trooper", "trooper", "trooper", "trooper"],
		"objective": "Break the hunter constructs (1 of 3)",
		"lines": ["OVERCLOCK: I've seen every fight you've had. I know your left.", "JAX: Everyone in a garage favours their left."],
	},
	{
		"enemies": ["shock", "shock", "trooper", "trooper"],
		"objective": "More constructs through the shutter (2 of 3)",
		"lines": ["OVERCLOCK: You don't have to do this. Nobody is hurt in here.", "KESTREL: Charged shots. When they glow, move."],
	},
	{
		"enemies": ["vey"],
		"objective": "Break the Vey construct (3 of 3)",
		"lines": ["OVERCLOCK: You remember him. So do I. I remember everything you remember."],
	},
]

var wave := -1
var enemies_left := 0
var free_tokens := ATTACK_TOKENS
var vey: Enemy
var hex: Enemy
var fight_over := false
var player: Player
var fighter: Node
var allies_awake := 0
## Losses this session. After two, the allies take more of the load.
static var losses := 0

@onready var hud: CanvasLayer = $FightHud


func _ready() -> void:
	player = ARENA.set_up_suit_fight(self, Vector3(0, 0.4, -9), PI)
	fighter = player.get_node("Fighter")
	fighter.health_changed.connect(hud.show_health)
	fighter.heat_changed.connect(hud.show_heat)
	fighter.defeated.connect(lose)
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.continue_pressed.connect(Game.complete_step)
	strip_the_garage()

	allies_awake = ACT_5.ALLIES.filter(Game.has_flag).size()
	# Every woken ally takes part of the load. After two losses, they take more.
	fighter.damage_taken_scale = maxf(0.4, 1.0 - allies_awake * 0.06)
	if losses >= 2:
		fighter.damage_taken_scale *= 0.6

	hud.show_message("CONSTRUCTS\nSame controls as every fight. Lock on with the camera.\nEvery ally you woke fights beside you.", 5.0)
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	if losses >= 2:
		Messages.say("KESTREL: We've got you. Again.")
	elif allies_awake > 0:
		Messages.say("KESTREL: %d of them came with you. You're not fighting this alone." % allies_awake)
	await get_tree().create_timer(3.0).timeout
	next_wave()


## The garage peeled back to lines: dark, with a grid of light on the floor.
func strip_the_garage() -> void:
	for light in find_children("*", "Light3D", true, false):
		light.light_energy *= 0.35
	for i in 9:
		add_line(Vector3(16, 0.02, 0.05), Vector3(0, 0.17, -5 - i * 1.5), Color(0, 0.9, 1))
		add_line(Vector3(0.05, 0.02, 13), Vector3(-6 + i * 1.5, 0.17, -11), CONSTRUCT_LINES)
	var glow := OmniLight3D.new()
	glow.light_color = CONSTRUCT_LINES
	glow.light_energy = 2.0
	glow.omni_range = 14.0
	glow.position = Vector3(0, 3, -10)
	add_child(glow)


func add_line(size: Vector3, at: Vector3, color: Color) -> void:
	var line := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 3.0
	box.material = material
	line.mesh = box
	line.position = at
	add_child(line)


func next_wave() -> void:
	wave += 1
	if wave >= WAVES.size():
		return
	var info: Dictionary = WAVES[wave]
	if wave > 0:
		fighter.heal(fighter.MAX_HEALTH / 3.0)
	hud.show_objective(info.objective)
	for line: String in info.lines:
		Messages.say(line)
	say_ally_bark()
	var kinds: Array = info.enemies
	enemies_left = kinds.size()
	for i in kinds.size():
		var enemy := spawn(kinds[i], i, kinds.size())
		if enemy.kind == "vey":
			vey = enemy
			hud.show_boss("VEY CONSTRUCT", 1.0)
	if wave == WAVES.size() - 1:
		if Game.has_flag("corin_awake"):
			Messages.say("CORIN: No Hex construct. It can't draw me twice. I'm with you, Jax.")
		else:
			# The Hex construct can't be broken. It falls apart when the Vey construct does.
			hex = spawn("hex", 1, 2)
			Messages.say("OVERCLOCK: And this one. You never beat it. Neither did I.")
			Messages.say("KESTREL: Ignore the Hex construct. Break Vey and the rest falls apart.")


func say_ally_bark() -> void:
	var barks := []
	for flag: String in ALLY_BARKS:
		if Game.has_flag(flag):
			barks.append(ALLY_BARKS[flag])
	if not barks.is_empty():
		Messages.say(barks[wave % barks.size()])


## Constructs come in through the open shutter, drawn in Overclock's colours.
func spawn(kind: String, index: int, count: int) -> Enemy:
	var enemy := Enemy.create(kind)
	enemy.arena = self
	enemy.player = player
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)
	var model: Person = enemy.get_node("Model")
	model.top_color = CONSTRUCT_BODY
	model.seam_color = CONSTRUCT_LINES
	var spread := (index - (count - 1) / 2.0) * 1.6
	enemy.global_position = Vector3(spread, 0.3, 3.0 + (index % 2) * 1.5)
	return enemy


func _process(_delta: float) -> void:
	if vey and vey.state != "dead":
		hud.show_boss("VEY CONSTRUCT", vey.health / vey.max_health)


func take_attack_token() -> bool:
	if free_tokens <= 0:
		return false
	free_tokens -= 1
	return true


func return_attack_token() -> void:
	free_tokens = mini(free_tokens + 1, ATTACK_TOKENS)


func vey_enraged() -> void:
	Messages.say("OVERCLOCK: Give it everything.")
	Messages.say("KESTREL: Its arm's running hot. Parry it and it'll lock.")


func _on_enemy_died(enemy: Enemy) -> void:
	if enemy == hex:
		return
	enemies_left -= 1
	if enemy == vey:
		win()
	elif enemies_left <= 0:
		await get_tree().create_timer(2.0).timeout
		next_wave()


func win() -> void:
	if fight_over:
		return
	fight_over = true
	hud.hide_boss()
	hud.show_objective("")
	if hex:
		hex.queue_free()
	player.can_move = false
	Messages.say("OVERCLOCK: Then we'll do this another way.")
	Messages.say("KESTREL: The floor's moving. It's unrolling into a track. Get to the car.")
	await get_tree().create_timer(3.0).timeout
	hud.show_results("CONSTRUCTS BROKEN", "The garage floor unrolls into a race track. Overclock is rewriting it as you watch.", "", true)


func lose() -> void:
	if fight_over:
		return
	fight_over = true
	losses += 1
	Messages.say("OVERCLOCK: Stay down, Jax. It's safer down there.")
	await get_tree().create_timer(2.5).timeout
	hud.show_results("SUIT DOWN", "KESTREL: Get up. They're still in there. Again?", "", false)
