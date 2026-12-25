extends "res://levels/puppet_fight/puppet_fight.gd"
## Act 4, Mission 6, "Siege", part one: Wave 4 on Kettle Street. Hold the line for three
## minutes, keeping puppets and machines off the civilians (the blue marker) until the
## evacuation buses arrive, then break the drone hive. The roof and Hex come next.

const START := Vector3(8, 0.4, 8)
const CIVILIANS_AT := Vector3(13, 0.15, 9)
const CIVILIANS := [
	preload("res://characters/ad_mother.tscn"),
	preload("res://characters/ad_father.tscn"),
	preload("res://characters/ad_child.tscn"),
]
const HOLD_TIME := 180.0
const SPAWN_GAP := 6.0
const MOST_AT_ONCE := 6
## How much of the civilians' shared health one enemy near them takes each second.
const HARM_PER_SECOND := 3.0
const HARM_REACH := 5.0
## Enemies come in this order, over and over. A fused machine joins once, at the halfway mark.
const SPAWN_ORDER := ["puppet", "puppet", "trooper", "puppet", "shock", "puppet", "trooper"]
## Where they come from: mostly down the street ahead, sometimes from behind.
const SPAWN_POINTS := [Vector3(-10, 0.3, 6), Vector3(-12, 0.3, 10), Vector3(-9, 0.3, 13), Vector3(26, 0.3, 8)]

var time_left := HOLD_TIME
var spawn_time := 0.0
var spawned := 0
var civilians_health := 100.0
var backup_came := false
var fused_came := false
var holding := false
var hive: Enemy


func _ready() -> void:
	squad_on = Game.has_flag("has_squad")
	set_up("street", START, PI / 2.0)
	add_civilians()
	hud.show_message("SIEGE\nWave 4. Everything Overclock has is coming at once.", 5.0)
	for line: String in [
		"KESTREL: We don't have to win this street. We just have to keep them off the people until the evac buses get here. Three minutes.",
		"KESTREL: Squad, form on Jax. Wings two and three, take the drones. Ground bots, protect the civilians. Please.",
	]:
		Messages.say(line)
	if Game.has_flag("nova_convinced"):
		Messages.say("NOVA: I'm on the Sky Lanes with Dex. We'll keep the bridges clear.")
	Messages.show_tip("hold_line", "HOLD THE LINE. Keep enemies away from the civilians (blue marker) until the timer ends. Use [2] to park your squad on the side you can't cover.")
	await get_tree().create_timer(4.0).timeout
	holding = true


## A family huddled behind Jax, with a blue light so they're easy to find.
func add_civilians() -> void:
	for i in CIVILIANS.size():
		var person: Person = CIVILIANS[i].instantiate()
		person.idle_animation = "Crouch_Idle"
		add_child(person)
		# The third is the child.
		person.scale = Vector3.ONE * (0.6 if i == 2 else 1.0)
		person.global_position = CIVILIANS_AT + Vector3(i * 0.9 - 0.9, 0, (i % 2) * 0.6)
	var marker := OmniLight3D.new()
	marker.light_color = Color(0.3, 0.5, 1)
	marker.light_energy = 3.0
	marker.omni_range = 4.0
	add_child(marker)
	marker.global_position = CIVILIANS_AT + Vector3(0, 2.5, 0)


func _process(delta: float) -> void:
	super(delta)
	if hive and hive.state != "dead":
		hud.show_boss("DRONE HIVE", hive.health / hive.max_health)
	if not holding or over:
		return
	time_left = maxf(0.0, time_left - delta)
	hud.show_objective("HOLD THE LINE  %d:%02d" % [floori(time_left / 60.0), int(time_left) % 60])
	spawn_time += delta
	if spawn_time >= SPAWN_GAP and get_tree().get_nodes_in_group("enemies").size() < MOST_AT_ONCE:
		spawn_time = 0.0
		spawn_next()
	harm_civilians(delta)
	if time_left <= 0.0:
		start_hive()


func spawn_next() -> void:
	var kind: String = SPAWN_ORDER[spawned % SPAWN_ORDER.size()]
	if not fused_came and time_left < HOLD_TIME / 2.0:
		fused_came = true
		kind = "fused"
		Messages.say("ROOK: There's something the size of a bus made out of cars down here! It's got... Spark, it's got wheels for teeth!")
	spawn(kind, SPAWN_POINTS[spawned % SPAWN_POINTS.size()])
	spawned += 1


## Every enemy close to the civilians hurts them. Once, when it gets bad, help arrives.
func harm_civilians(delta: float) -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		if not frozen.has(enemy) and enemy.global_position.distance_to(CIVILIANS_AT) < HARM_REACH:
			civilians_health -= HARM_PER_SECOND * Game.difficulty().enemy_damage * delta
	hud.show_boss("CIVILIANS", maxf(civilians_health, 0.0) / 100.0)
	if civilians_health < 25.0 and not backup_came:
		backup_came = true
		civilians_health = 60.0
		var who := "HOLLOWAY: Aegis! Get down! ...Not you, Kettle." if Game.has_flag("nova_exposed") or Game.has_flag("marr_exposed") else "ROOK: Backup! I brought a wrench and a bad attitude!"
		Messages.say(who)
		for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy.global_position.distance_to(CIVILIANS_AT) < HARM_REACH * 2.0:
				purge_enemy(enemy)
	if civilians_health <= 0.0:
		holding = false
		Messages.say("KESTREL: They're down. Jax... they're down.")
		lose()


## The buses are here. Now the thing sending the drones.
func start_hive() -> void:
	holding = false
	hud.hide_boss()
	hud.show_objective("Destroy the drone hive")
	Messages.say("KESTREL: Buses are loading. That's everyone. Now the hive, Jax. The drones are coming from it.")
	hive = spawn("dummy", Vector3(-12, 0.3, 8))
	hive.max_health = 160.0
	hive.health = 160.0
	hive.glow.light_energy = 3.0
	spawn("shock", Vector3(-14, 0.3, 5))
	spawn("shock", Vector3(-14, 0.3, 11))


func _on_enemy_died(enemy: Enemy) -> void:
	super(enemy)
	if enemy == hive:
		win("THE LINE HELD", "The evac buses got everyone out. The hive is scrap. Something is waiting on the Tower roof.")


## Waves don't end this fight: the clock and the hive do.
func wave_cleared() -> void:
	pass
