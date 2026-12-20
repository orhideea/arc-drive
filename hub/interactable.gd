class_name Interactable
extends Area3D
## Something the player can walk up to and use with [E].
## By default it shows its examine lines. Connect to `interacted` to make it do something else.

signal interacted

## Shown after the key, for example "Examine" or "Talk to Rook".
@export var prompt := "Examine"
## Lines shown the first time. Each line is "SPEAKER: text", or plain text for Jax's thoughts.
@export var first_look: PackedStringArray = []
## Lines shown every time after the first. Leave empty to repeat the first lines.
@export var later_look: PackedStringArray = []
## A codex entry this unlocks when examined.
@export var codex_entry := ""

var times_used := 0


func interact() -> void:
	times_used += 1
	if codex_entry != "" and Game.unlock_codex(codex_entry):
		Messages.say("KESTREL: New codex entry: %s. Press [Tab] to read it." % codex_entry)
	if interacted.get_connections().size() > 0:
		interacted.emit()
		return
	var lines := first_look
	if times_used > 1 and not later_look.is_empty():
		lines = later_look
	Messages.play_conversation(Array(lines))
