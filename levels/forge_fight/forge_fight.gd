extends Node3D
## Act 3, "Old Bones": Hex finds Jax in the sealed forge. This time Jax can win a round.
## Hex fights as it did in Act 2, then speeds up at half health. At a fifth of its health
## it glows red-magenta, and only the purge sigil from the Guild journal finishes it:
## press [R] and trace the closed eye. Hex tears off its burning arm and escapes.

const PIT_FIGHT := preload("res://levels/pit_fight/pit_fight.gd")
const SUIT := preload("res://characters/jax_suit.tscn")
const MAGENTA := Color(1, 0.1, 0.55)
const AMBER := Color(1, 0.7, 0.25)
const HEX_HEALTH := 300.0

static var losses := 0

var hex: Enemy
var hex_glow: OmniLight3D
var player: Player
var fighter: Node
var free_tokens := 1
## 1: Hex tests Jax. 2: Hex adapts, at half health. 3: Hex runs hot, and the purge sigil works.
var phase := 0
var said_not_yet := false
var tracing := false
var over := false

@onready var hud: CanvasLayer = $FightHud


func _ready() -> void:
	player = PIT_FIGHT.set_up_place_fight(self, "sealed_forge", Vector3(0, 0.4, 6.5), 0.0, SUIT.instantiate())
	# A soft light over the floor, so Hex stands out from the dark walls.
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.85, 0.9, 1.0)
	fill.light_energy = 1.5
	fill.omni_range = 10.0
	fill.position = Vector3(0, 4, -1)
	add_child(fill)
	fighter = player.get_node("Fighter")
	fighter.health_changed.connect(hud.show_health)
	fighter.heat_changed.connect(hud.show_heat)
	fighter.defeated.connect(lose)
	fighter.parried_hit.connect(Messages.say.bind("HEX: Ah. Again."))
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.continue_pressed.connect(Game.complete_step)
	if losses >= 2:
		fighter.damage_taken_scale = 0.5
		Messages.say("KESTREL: I've given the suit more armour. You'll take half the damage this time.")

	hud.show_message("OLD BONES\nDefeat Hex. Burn its corrupt Flux with the purge sigil.", 4.0)
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	Messages.say("KESTREL: Don't use the purge sigil yet. It costs a lot of heat. Wait until Hex glows red-magenta.")
	await get_tree().create_timer(2.0).timeout
	hex = Enemy.create("hex")
	hex.arena = self
	hex.player = player
	add_child(hex)
	# In front of the forge, where Hex can reach Jax.
	hex.global_position = Vector3(0.5, 0.3, 2.8)
	hex.max_health = HEX_HEALTH
	hex.health = HEX_HEALTH
	hex_glow = OmniLight3D.new()
	hex_glow.light_color = MAGENTA
	hex_glow.light_energy = 0.0
	hex_glow.omni_range = 4.0
	hex_glow.position.y = 1.2
	hex.add_child(hex_glow)
	hud.show_boss("HEX", 1.0)
	phase = 1
	Messages.say("KESTREL: Same patterns. It's testing whether you learned.")


func _process(_delta: float) -> void:
	if over or phase == 0:
		return
	if phase == 3:
		hud.show_objective("PURGE IT: PRESS [R] AND TRACE THE EYE")
		return
	var fraction := hex.health / HEX_HEALTH
	hud.show_boss("HEX", fraction)
	hud.show_objective("DEFEAT HEX")
	if phase == 1 and fraction <= 0.5:
		phase = 2
		hex.move_speed = 5.0
		hex.windup_time = 0.45
		Messages.say("HEX: You like that one. I like it too, now.")
	elif phase == 2 and fraction <= 0.2:
		run_hot()


## Phase 3: Hex runs hot. Its corrupt Flux keeps it standing, so ordinary hits stop
## mattering and only the purge sigil can finish it.
func run_hot() -> void:
	phase = 3
	hex.health = 100000.0
	hud.show_boss("HEX", 0.2)
	hex_glow.light_energy = 3.0
	Sound.play("glitch", -2.0)
	Messages.say("KESTREL: Now! It's running hot. Press [R] and trace the eye!")
	Messages.show_tip("purge_sigil", "Press [R] and trace the purge sigil to burn corrupt Flux out of a machine or enemy. Costs heat.")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("reset_car") or over or phase == 0 or tracing:
		return
	if phase < 3:
		if not said_not_yet:
			said_not_yet = true
			Messages.say("KESTREL: Not yet. Wait until it glows.")
		return
	trace_purge()


func trace_purge() -> void:
	tracing = true
	var card: Node = Place.SIGIL_CARD.open_over(self, "purge", "KESTREL")
	var traced: bool = await card.finished
	tracing = false
	if traced:
		purge()


## The purge sigil lands: Hex's arm burns amber, and it escapes up a shaft.
func purge() -> void:
	over = true
	fighter.add_heat(40.0)
	hex_glow.light_color = AMBER
	hex_glow.light_energy = 6.0
	hex.start("wait")
	hex.set_physics_process(false)
	hud.hide_boss()
	hud.show_objective("")
	Messages.say("HEX: ...That's new.")
	await get_tree().create_timer(2.5).timeout
	Messages.say("Hex tears off its own burning arm and leaps up a shaft into the dark.")
	var leap := create_tween()
	leap.tween_property(hex, "global_position", hex.global_position + Vector3(0, 12, -3), 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	leap.tween_callback(hex.hide)
	await leap.finished
	Messages.say("KESTREL: Did it just...")
	Messages.say("JAX: Yeah.")
	Messages.say("AUREL: Your friend is very rude.")
	losses = 0
	await get_tree().create_timer(5.0).timeout
	hud.show_results("HEX DRIVEN OFF", "The purge sigil burned Hex's corrupt Flux. It ran, damaged and curious. The Guild's mark is yours now.", "+Purge Sigil", true)


func lose() -> void:
	if over:
		return
	over = true
	losses += 1
	hud.hide_boss()
	hud.show_objective("")
	hex.start("wait")
	Messages.say("HEX: Get up. Show me something new.")
	hud.show_results("DOWN", "Hex learned faster than you did, this time. Try again.", "", false)


## Only one attack at a time from Hex, so the player can read it.
func take_attack_token() -> bool:
	if free_tokens <= 0:
		return false
	free_tokens -= 1
	return true


func return_attack_token() -> void:
	free_tokens = 1
