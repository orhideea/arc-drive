extends "res://levels/puppet_fight/puppet_fight.gd"
## Act 4, Mission 1, "Mercy": the 9th floor of Helix Mercy, full of puppets. Teo the
## orderly teaches curing, a corridor of patients and staff comes next, then Pip, who
## can't be hurt, only cured: three gentle purges, with [E] held after each one.
## Then Jax gets everyone out by the stairwell they came in by.

const PIP := preload("res://characters/pip.tscn")
const START := Vector3(0, 0.3, 17)
const STAIRWELL_Z := 15.5
const PIP_CURES := 3
## Held longer than this, the purge is too hard for Pip's heart regulator.
const GENTLE_TAP := 0.6
const PUPPET_LINES := [
	"PUPPETS: Please return to your rooms.",
	"PUPPETS: You seem distressed. We can help with that.",
	"PUPPETS: Jax. You're bleeding. Let us look at that.",
	"PUPPETS: Visiting hours are over.",
]
const OUTFITS := [
	{"top_color": "#e8f6ff", "sleeve_color": "#e8f6ff", "bottom_color": "#e8f6ff"},
	{"top_color": "#9ad0e0", "sleeve_color": "#9ad0e0", "bottom_color": "#9ad0e0"},
	{"top_color": "#ffffff", "sleeve_color": "#ffffff", "bottom_color": "#c0c8d0"},
	{"top_color": "#c8e0ff", "sleeve_color": "#c8e0ff", "bottom_color": "#8090a0"},
]

## "teo", "corridor", "pip", then "out".
var stage := "teo"
var teo: Enemy
var pip: Enemy
var pip_cures := 0
var pip_cures_needed := PIP_CURES
var too_hard := 0
var purge_held_time := -1.0
var puppet_lines_said := 0


func _ready() -> void:
	set_up("mercy_infected", START, 0.0)
	hud.show_message("MERCY\nFind Pip. Hurt no one you don't have to.", 5.0)
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	await get_tree().create_timer(2.0).timeout
	start_teo()


## The first puppet: an orderly blocking the corridor, alone, not attacking.
func start_teo() -> void:
	hud.show_objective("Floor 9. Get past the orderly")
	teo = spawn("puppet", Vector3(0, 0.3, 10), {"top_color": "#3a8a6a", "sleeve_color": "#3a8a6a", "bottom_color": "#3a8a6a"})
	teo.move_speed = 0.0
	teo.damage = 0.0
	Messages.say("ROOK: Don't hit him! That's Teo, he does the night shift. He's a person, Jax.")
	Messages.say("KESTREL: His implant is the glow on his wrist. Hit it with the purge sigil, [V], and it goes quiet for a few seconds. Then hold [E] and I'll talk it down.")
	Messages.show_tip("purge", "Puppets are people. Purge pulse [V] stuns their implant; then hold [E] to cure. Or fight them. Your choice counts.")


func start_corridor() -> void:
	stage = "corridor"
	hud.show_objective("Find Pip. Cure or clear the puppets")
	Messages.say("ROOK: Ninth floor. Ninth. Why is it always the ninth floor?")
	var spots := [Vector3(-2.5, 0.3, 1), Vector3(2.5, 0.3, 0), Vector3(-1, 0.3, -4), Vector3(1.5, 0.3, -7)]
	for i in spots.size():
		spawn("puppet", spots[i], OUTFITS[i])


func start_pip() -> void:
	stage = "pip"
	hud.show_objective("Cure Pip  0 / %d" % PIP_CURES)
	pip = spawn("puppet", Vector3(0, 0.3, -16), {}, PIP)
	pip.max_health = 9999.0
	pip.health = 9999.0
	pip.damage = 0.0
	pip.move_speed = 1.2
	hud.show_boss("PIP", 1.0)
	for line: String in [
		"PIP: Rookie. You came. Stay. It's nice here.",
		"ROOK: Pip. Pip, it's me. Look at me, not at it.",
		"PIP: There's no \"it\". There's just us.",
		"KESTREL: Her regulator's under her collarbone, and it's keeping her heart going. Short pulses, Jax. Gently.",
	]:
		Messages.say(line)
	Messages.show_tip("pip", "TAP [V] to purge gently (3 times). Hold [E] between purges. Don't hold [V].")


func wave_cleared() -> void:
	await get_tree().create_timer(1.5).timeout
	if over:
		return
	fighter.heal(fighter.MAX_HEALTH / 3.0)
	match stage:
		"teo":
			start_corridor()
		"corridor":
			start_pip()


func cure(puppet: Enemy) -> void:
	if puppet == pip:
		cure_pip()
		return
	super(puppet)
	if puppet == teo:
		Game.set_flag("saved_teo")
		Messages.say("TEO: ...Why am I on the floor?")
		Messages.say("ROOK: Long story. Stay down, buddy.")
	else:
		Messages.say("ROOK: ...They're breathing. They're okay. Keep going.")


func _on_enemy_died(enemy: Enemy) -> void:
	super(enemy)
	if enemy == teo:
		Messages.say("ROOK: ...Okay. Okay. Let's just find her.")


## Pip takes three gentle cures. Between them she shakes it off and keeps walking.
func cure_pip() -> void:
	pip_cures += 1
	hud.show_objective("Cure Pip  %d / %d" % [pip_cures, PIP_CURES])
	hud.show_boss("PIP", 1.0 - float(pip_cures) / pip_cures_needed)
	if pip_cures < pip_cures_needed:
		unfreeze(pip)
		Messages.say("KESTREL: Good. Again. Gently.")
		return
	frozen.erase(pip)
	pip.remove_from_group("enemies")
	pip.state = "dead"
	pip.glow.light_energy = 0.0
	pip.model.set_pose("GroundSit_Idle")
	allies_saved += 1
	Game.set_flag("saved_pip")
	hud.hide_boss()
	player.can_move = false
	Messages.play_conversation([
		"PIP: ...Rookie? Why are you crying? You look disgusting.",
		"ROOK: Yeah. Yeah, I know.",
		"KESTREL: Her heart's steady. Her own rhythm. Rook, you carry her. Jax, you clear the stairs.",
	])
	await Messages.conversation_finished
	player.can_move = true
	stage = "out"
	hud.show_objective("Get out. Back to the stairwell")


func _process(delta: float) -> void:
	super(delta)
	if purge_held_time >= 0.0:
		purge_held_time += delta
		if purge_held_time > GENTLE_TAP and frozen.has(pip):
			purge_too_hard()
	if stage == "corridor" and puppet_lines_said < PUPPET_LINES.size() and randf() < delta * 0.15:
		Messages.say(PUPPET_LINES[puppet_lines_said])
		puppet_lines_said += 1
	if stage == "out" and player.global_position.z > STAIRWELL_Z:
		stage = "done"
		win("PIP IS OUT", "Rook carries Pip down nine floors. Pip complains about every one of them.", "+Mark III Suit Shell")


# Pip needs short taps of [V], so how long it's held matters here.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_view"):
		purge_held_time = 0.0
	elif event.is_action_released("camera_view"):
		purge_held_time = -1.0
	super(event)


## Holding the purge on Pip is too much for her heart. Twice, and Rook steps in.
func purge_too_hard() -> void:
	purge_held_time = -1.0
	unfreeze(pip)
	too_hard += 1
	if too_hard < 2:
		Messages.say("KESTREL: Too hard! Her heart skipped. Tap it, Jax. Don't hold it.")
		return
	pip_cures_needed = pip_cures + 1
	Messages.say("ROOK: Let me. Let me hold her. Pip, it's me. I've got you.")
	Messages.say("KESTREL: Rook's holding her still. One tap now. Just one.")
	pip.move_speed = 0.0
