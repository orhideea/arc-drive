extends CanvasLayer
## The suit fight's HUD: Jax's health and heat, the objective, Vey's health and the end screen.

signal retry_pressed
signal continue_pressed

var message_time_left := 0.0
## The health last shown, from 0 to 1, for the medal at the end.
var health_share := 1.0


func _ready() -> void:
	%Boss.hide()
	%Results.hide()
	%Message.text = ""
	%Retry.pressed.connect(func() -> void: retry_pressed.emit())
	%Continue.pressed.connect(func() -> void: continue_pressed.emit())


func _process(delta: float) -> void:
	if message_time_left > 0.0:
		message_time_left -= delta
		if message_time_left <= 0.0:
			%Message.text = ""


## For fights where it isn't the Mark One that's being hit, such as the drone cup.
func show_fighter(fighter_name: String, controls := "") -> void:
	%HealthLabel.text = fighter_name
	if controls != "":
		%Controls.text = controls


func show_health(health: float, max_health: float) -> void:
	health_share = health / max_health
	%Health.value = health_share * 100.0


func show_heat(heat: float, overheated: bool) -> void:
	%Heat.value = heat
	%HeatLabel.text = "OVERHEATED" if overheated else "HEAT"
	%HeatLabel.modulate = Color(1, 0.3, 0.3) if overheated or heat > 75.0 else Color.WHITE


func show_objective(text: String) -> void:
	%Objective.text = text


func show_message(text: String, duration: float) -> void:
	%Message.text = text
	message_time_left = duration


func show_boss(boss_name: String, fraction: float) -> void:
	%Boss.show()
	%BossName.text = boss_name
	%BossHealth.value = fraction * 100.0


func hide_boss() -> void:
	%Boss.hide()


## "leave" shows Continue after a loss too, with no retry, such as after a paid bout.
func show_results(title: String, text: String, reward: String, won: bool, leave := false) -> void:
	# A tip or banner still up would be drawn across the result.
	Messages.tip_panel.hide()
	%Message.text = ""
	%Title.text = title
	%Text.text = text
	var medal: String = Game.record_fight(won, health_share)
	%Reward.text = "\n".join([reward, medal]).strip_edges()
	%Continue.visible = won or leave
	%Retry.visible = not won and not leave
	%Results.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	(%Continue if %Continue.visible else %Retry).grab_focus()
