extends CanvasLayer
## Shows lap, position, time, speed and boost during a race, and the results at the end.

signal continue_pressed
signal retry_pressed

@onready var place_label: Label = $Status/Place
@onready var lap_label: Label = $Status/Lap
@onready var time_label: Label = $Status/Time
@onready var speed_label: Label = $Speedometer/Speed
@onready var boost_bar: ProgressBar = $Speedometer/Boost
@onready var item_label: Label = $Speedometer/Item
@onready var message_label: Label = $Message
@onready var results_panel: PanelContainer = $Results
@onready var results_label: Label = $Results/Rows/Standings
@onready var reward_label: Label = $Results/Rows/Reward
@onready var continue_button: Button = $Results/Rows/Continue

var message_time_left := 0.0
## While above zero, the status readout shows garbage, as if hacked.
var glitch_time_left := 0.0


func _ready() -> void:
	results_panel.hide()
	message_label.text = ""
	continue_button.pressed.connect(continue_pressed.emit)
	$Results/Rows/Retry.pressed.connect(retry_pressed.emit)


func _process(delta: float) -> void:
	glitch_time_left = maxf(glitch_time_left - delta, 0.0)
	if message_time_left > 0.0:
		message_time_left -= delta
		if message_time_left <= 0.0:
			message_label.text = ""


func show_status(place: int, car_count: int, lap: int, laps: int, time: float) -> void:
	if glitch_time_left > 0.0:
		place_label.text = "%d / %d" % [randi_range(1, 9), randi_range(1, 9)]
		lap_label.text = "SIGNAL LOST"
		time_label.text = "ERR//%04X" % randi_range(0, 65535)
		$Status.modulate = Color(1, 0.2, 0.5)
		return
	$Status.modulate = Color.WHITE
	place_label.text = "%d / %d" % [place, car_count]
	lap_label.text = "LAP %d / %d" % [clampi(lap, 1, laps), laps]
	time_label.text = format_time(time)


## In a time trial the best lap takes the place of the position.
func show_best_lap(seconds: float) -> void:
	place_label.text = "BEST %s" % (format_time(seconds) if seconds > 0.0 else "--:--")


## How far through the whole race the player is, from 0 to 1.
func show_progress(fraction: float) -> void:
	$Progress/Bar.value = fraction


func show_stuck(stuck: bool) -> void:
	$Stuck.visible = stuck


func show_wrong_way(wrong: bool) -> void:
	$WrongWay.visible = wrong


## The warning before every Overclock hack: a red-magenta flash at the edges,
## a crackle of static, and its name for a second.
func warn_overclock() -> void:
	$Warning.show()
	Sound.play("glitch", -8.0, 1.4)
	var tween := create_tween()
	$Warning.modulate.a = 1.0
	tween.tween_property($Warning, "modulate:a", 0.0, 1.0)
	tween.tween_callback($Warning.hide)


func glitch(duration: float) -> void:
	glitch_time_left = duration
	Sound.play("glitch", -6.0)


func show_speed(kmh: float, boost: float) -> void:
	speed_label.text = "%d km/h" % kmh if glitch_time_left <= 0.0 else "%d km/h" % randi_range(0, 999)
	boost_bar.value = boost


## Shows what the car is carrying and what it has running.
func show_item(car: Car) -> void:
	var parts := []
	if not car.held_items.is_empty():
		parts.append("[F] %s" % car.held_items[0])
	if car.shield_time > 0.0:
		parts.append("SHIELD UP")
	if car.stun_time > 0.0:
		parts.append("ENGINE DOWN")
	if car.in_slipstream:
		parts.append("SLIPSTREAM")
	item_label.text = "   ".join(parts)
	if car.held_items.size() > 1:
		var counts := []
		for item: String in Car.ITEMS:
			if car.held_items.has(item):
				counts.append("%s x%d" % [item, car.held_items.count(item)])
		item_label.text = "HELD:  %s\n%s" % ["   ".join(counts), item_label.text]


## Shows a big message in the middle of the screen. With no duration it stays until replaced.
func show_message(text: String, duration := 0.0, color := Color(0.85, 0.97, 1)) -> void:
	message_label.text = text
	message_label.modulate = color
	message_time_left = duration


func show_results(standings: String, reward: String) -> void:
	results_label.text = standings
	reward_label.text = reward
	$Dim.show()
	results_panel.show()
	# The results have buttons, so the player needs the pointer back.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	continue_button.grab_focus()


static func format_time(seconds: float) -> String:
	return "%d:%05.2f" % [int(seconds) / 60, fmod(seconds, 60.0)]
