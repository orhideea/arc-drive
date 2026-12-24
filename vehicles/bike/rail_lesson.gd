extends Node
## Dex's lesson on the practice rail before the Sky Lanes Classic: one thing at a time,
## throttle, lean, hop and boost, then a lap. Added to the race when its step has "practice".

## Each part of the lesson: the on-screen prompt and what Dex says.
const LESSONS := [
	["[W] Throttle  ·  [S] Brake\nReach 100 km/h", "DEX: The bikes stick to the rail with magnets, so you can't fall off. Well, you can fall off a little."],
	["[A] [D] Lean into the corners\nTake 3 corners", "DEX: Don't steer it. Lean instead, as if you're asking the bike nicely."],
	["[Space] Hop to the next rail, while leaning that way\nHop twice", "DEX: When two rails run side by side, you hop across. That's how you pass people, and that's how I'm going to pass you."],
	["[Shift] Boost", "DEX: Boost on the straight sections, but never in the Spiral. Nobody boosts in the Spiral."],
	["Ride the rest of the lap", "DEX: The Spiral's the big corkscrew at the end. Lean all the way and trust it."],
]

var race: Node
var lesson := -1
var count := 0
var leaning := false


func _ready() -> void:
	race.started.connect(next_lesson)
	race.player_racer.car.get_node("BikeLook").hopped.connect(_on_hop)


func next_lesson() -> void:
	lesson += 1
	count = 0
	Messages.say(LESSONS[lesson][1])


func _physics_process(_delta: float) -> void:
	if lesson < 0 or race.state != race.State.RACING:
		return
	race.hud.show_message(LESSONS[lesson][0], 0.2, Color(0.35, 1, 0.5))
	var car: Car = race.player_racer.car
	match lesson:
		0:
			if car.get_speed() * 3.6 >= 100.0:
				next_lesson()
		1:
			# A corner is a lean held at speed and then let go.
			var now := absf(car.steer_input) > 0.5 and car.get_speed() > 12.0
			if leaning and not now:
				count += 1
				if count >= 3:
					next_lesson()
			leaning = now
		3:
			if car.is_boosting:
				next_lesson()


func _on_hop() -> void:
	if lesson == 2:
		count += 1
		if count >= 2:
			next_lesson()
