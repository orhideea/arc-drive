extends Node3D
## Act 3, "The Pit": Jax's fight robot in three of Moxie Calder's bouts, under the Lantern
## Market. The robot uses the suit's moves, slower and heavier. In bout 3 the other robot is
## hijacked: it turns red-magenta, speeds up, and has to be stopped before it breaks through
## to the crowd. After two lost bouts Moxie offers an easier opponent.
## A bout from the fight board (Game.side_bout) is a single one against that opponent, with
## the robot or the suit.

const PLAYER := preload("res://player/player.tscn")
const CAMERA := preload("res://camera/chase_camera.tscn")
const FIGHTER := preload("res://player/suit_fighter.gd")
const ROBOT := preload("res://characters/trooper.tscn")
const MOXIE := preload("res://characters/moxie.tscn")
const SUIT := preload("res://characters/jax_suit.tscn")
const PROPS := preload("res://cutscene/cutscene_props.gd")
const AMBER := Color(1, 0.7, 0.25)
const MAGENTA := Color(1, 0.1, 0.55)
## The middle of the sunken ring in the Pit.
const RING := Vector3(0, 0, 4)
const BOUTS := [
	{"name": "BOLTJAW", "health": 60.0, "speed": 2.8},
	{"name": "SISTER SPANNER", "health": 80.0, "speed": 3.2},
	{"name": "THE MANGLER", "health": 100.0, "speed": 3.2},
]
const COMMENTARY := [
	"MOXIE: Ooh! That's coming out of somebody's warranty!",
	"MOXIE: Hit him with the other arm! You built it with two!",
	"MOXIE: That's what I'm talking about! Somebody sweep up those bolts!",
]
## Seconds to stop the hijacked robot before it breaks through to the crowd.
const HIJACK_TIME := 45.0

## Bouts already won and bouts lost, kept when a lost bout is tried again.
static var bouts_won := 0
static var losses := 0

var opponent: Enemy
var opponent_name := ""
var player: Player
var fighter: Node
var free_tokens := 1
var commentary_said := 0
## Moxie says something each time the opponent's health drops below this share.
var next_commentary_at := 0.66
var hijacked := false
var hijack_time_left := 0.0
var over := false
## The fight board bout, or {} in the story.
var side: Dictionary = Game.side_bout

@onready var hud: CanvasLayer = $FightHud


## Builds a place from story/places.json as a fighting stage, with a body for the player
## that has the suit's combat moves. Act 3's fights in the Pit and the sealed forge use it.
static func set_up_place_fight(scene: Node3D, place_id: String, start: Vector3, facing: float, body: Node3D) -> Player:
	scene.add_child(Place.make_set(place_id))
	var fight_player: Player = PLAYER.instantiate()
	fight_player.get_node("Model").free()
	body.name = "Model"
	fight_player.add_child(body)
	var fighter_node: Node = FIGHTER.new()
	fighter_node.name = "Fighter"
	fight_player.add_child(fighter_node)
	fight_player.position = start
	fight_player.rotation.y = facing
	scene.add_child(fight_player)
	# Nothing can be used mid-fight.
	fight_player.get_node("Reach").collision_mask = 0
	var camera: Node3D = CAMERA.instantiate()
	camera.target = fight_player
	camera.follow_target_rotation = false
	camera.follow_facing_always = true
	camera.recenter_delay = 0.6
	camera.min_pitch = -1.2
	scene.add_child(camera)
	camera.look_yaw = facing
	return fight_player


func _ready() -> void:
	var robot: Person = ROBOT.instantiate()
	robot.seam_color = Color(0, 0.9, 1)
	robot.top_color = Color(0.45, 0.36, 0.22)
	var in_suit: bool = side.get("as_suit", false)
	var body: Person = SUIT.instantiate() if in_suit else robot
	if in_suit:
		robot.free()
	player = set_up_place_fight(self, "the_pit", RING + Vector3(0, 0.4, -4), PI, body)
	for x: float in [-6.0, 6.0]:
		PROPS.add_light(self, RING + Vector3(x, 5.0, 0), Color(1, 0.9, 0.75), 4.5, 18.0)
	fighter = player.get_node("Fighter")
	if not in_suit:
		# The robot is heavier, slower and harder to hurt than the suit.
		player.run_speed *= 0.77
		fighter.damage_taken_scale = 0.8
	fighter.health_changed.connect(hud.show_health)
	fighter.heat_changed.connect(hud.show_heat)
	fighter.defeated.connect(lose_bout)
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.continue_pressed.connect(Game.complete_step if side.is_empty() else Game.leave_side_bout)
	hud.show_fighter("JAX" if in_suit else "YOUR ROBOT")
	var moxie: Person = MOXIE.instantiate()
	moxie.position = Vector3(0, 6.2, 13)
	moxie.rotation.y = PI
	add_child(moxie)

	if side.is_empty():
		hud.show_message("THE PIT\nWin three bouts. Your robot uses the suit's moves, slower and heavier.", 4.0)
	else:
		hud.show_message("THE PIT\n%s" % side.name, 3.0)
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	if side.is_empty():
		Messages.show_tip("fight_robot", "Your robot uses the suit's moves, slower and heavier. Same keys.")
	if side.is_empty() and bouts_won == 0 and losses == 0:
		Messages.say("MOXIE: Light, heavy, block, dodge. Grab when they're wobbling. That's it. Everything else is opinions.")
	await get_tree().create_timer(3.0).timeout
	start_bout()


func start_bout() -> void:
	var bout: Dictionary = BOUTS[bouts_won] if side.is_empty() else side
	opponent_name = bout.name
	next_commentary_at = 0.66
	opponent = Enemy.create("trooper")
	opponent.arena = self
	opponent.player = player
	add_child(opponent)
	opponent.global_position = RING + Vector3(0, 0.3, 4)
	opponent.model.seam_color = AMBER
	opponent.max_health = bout.health
	opponent.move_speed = bout.speed
	if not side.is_empty():
		opponent.damage = side.damage
		opponent.windup_time = side.windup
	elif losses >= 2:
		# Grandma Ironsides: eighty percent rust.
		opponent_name = "GRANDMA IRONSIDES"
		opponent.max_health *= 0.5
		opponent.move_speed = 2.4
		Messages.say("MOXIE: Want me to put you against Grandma Ironsides? She's eighty percent rust. ...I'll take that as a yes.")
	opponent.health = opponent.max_health
	opponent.died.connect(_on_opponent_died)
	hud.show_boss(opponent_name, 1.0)
	if side.is_empty():
		hud.show_objective("BOUT %d OF 3" % (bouts_won + 1))
		Messages.say("MOXIE: Bout %d! In the cyan corner, the suit kid's robot! In the amber corner, %s!" % [bouts_won + 1, opponent_name])
	else:
		hud.show_objective("BEAT %s" % opponent_name)
		Messages.say("MOXIE: In the cyan corner, the Kettle kid! In the amber corner, %s!" % opponent_name)


func _process(delta: float) -> void:
	if over or opponent == null or opponent.state == "dead":
		return
	var fraction := opponent.health / opponent.max_health
	hud.show_boss(opponent_name, fraction)
	if fraction < next_commentary_at:
		next_commentary_at -= 0.33
		Messages.say(COMMENTARY[commentary_said % COMMENTARY.size()])
		commentary_said += 1
	if side.is_empty() and bouts_won == 2 and not hijacked and fraction < 0.6:
		hijack()
	if hijacked:
		hijack_time_left -= delta
		hud.show_objective("STOP IT BEFORE IT REACHES THE CROWD  %d" % ceili(hijack_time_left))
		if hijack_time_left <= 0.0:
			Messages.say("MOXIE: Cut the power! Cut it!")
			lose_bout()


## Bout 3: Overclock takes over the other robot.
func hijack() -> void:
	hijacked = true
	hijack_time_left = HIJACK_TIME
	opponent.model.seam_color = MAGENTA
	opponent.move_speed = 4.2
	opponent.windup_time = 0.55
	opponent.damage = 12.0
	Sound.play("glitch", -2.0)
	hud.show_message("HIJACKED", 2.0)
	Messages.say("MOXIE: Whoa, whoa- red eyes? I didn't book red eyes! That's not my robot!")


func _on_opponent_died(_enemy: Enemy) -> void:
	if not side.is_empty():
		finish_side(true)
		return
	bouts_won += 1
	hijacked = false
	hud.hide_boss()
	if bouts_won >= BOUTS.size():
		win()
		return
	hud.show_objective("")
	Messages.say("MOXIE: And it's down! Next!")
	fighter.heal(fighter.max_health)
	await get_tree().create_timer(4.0).timeout
	start_bout()


func win() -> void:
	over = true
	hud.show_objective("")
	bouts_won = 0
	losses = 0
	Messages.say("MOXIE: Twenty years. Twenty years and nobody's ever hijacked my Pit. You fight for me any time, kid. No fee.")
	var prize: int = Game.fight_won()
	await get_tree().create_timer(5.0).timeout
	hud.show_results("PIT CHAMPION", "Three bouts won, one of them against Overclock. Moxie let you keep the Pit Brawler Frame. She wants it back. She won't get it back.",
			"+%d credits   +Pit Brawler Frame" % prize, true)


func lose_bout() -> void:
	if over:
		return
	if not side.is_empty():
		finish_side(false)
		return
	over = true
	losses += 1
	hud.hide_boss()
	hud.show_objective("")
	hud.show_results("KNOCKED OUT", "Your robot's down. Moxie's crew drags it back to pit row for repairs. Try the bout again.", "", false)


func finish_side(won: bool) -> void:
	over = true
	hud.hide_boss()
	hud.show_objective("")
	var reward := Game.finish_side_bout(won)
	await get_tree().create_timer(2.0).timeout
	var text := "%s is scrap. Moxie counts out your winnings." % side.name if won else "%s wins. Moxie keeps the entry fee." % side.name
	hud.show_results("YOU WIN" if won else "KNOCKED OUT", text, reward, won, true)


## Only one attack at a time, so the player can read it.
func take_attack_token() -> bool:
	if free_tokens <= 0:
		return false
	free_tokens -= 1
	return true


func return_attack_token() -> void:
	free_tokens = 1
