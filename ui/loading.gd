extends CanvasLayer
## Shows a tip while the next scene loads in the background.
## Added to the project as the "Loading" autoload.

const TIPS := [
	"Drift into a corner, boost out of it.",
	"Sit in a rival's slipstream to gain speed without spending boost.",
	"Red-magenta means Overclock. If something glows that colour, expect it to move.",
	"Parts with shielding shorten Overclock's hacks. Enough of it stops them completely.",
	"A parried enemy is an open enemy.",
	"Heat is power. Too much heat is a nap you take in the middle of a fight.",
	"Kestrel cannot be hacked. Kestrel would like you to know that.",
	"Rook's advice: never fight a man with a hydraulic arm. Rook's other advice: if you have to, aim for the arm.",
]


func _ready() -> void:
	hide()


func go_to(path: String) -> void:
	$Tip.text = TIPS.pick_random()
	show()
	get_tree().paused = false
	Messages.clear()
	# Draw the tip before the game stops to load the next scene.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(path)
	# Give the new scene a couple of frames to draw before the tip disappears.
	await get_tree().process_frame
	await get_tree().process_frame
	hide()
