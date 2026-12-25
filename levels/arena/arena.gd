extends Node3D
## Mission 3, "Ambush at the Garage": Jax in the Mark One suit holds the garage
## against three waves of Warden robots from Helix Retrieval, then Corso Vey.
## The fight takes place on the Kettle Street set, loaded without its street-life scripts.

const STREET := preload("res://hub/hub.tscn")
const SUIT := preload("res://characters/jax_suit.tscn")
const FIGHTER := preload("res://player/suit_fighter.gd")
## Parts of the street that don't belong in the fight.
const NOT_IN_FIGHT := ["HubHud", "ObjectiveMarker", "Pedestrians", "Garage/Rook"]
## Only this many enemies may be mid-attack at once, so the player can read each one.
const ATTACK_TOKENS := 2

const WAVES := [
	{
		"enemies": ["trooper", "trooper", "trooper", "trooper", "trooper"],
		"objective": "Fight off the Warden units (wave 1 of 3)",
		"lines": ["VEY: Core. Then whatever's in the way.",
				"KESTREL: Five Wardens. Nobody inside them, so don't hold back.",
				"KESTREL: Your left knee joint is held on with tape. Please remember that."],
	},
	{
		"enemies": ["trooper", "trooper", "trooper", "trooper"],
		"objective": "More Wardens through the shutter (wave 2 of 3)",
		"lines": ["VEY: It's one kid in a scrap suit. Why are you on the floor?",
				"ROOK: Knees, Spark! Go for the knees!"],
	},
	{
		"enemies": ["shock", "shock", "shock", "trooper", "trooper"],
		"objective": "Shock Wardens inbound (wave 3 of 3)",
		"lines": ["VEY: Rifles. Keep your distance. Cook it out of that suit.",
				"KESTREL: Charged shots. When they glow, move."],
	},
	{
		"enemies": ["vey"],
		"objective": "Defeat Corso Vey",
		"lines": ["VEY: Fine. I'll do it. I get paid either way."],
	},
]
const VEY_TAUNTS := [
	"VEY: Hold still. This arm's rated for engine blocks.",
	"VEY: Nothing personal. You're a line item.",
	"VEY: You build nice things. Shame.",
]

var wave := -1
var enemies_left := 0
var free_tokens := ATTACK_TOKENS
var vey: Enemy
var taunt_index := 0
var fight_over := false
var player: Player
var fighter: Node
## Losses this session, so a player who keeps losing gets more help.
static var losses := 0

@onready var hud: CanvasLayer = $FightHud


## Loads Kettle Street and the garage as a fighting stage, and puts Jax in the
## Mark One suit with its combat moves. Shared by the ambush and the suit test.
static func set_up_suit_fight(scene: Node3D, start: Vector3, facing: float) -> Player:
	var street: Node3D = STREET.instantiate()
	street.set_script(null)
	for path in NOT_IN_FIGHT:
		if street.has_node(path):
			street.get_node(path).free()

	# Swap Jax's street clothes for the suit and give them the suit's combat moves.
	var suit_player: Player = street.get_node("Player")
	suit_player.get_node("Model").free()
	var suit: Node3D = SUIT.instantiate()
	suit.name = "Model"
	suit_player.add_child(suit)
	var suit_fighter: Node = FIGHTER.new()
	suit_fighter.name = "Fighter"
	suit_player.add_child(suit_fighter)
	suit_player.position = start
	suit_player.rotation = Vector3(0, facing, 0)
	scene.add_child(street)
	load("res://hub/hub.gd").add_keepsakes(street)
	# Nothing in the garage can be used mid-fight.
	suit_player.get_node("Reach").collision_mask = 0
	var camera := street.get_node("ChaseCamera")
	camera.follow_facing_always = true
	camera.recenter_delay = 0.6
	return suit_player


func _ready() -> void:
	# Facing out through the shutter, towards where Retrieval comes from.
	player = set_up_suit_fight(self, Vector3(0, 0.4, -9), PI)
	fighter = player.get_node("Fighter")

	fighter.health_changed.connect(hud.show_health)
	fighter.heat_changed.connect(hud.show_heat)
	fighter.defeated.connect(lose)
	fighter.finisher_done.connect(_on_finisher_done, CONNECT_ONE_SHOT)
	hud.retry_pressed.connect(get_tree().reload_current_scene)
	hud.continue_pressed.connect(Game.complete_step)

	hud.show_message("AMBUSH AT THE GARAGE\nHelix sent Corso Vey and his Warden robots for the core.\nHold the garage.", 4.0)
	await get_tree().create_timer(4.0).timeout
	var card := ControlsCard.show_once(self, "controls_fight", "SUIT FIGHT", ["fight"])
	if card:
		await card.closed
	if losses == 1:
		Messages.say("KESTREL: They're hitting you from behind. Keep your back to a wall and let them come to you. Dodge when they glow.")
	elif losses >= 2:
		fighter.damage_taken_scale = 0.5
		Messages.say("KESTREL: I've given the suit more armour. You'll take half the damage this time.")
	await get_tree().create_timer(4.0).timeout
	next_wave()


func next_wave() -> void:
	wave += 1
	if wave >= WAVES.size():
		return
	var info: Dictionary = WAVES[wave]
	if wave > 0:
		fighter.heal(fighter.max_health / 3.0)
	if wave == 1:
		Messages.say("KESTREL: Wave's down. Suit's patching. Breathe.")
	hud.show_objective(info.objective)
	for line: String in info.lines:
		Messages.say(line)
	var kinds: Array = info.enemies
	enemies_left = kinds.size()
	for i in kinds.size():
		var enemy := spawn(kinds[i], i, kinds.size())
		if enemy.kind == "vey":
			vey = enemy
			hud.show_boss("CORSO VEY", 1.0)
			Messages.show_tip("fight_vey", "PARRY THE CLAMP [F] or [L]. It locks for a moment. Punish it.")
			Messages.say("KESTREL: That arm hits like a truck. Parry it, then hit him while it's stuck.")
	if wave == 0:
		Messages.show_tip("fight_dodge", "When an enemy glows, press [Shift] to dodge. You can't be hit mid-dodge.")
	elif wave == 1:
		Messages.show_tip("fight_parry", "Tap [F] or [L] just before a hit lands to parry.")


## Enemies come in from the street, spread across the open shutter.
func spawn(kind: String, index: int, count: int) -> Enemy:
	var enemy := Enemy.create(kind)
	enemy.arena = self
	enemy.player = player
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)
	var spread := (index - (count - 1) / 2.0) * 1.6
	enemy.global_position = Vector3(spread, 0.3, 3.0 + (index % 2) * 1.5)
	return enemy


func _process(_delta: float) -> void:
	if vey and vey.state != "dead":
		hud.show_boss("CORSO VEY", vey.health / vey.max_health)
		# Vey taunts every third swing.
		if vey.attacks_made >= (taunt_index + 1) * 3 and taunt_index < VEY_TAUNTS.size():
			Messages.say(VEY_TAUNTS[taunt_index])
			taunt_index += 1


func take_attack_token() -> bool:
	if free_tokens <= 0:
		return false
	free_tokens -= 1
	return true


func return_attack_token() -> void:
	free_tokens = mini(free_tokens + 1, ATTACK_TOKENS)


func vey_enraged() -> void:
	Messages.say("VEY: Give me everything.")
	Messages.say("OVERCLOCK: Authorised.")
	Messages.say("KESTREL: His arm's running hot. Parry it and it'll lock.")


func _on_finisher_done() -> void:
	Messages.say("ROOK: Oh, that's... I have to clean that.")


func _on_enemy_died(enemy: Enemy) -> void:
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
	player.can_move = false
	Engine.time_scale = 0.3
	await get_tree().create_timer(1.5, true, false, true).timeout
	Engine.time_scale = 1.0
	var prize: int = Game.fight_won()
	hud.show_results("GARAGE HELD", "Corso Vey is down. Helix will be back.", "+%d credits" % prize, true)


func lose() -> void:
	if fight_over:
		return
	fight_over = true
	losses += 1
	Messages.say("VEY: Told you. Overtime.")
	await get_tree().create_timer(2.5).timeout
	hud.show_results("SUIT DOWN", "KESTREL: I've patched what I can. Again?", "", false)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
