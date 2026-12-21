extends "res://levels/puppet_fight/puppet_fight.gd"
## Act 4, Mission 6, "Siege", part two: Hex fight 3, on the roof of Helix Tower at dawn.
## Below half health, the next time Hex staggers the player can press [E] to say Hex's
## real name, Corin Ashe, and Hex hesitates. Near the end Hex drops to one knee, and the
## player chooses: [V] to purge Overclock out of Hex, or attack to finish it.

const START := Vector3(0, 0.3, 10)
const HEX_HEALTH := 360.0
const KNEEL_AT := 0.2
const HESITATE_TIME := 10.0

var hex: Enemy
## "fight", "name" (waiting for the name), "after_name", "kneeling" or "done".
var phase := "fight"
var name_wait := 0.0
var name_nudged := false


func _ready() -> void:
	squad_on = Game.has_flag("has_squad")
	set_up("tower_roof", START, 0.0)
	hud.show_message("THE ROOF\nStop Hex.", 4.0)
	hud.show_objective("Defeat Hex")
	player.can_move = false
	Messages.play_conversation(["HEX: Third time. I know everything you do.", "JAX: Not everything."])
	await Messages.conversation_finished
	player.can_move = true
	hex = spawn("hex", Vector3(0, 0.3, -4))
	hex.max_health = HEX_HEALTH
	hex.health = HEX_HEALTH


func _process(delta: float) -> void:
	super(delta)
	if hex == null or over:
		return
	hud.show_boss("HEX", maxf(hex.health, 0.0) / HEX_HEALTH)
	match phase:
		"fight":
			if hex.health < HEX_HEALTH * 0.5:
				phase = "name"
				give_name_clue()
		"name":
			update_name_prompt(delta)
		"after_name":
			if hex.health <= HEX_HEALTH * KNEEL_AT:
				kneel()


## Kestrel gives the clue, in full if the player never read the plaque.
func give_name_clue() -> void:
	if Game.has_flag("seen_corin_plaque"):
		Messages.say("KESTREL: Jax. The plaque. Number nine.")
	else:
		Messages.say("KESTREL: Jax. The Kettle memorial plaque. Nine names. One of them was a champion called Corin Ashe. Same racing number as Hex's chassis: 9.")
	Messages.show_tip("say_name", "When Hex staggers, press [E] to SAY THE NAME.")


## Once Hex staggers, it stops and the prompt shows until the player says the name.
func update_name_prompt(delta: float) -> void:
	if hex.state == "stagger" or hex.state == "locked":
		hex.release_token()
		hex.start("listening")
	if hex.state != "listening":
		return
	Messages.show_prompt("[E]  SAY THE NAME")
	name_wait += delta
	if name_wait > HESITATE_TIME and not name_nudged:
		name_nudged = true
		Messages.say("KESTREL: Jax, the name on the plaque. Number nine. Say it.")
	if Input.is_action_just_pressed("interact") and player.can_move:
		say_name()


func say_name() -> void:
	phase = "talking"
	Messages.show_prompt("")
	player.can_move = false
	Messages.play_conversation([
		"JAX: Corin. Corin Ashe.",
		"HEX: ...Don't.",
		"JAX: You crashed at Kettle in '41. Helix said you died.",
		"HEX: Helix said a lot of things.",
	])
	await Messages.conversation_finished
	Game.set_flag("said_hex_name")
	player.can_move = true
	phase = "after_name"
	hex.start("chase")
	hud.show_objective("Finish the fight")


## Hex drops to one knee. Purge it, or finish it.
func kneel() -> void:
	phase = "kneeling"
	hex.release_token()
	hex.start("kneeling")
	hex.model.set_pose("Crouch_Idle")
	hud.show_objective("[V] Purge Hex    ·    Attack to finish it")
	Messages.say("KESTREL: It's down. Jax... it's your call.")


func purge() -> void:
	if phase != "kneeling":
		super()
		return
	phase = "done"
	show_pulse(hex.global_position, 3.0)
	hex.remove_from_group("enemies")
	hex.state = "dead"
	Game.set_flag("hex_purged")
	Messages.say("HEX: ...")
	Messages.say("KESTREL: The red's gone out of its eye. Jax, it's breathing like a person.")
	win("HEX IS DOWN", "Hex drops to one knee and doesn't get up. Something in its face looks almost human.", "+Aether Shard")


func _on_enemy_died(enemy: Enemy) -> void:
	super(enemy)
	if enemy == hex and phase != "done":
		phase = "done"
		Game.set_flag("hex_killed")
		Messages.say("KESTREL: ...It's over. The eye core's out. It won't get up again.")
		win("HEX IS DOWN", "Jax tears out Hex's red eye core. Whatever Corin was, it's gone now.", "+Aether Shard")


func wave_cleared() -> void:
	pass
