extends Node3D
## Act 2, "Hunted": Hex corners Jax on the street at night. Hex can't be beaten, so the
## goal is to stay alive for 90 seconds until Holloway's patrol arrives. If Jax gets low,
## Hex stands back and talks; at a quarter health Jax is knocked down and the clock runs out.

const ARENA := preload("res://levels/arena/arena.gd")
const SURVIVE_TIME := 90.0
const LOW_HEALTH := 35.0
const KNOCKED_DOWN_HEALTH := 25.0
## Hex says one of these every few swings.
const TAUNTS := [
	"HEX: You favour your left. Everyone in a garage favours their left.",
	"HEX: That was good. Do it again.",
	"HEX: It told me you were clever. It didn't say you'd be fun.",
]
## What the radio says as the clock runs down: seconds left, then the line.
const COUNTDOWN_LINES := [
	[60.0, "KESTREL: Sixty. Don't trade blows. It's faster than you."],
	[30.0, "KESTREL: Thirty. Use your heavy hits to keep it back. I'm guessing. It hates being guessed at."],
	[10.0, "HOLLOWAY: Kettle, this is Holloway. Ten seconds. Don't die before the paperwork."],
]

var time_left := SURVIVE_TIME
var started := false
var over := false
var knocked_down := false
var hex: Enemy
var player: Player
var fighter: Node
var taunts_said := 0
var countdown_said := 0
var free_tokens := 1

@onready var hud: CanvasLayer = $FightHud


func _ready() -> void:
	player = ARENA.set_up_suit_fight(self, Vector3(8, 0.4, 8), PI / 2.0)
	fighter = player.get_node("Fighter")
	fighter.health_changed.connect(_on_health_changed)
	fighter.heat_changed.connect(hud.show_heat)
	fighter.parried_hit.connect(Messages.say.bind("HEX: Ah."))
	fighter.dodged_hit.connect(_on_dodged)
	hud.continue_pressed.connect(Game.complete_step)
	hud.retry_pressed.connect(get_tree().reload_current_scene)

	hud.show_message("SURVIVE 90 SECONDS.\nYou can't beat Hex. Stay alive until Holloway arrives.", 5.0)
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	await get_tree().create_timer(3.0).timeout
	Messages.say("KESTREL: Don't try to win. Dodge, block, run. Every second counts.")
	hex = Enemy.create("hex")
	hex.arena = self
	hex.player = player
	add_child(hex)
	hex.global_position = Vector3(-2, 0.3, 8)
	hud.show_boss("HEX", 1.0)
	started = true


func _process(delta: float) -> void:
	if not started or over:
		return
	time_left = maxf(0.0, time_left - delta)
	hud.show_objective("SURVIVE  %d" % ceili(time_left))
	if countdown_said < COUNTDOWN_LINES.size() and time_left <= COUNTDOWN_LINES[countdown_said][0]:
		Messages.say(COUNTDOWN_LINES[countdown_said][1])
		countdown_said += 1
	if hex.attacks_made >= (taunts_said + 1) * 3 and taunts_said < TAUNTS.size():
		Messages.say(TAUNTS[taunts_said])
		taunts_said += 1
	if time_left <= 0.0:
		survive()


func _on_health_changed(health: float, max_health: float) -> void:
	hud.show_health(health, max_health)
	if not started or over:
		return
	if health <= KNOCKED_DOWN_HEALTH and not knocked_down:
		# Down, but not out: Hex stops, and the patrol is nearly here.
		knocked_down = true
		fighter.damage_taken_scale = 0.0
		hex.start("wait")
		hex.set_physics_process(false)
		time_left = minf(time_left, 4.0)
		Messages.say("HEX: Stay down. I've learned enough for tonight.")
	elif health <= LOW_HEALTH and hex.state == "chase":
		hex.start("wait")
		Messages.say("HEX: Get up. I'm not finished learning.")


func _on_dodged() -> void:
	if randf() < 0.4:
		Messages.say("HEX: Fast. Not fast enough.")


## The patrol arrives and Hex leaps away up the side of a building.
func survive() -> void:
	over = true
	hud.hide_boss()
	hud.show_objective("")
	Messages.say("HEX: Next time, no witnesses.")
	hex.set_physics_process(false)
	var leap := create_tween()
	leap.tween_property(hex, "global_position", hex.global_position + Vector3(0, 14, -10), 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	leap.tween_callback(hex.hide)
	await get_tree().create_timer(2.0).timeout
	Messages.say("HOLLOWAY: What the hell was that?")
	Messages.say("JAX: Someone who used to race.")
	await get_tree().create_timer(4.0).timeout
	hud.show_results("SURVIVED", "Holloway's patrol arrived. Hex learned your moves. Kestrel built something from the fight: a Volt Jammer.", "+Volt Jammer", true)


## Only one attack at a time from Hex, so the player can read it.
func take_attack_token() -> bool:
	if free_tokens <= 0:
		return false
	free_tokens -= 1
	return true


func return_attack_token() -> void:
	free_tokens = 1
