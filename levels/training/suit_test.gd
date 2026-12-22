extends Node3D
## The suit test: a short, safe training session in the garage's back room before the Grand Prix,
## so the fight controls are learned before anything can hurt the player.
## Rook has set up crash test dummies and a broom tied to a drill motor.

const ARENA := preload("res://levels/arena/arena.gd")

## Each step: the prompt on screen, what's said, and the event that completes it.
## Heat is taught in two steps, build it then cool it, so the player always knows what to do.
const STEPS := [
	{"prompt": "[W A S D] Move. Walk up to the dummy. The suit turns to face it.",
		"line": "KESTREL: Walk to the first dummy. You don't need to aim. The suit locks on to whatever's closest.",
		"until": "reached"},
	{"prompt": "[Left mouse] or [J]  Light attack. Hit it three times.",
		"line": "KESTREL: Light attacks are fast. String three together.", "until": "light_hits", "count": 3},
	{"prompt": "[Right mouse] or [K]  Heavy attack. Stagger it.",
		"line": "KESTREL: Heavies are slow, but they stagger. When a target staggers, it reels back.", "until": "staggered"},
	{"prompt": "[E]  Grab. Finish the staggered dummy.",
		"line": "ROOK: Oh, that's horrible. Do it again.", "until": "grabbed"},
	{"prompt": "[Shift]  Dodge. When the broom glows, dodge through the swing. Twice.",
		"line": "KESTREL: When something glows before it swings, that's your warning. Dodge through it. You can't be hit mid-dodge.",
		"until": "dodged", "count": 2},
	{"prompt": "[F] or [L]  Parry. Tap it just before the broom hits.",
		"line": "KESTREL: Tap it just before the hit lands. A perfect parry opens them up.", "until": "parried"},
	{"prompt": "[Right mouse] or [K]  Throw heavies until the HEAT bar is a third full.",
		"line": "KESTREL: Heavies build heat. If the bar fills, the suit stalls. Throw a few and watch the bar.",
		"until": "heated"},
	{"prompt": "Now stop attacking and back off. Let the HEAT bar cool down.",
		"line": "KESTREL: Good. Now give the heat sinks a moment. Don't let it stall with company around.",
		"until": "cooled"},
	{"prompt": "Your health refills slowly when you're not being hit.",
		"line": "KESTREL: The suit patches itself as you go. Keep moving and you'll get it back.", "until": "wait", "count": 4},
]
const PROMPT_TIP := "suit_test_prompt"
## How hot the suit has to get for the heat step: two or three heavies in a row.
const HEATED := 30.0
## Cool enough to finish the cooling step.
const COOLED := 5.0

var player: Player
var fighter: Node
var dummy: Enemy
var broom: Enemy
var step_index := -1
var progress := 0
var step_time := 0.0

@onready var hud: CanvasLayer = $FightHud


func _ready() -> void:
	player = ARENA.set_up_suit_fight(self, Vector3(1.0, 0.4, -19.8), 0.0)
	fighter = player.get_node("Fighter")
	fighter.health_changed.connect(hud.show_health)
	fighter.heat_changed.connect(_on_heat_changed)
	fighter.finisher_done.connect(func() -> void: count("grabbed"))
	fighter.dodged_hit.connect(func() -> void: count("dodged"))
	fighter.parried_hit.connect(func() -> void: count("parried"))
	hud.continue_pressed.connect(Game.complete_step)

	dummy = spawn("dummy", Vector3(-1.4, 0.3, -23.2))
	broom = spawn("broom", Vector3(3.4, 0.3, -23.6))
	broom.process_mode = Node.PROCESS_MODE_DISABLED

	hud.show_objective("SUIT TEST")
	hud.show_message("SUIT TEST\nLearn the Mark One before anyone else gets to.", 3.0)
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	Messages.play_conversation([
		"KESTREL: Mark One is a cargo loader. It was built to lift engines, not to fight. So let's teach it.",
		"ROOK: I made you some friends. That one's called Vey. I don't know why. It just looks like a Vey.",
	])
	await Messages.conversation_finished
	next_step()


func spawn(kind: String, at: Vector3) -> Enemy:
	var enemy := Enemy.create(kind)
	enemy.arena = self
	enemy.player = player
	add_child(enemy)
	enemy.global_position = at
	return enemy


func _process(delta: float) -> void:
	if step_index < 0 or step_index >= STEPS.size():
		return
	step_time += delta
	match STEPS[step_index].until:
		"reached":
			if player.global_position.distance_to(dummy.global_position) < 2.0:
				next_step()
		"light_hits":
			if fighter.light_hits >= 3:
				next_step()
		"staggered":
			if dummy.is_staggered():
				next_step()
		"wait":
			if step_time > STEPS[step_index].count:
				next_step()


func count(event: String) -> void:
	if step_index < 0 or step_index >= STEPS.size() or STEPS[step_index].until != event:
		return
	progress += 1
	if progress >= STEPS[step_index].get("count", 1):
		next_step()


func _on_heat_changed(heat: float, overheated: bool) -> void:
	hud.show_heat(heat, overheated)
	if heat >= HEATED:
		count("heated")
	elif heat < COOLED:
		count("cooled")


func next_step() -> void:
	step_index += 1
	progress = 0
	step_time = 0.0
	if step_index >= STEPS.size():
		finish()
		return
	var step: Dictionary = STEPS[step_index]
	hud.show_objective("SUIT TEST  %d / %d\n%s" % [step_index + 1, STEPS.size(), step.prompt])
	Messages.say(step.line)
	if step.until == "dodged":
		broom.process_mode = Node.PROCESS_MODE_INHERIT
	# The suit may already be hot enough, or already cool, when its step starts.
	if step.until == "heated" and fighter.heat_percent() >= HEATED:
		count.call_deferred("heated")
	if step.until == "cooled" and fighter.heat_percent() < COOLED:
		count.call_deferred("cooled")


func finish() -> void:
	broom.process_mode = Node.PROCESS_MODE_DISABLED
	Game.set_flag("suit_test_done")
	Messages.play_conversation([
		"ROOK: Okay. That was terrifying and I loved it. Please never need it.",
		"JAX: It's for lifting engines, Rook.",
		"ROOK: Sure. Sure it is.",
	])
	await Messages.conversation_finished
	hud.show_results("SUIT TEST DONE", "You know the Mark One now. Next: the Neon Harbor Grand Prix.", "", true)


## The dummies always may attack; there's only ever one broom.
func take_attack_token() -> bool:
	return true


func return_attack_token() -> void:
	pass
