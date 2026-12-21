extends Control
## A slowly drifting Neon Harbor skyline, drawn with rectangles: towers with lit windows,
## a few neon signs, and the Crown's tall towers in the distance. Used behind the loading screen.

const TOWER_COUNT := 60
## Neon colours for the signs, windows and haze, one set for each kind of place.
const THEMES := {
	"kettle": {"signs": [Color(1, 0.1, 0.55), Color(0, 0.9, 1), Color(1, 0.3, 0.7)], "haze": Color(0.16, 0.05, 0.14), "window": Color(0.4, 0.9, 1)},
	"garage": {"signs": [Color(0, 0.9, 1), Color(0.2, 0.7, 1), Color(0.5, 1, 1)], "haze": Color(0.02, 0.1, 0.14), "window": Color(0.4, 0.9, 1)},
	"circuit": {"signs": [Color(1, 0.65, 0.1), Color(1, 0.4, 0.1), Color(1, 0.85, 0.3)], "haze": Color(0.2, 0.09, 0.02), "window": Color(1, 0.7, 0.35)},
	"mercy": {"signs": [Color(1, 1, 1), Color(0.7, 0.85, 1), Color(0.85, 0.95, 1)], "haze": Color(0.1, 0.14, 0.2), "window": Color(0.85, 0.93, 1)},
	"cemetery": {"signs": [Color(0.7, 0.3, 1), Color(0.55, 0.2, 0.9), Color(0.85, 0.5, 1)], "haze": Color(0.1, 0.04, 0.18), "window": Color(0.75, 0.6, 1)},
}

var towers := []
var drift := 0.0
var neon: Dictionary = THEMES.kettle


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i in TOWER_COUNT:
		var far := i < TOWER_COUNT / 2
		towers.append({
			"x": random.randf_range(0.0, 1.4),
			"width": random.randf_range(0.03, 0.07) * (0.7 if far else 1.0),
			"height": random.randf_range(0.25, 0.7) * (1.15 if far else 0.8),
			"far": far,
			"sign": random.randf() < 0.25,
			"sign_index": random.randi() % 3,
			"seed": random.randi(),
		})


## Switches to the neon colours of a kind of place, and shifts the skyline along.
## Anything not in THEMES gets a random set, so loads still look different.
func set_neon(kind: String) -> void:
	neon = THEMES.get(kind, THEMES.values().pick_random())
	drift = randf() * 1.4


func _process(delta: float) -> void:
	drift = fmod(drift + delta * 0.01, 1.4)
	queue_redraw()


func _draw() -> void:
	# Night sky fading into a warm haze at the horizon.
	var sky_top := Color(0.01, 0.015, 0.04)
	var haze: Color = neon.haze
	for band in 24:
		var t := band / 24.0
		draw_rect(Rect2(0, size.y * t, size.x, size.y / 24.0 + 1.0), sky_top.lerp(haze, t * t))
	for tower in towers:
		draw_tower(tower)


func draw_tower(tower: Dictionary) -> void:
	var speed := 0.5 if tower.far else 1.0
	var x := fposmod(tower.x - drift * speed, 1.4) - 0.2
	var rect := Rect2(x * size.x, size.y * (1.0 - tower.height), tower.width * size.x, size.y * tower.height)
	var body := Color(0.03, 0.03, 0.06) if tower.far else Color(0.015, 0.015, 0.03)
	draw_rect(rect, body)
	# Windows: a grid where some are lit, picked the same way every frame.
	var random := RandomNumberGenerator.new()
	random.seed = tower.seed
	var window := Vector2(4, 6) if tower.far else Vector2(6, 8)
	var y := rect.position.y + 10.0
	while y < rect.end.y - window.y:
		var wx := rect.position.x + 6.0
		while wx < rect.end.x - window.x - 4.0:
			if random.randf() < 0.3:
				var warm := random.randf() < 0.7
				var lit := Color(1, 0.75, 0.4, 0.55) if warm else Color(neon.window, 0.5)
				draw_rect(Rect2(wx, y, window.x, window.y), lit * (0.6 if tower.far else 1.0))
			wx += window.x * 2.2
		y += window.y * 2.0
	if tower.sign and not tower.far:
		draw_rect(Rect2(rect.position.x + rect.size.x * 0.2, rect.position.y + 24.0, rect.size.x * 0.6, 8.0), neon.signs[tower.sign_index])
