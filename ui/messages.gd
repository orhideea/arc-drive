extends CanvasLayer
## On-screen text that every scene shares: subtitles, conversations,
## the "[E] Examine" prompt and Kestrel's tutorial tips.
## Added to the project as the "Messages" autoload.
##
## Lines are written as "SPEAKER: text". A line with no speaker is Jax thinking.

signal conversation_finished

const SPEAKER_COLORS := {
	"OVERCLOCK": Color(1, 0.25, 0.55),
	"MESSAGE": Color(1, 0.25, 0.55),
	"KESTREL": Color(0.2, 0.9, 1),
	"MARR": Color(0.8, 0.75, 1),
	"ROOK": Color(1, 0.75, 0.3),
	"NOVA": Color(1, 0.5, 0.7),
	"PIP": Color(0.4, 0.95, 1),
	"KADE": Color(1, 0.72, 0.3),
	"DEX": Color(0.35, 1, 0.5),
	"HOLLOWAY": Color(0.5, 0.7, 1),
	"HEX": Color(1, 0.3, 0.3),
	"MOTH": Color(1, 0.65, 0.3),
	"MOXIE": Color(1, 0.55, 0.2),
	"AUREL": Color(1, 0.8, 0.45),
	"AUNTIE": Color(1, 0.6, 0.35),
	"PUPPETS": Color(1, 0.2, 0.6),
	"SOLENNE": Color(0.95, 0.95, 1),
}
const THOUGHT_COLOR := Color(0.75, 0.8, 0.85)
const SECONDS_PER_CHARACTER := 0.06

var subtitle_queue: Array[String] = []
var subtitle_time_left := 0.0
var conversation_lines: Array = []
var in_conversation := false
var tip_time_left := 0.0
var time_since_conversation := 10.0

@onready var subtitle_panel: PanelContainer = $Subtitle
@onready var speaker_label: Label = $Subtitle/Rows/Speaker
@onready var text_label: Label = $Subtitle/Rows/Text
@onready var continue_label: Label = $Subtitle/Rows/Continue
@onready var prompt_label: Label = $Prompt
@onready var tip_panel: PanelContainer = $Tip
@onready var tip_label: Label = $Tip/Text


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	subtitle_panel.hide()
	tip_panel.hide()
	prompt_label.text = ""


func _process(delta: float) -> void:
	time_since_conversation += delta
	if tip_time_left > 0.0:
		tip_time_left -= delta
		if tip_time_left <= 0.0:
			tip_panel.hide()

	if in_conversation:
		return
	if subtitle_time_left > 0.0:
		subtitle_time_left -= delta
		if subtitle_time_left <= 0.0:
			subtitle_panel.hide()
	if subtitle_time_left <= 0.0 and not subtitle_queue.is_empty():
		var line: String = subtitle_queue.pop_front()
		continue_label.hide()
		show_line(line)
		subtitle_time_left = 1.5 + line.length() * SECONDS_PER_CHARACTER


func _unhandled_input(event: InputEvent) -> void:
	if not in_conversation:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		show_next_conversation_line()


## Shows a subtitle without stopping the game, after any already waiting.
func say(line: String) -> void:
	if Game.settings.subtitles or line.begins_with("OVERCLOCK"):
		subtitle_queue.append(line)


## Shows lines one at a time. The player presses E, Space or clicks to move on.
## Await `conversation_finished` to wait for the end.
func play_conversation(lines: Array) -> void:
	if lines.is_empty():
		conversation_finished.emit.call_deferred()
		return
	subtitle_queue.clear()
	conversation_lines = lines.duplicate()
	in_conversation = true
	continue_label.show()
	show_next_conversation_line()


func show_next_conversation_line() -> void:
	if conversation_lines.is_empty():
		in_conversation = false
		time_since_conversation = 0.0
		continue_label.hide()
		subtitle_panel.hide()
		conversation_finished.emit()
		return
	show_line(conversation_lines.pop_front())


## True while a conversation is showing, and for a moment after, so the key
## that closed it does not also start something else.
func is_busy() -> bool:
	return in_conversation or time_since_conversation < 0.25


func show_line(line: String) -> void:
	var split := line.find(": ")
	var speaker := ""
	var text := line
	if split > 0 and split < 30 and line.substr(0, split) == line.substr(0, split).to_upper():
		speaker = line.substr(0, split)
		text = line.substr(split + 2)
	speaker_label.text = speaker
	# A caption has no one speaking it, so it gets no name.
	speaker_label.visible = speaker != "" and speaker != "CAPTION"
	var speaker_key := speaker.get_slice(" ", 0)
	text_label.modulate = SPEAKER_COLORS.get(speaker_key, Color.WHITE) if speaker != "" else THOUGHT_COLOR
	speaker_label.modulate = text_label.modulate
	text_label.text = text
	subtitle_panel.show()


func show_prompt(text: String) -> void:
	prompt_label.text = text


## Shows one of Kestrel's tutorial tips at the top of the screen, once per game.
func show_tip(id: String, text: String) -> void:
	if Game.has_flag("tip_" + id):
		return
	Game.set_flag("tip_" + id)
	tip_label.text = text
	tip_panel.show()
	tip_time_left = 8.0


func clear() -> void:
	# Ending a conversation here matters: one left open would stop the player moving.
	conversation_lines.clear()
	in_conversation = false
	continue_label.hide()
	subtitle_queue.clear()
	subtitle_time_left = 0.0
	subtitle_panel.hide()
	tip_panel.hide()
	prompt_label.text = ""
