extends Control
## The on-foot HUD: the objective panel at the top right, credits, the key hints along the
## bottom, and a "NEW OBJECTIVE" banner whenever the objective changes. A player who does
## nothing for a while hears why they're doing it.

## How long without a key or mouse button before the reason is said out loud.
const IDLE_SECONDS := 40.0
## The width the panel's text wraps at.
const TEXT_WIDTH := 328.0

## The last objective shown, kept between scenes so the banner only appears for new ones.
static var last_objective := ""
## The last reason said out loud, so it is only said once.
static var said_why := ""

@export var keys := "[E] use     [G] guide     [V] view     [Esc] menu"

var idle_time := 0.0


func _ready() -> void:
	$Keys.text = keys
	# A wrapping label needs to know its width, or it asks for the height of a very narrow one.
	for label: Label in [%Title, %Objective, %Why]:
		label.custom_minimum_size.x = TEXT_WIDTH
	$Banner.hide()


func _process(delta: float) -> void:
	$Credits.text = "%d CREDITS" % Game.credits
	idle_time += delta
	var why: String = %Why.text
	if idle_time > IDLE_SECONDS and why != "" and why != said_why and not Messages.is_busy():
		said_why = why
		Messages.say(why)


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		idle_time = 0.0


func show_objective(title: String, instruction: String, why := "") -> void:
	%Title.text = title
	%Title.visible = title != ""
	%Objective.text = instruction
	%Why.text = why
	%Why.visible = why != ""
	# The panel shrinks back after a longer text, once the labels have their new heights.
	$Panel.reset_size.call_deferred()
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
