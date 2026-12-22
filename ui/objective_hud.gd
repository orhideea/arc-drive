extends Control
## The on-foot HUD: the objective panel at the top right, credits, the key hints along the
## bottom, and a "NEW OBJECTIVE" banner whenever the objective changes.

## The last objective shown, kept between scenes so the banner only appears for new ones.
static var last_objective := ""

@export var keys := "[E] use     [V] view     [Esc] menu"


func _ready() -> void:
	$Keys.text = keys
	$Banner.hide()


func _process(_delta: float) -> void:
	$Credits.text = "%d CREDITS" % Game.credits


func show_objective(title: String, instruction: String) -> void:
	$Title.text = title
	$Objective.text = instruction
	# Counts such as "Clues found" changing doesn't make it a new objective.
	var objective := title + instruction.get_slice("\n", 0)
	if objective == last_objective:
		return
	last_objective = objective
	$Banner.text = "NEW OBJECTIVE\n" + title
	$Banner.show()
	$Banner.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(2.5)
	tween.tween_property($Banner, "modulate:a", 0.0, 0.6)
