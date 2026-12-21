## Writes the game's input actions into project.godot.
## Run: Godot --headless --path . --script tools/add_inputs.gd
extends SceneTree

# Letter keys use their physical position, so W A S D work on any keyboard layout.
# Other keys (arrows, Space, Esc...) match by key code, which is more reliable for them.
func key(code):
	var e = InputEventKey.new()
	if code >= KEY_A and code <= KEY_Z:
		e.physical_keycode = code
	else:
		e.keycode = code
	return e

func mouse(button):
	var e = InputEventMouseButton.new()
	e.button_index = button
	return e

func pad(button):
	var e = InputEventJoypadButton.new()
	e.button_index = button
	return e

func axis(a, value):
	var e = InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = value
	return e

func add(action, events):
	ProjectSettings.set_setting("input/" + action, {"deadzone": 0.2, "events": events})

func _init():
	# Driving
	add("accelerate", [key(KEY_W), key(KEY_UP), axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)])
	add("brake", [key(KEY_S), key(KEY_DOWN), axis(JOY_AXIS_TRIGGER_LEFT, 1.0)])
	add("steer_left", [key(KEY_A), key(KEY_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)])
	add("steer_right", [key(KEY_D), key(KEY_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)])
	add("handbrake", [key(KEY_SPACE), pad(JOY_BUTTON_B)])
	add("boost", [key(KEY_SHIFT), pad(JOY_BUTTON_A)])
	add("reset_car", [key(KEY_R), pad(JOY_BUTTON_BACK)])
	add("use_item", [key(KEY_F), pad(JOY_BUTTON_X)])
	# Suit movement
	add("move_forward", [key(KEY_UP), key(KEY_W), axis(JOY_AXIS_LEFT_Y, -1.0)])
	add("move_back", [key(KEY_DOWN), key(KEY_S), axis(JOY_AXIS_LEFT_Y, 1.0)])
	add("move_left", [key(KEY_LEFT), key(KEY_A), axis(JOY_AXIS_LEFT_X, -1.0)])
	add("move_right", [key(KEY_RIGHT), key(KEY_D), axis(JOY_AXIS_LEFT_X, 1.0)])
	add("jump", [key(KEY_SPACE), pad(JOY_BUTTON_A)])
	add("dodge", [key(KEY_SHIFT), pad(JOY_BUTTON_B)])
	# Combat
	add("attack_light", [mouse(MOUSE_BUTTON_LEFT), key(KEY_J), pad(JOY_BUTTON_X)])
	add("attack_heavy", [mouse(MOUSE_BUTTON_RIGHT), key(KEY_K), pad(JOY_BUTTON_Y)])
	add("parry", [key(KEY_F), key(KEY_L), mouse(MOUSE_BUTTON_MIDDLE), key(KEY_Q), pad(JOY_BUTTON_LEFT_SHOULDER)])
	add("grab", [key(KEY_E), pad(JOY_BUTTON_RIGHT_SHOULDER)])
	# Camera
	add("look_left", [axis(JOY_AXIS_RIGHT_X, -1.0)])
	add("look_right", [axis(JOY_AXIS_RIGHT_X, 1.0)])
	add("look_up", [axis(JOY_AXIS_RIGHT_Y, -1.0)])
	add("look_down", [axis(JOY_AXIS_RIGHT_Y, 1.0)])
	# On foot
	add("interact", [key(KEY_E), pad(JOY_BUTTON_Y)])
	add("codex", [key(KEY_TAB), pad(JOY_BUTTON_BACK)])
	add("camera_view", [key(KEY_V), pad(JOY_BUTTON_RIGHT_STICK)])
	# General
	add("pause", [key(KEY_ESCAPE), pad(JOY_BUTTON_START)])
	ProjectSettings.save()
	quit()
