extends Node
## Music and sound effects that every scene shares.
## Added to the project as the "Sound" autoload. The music changes by itself with the scene,
## and every button in the game clicks.

const MUSIC := {
	"menu": preload("res://audio/music/menu.mp3"),
	"street": preload("res://audio/music/street.mp3"),
	"race": preload("res://audio/music/race.mp3"),
	"fight": preload("res://audio/music/fight.mp3"),
	"story": preload("res://audio/music/story.mp3"),
}
## Which music plays in which scene.
const SCENE_MUSIC := {
	"res://ui/main_menu.tscn": "menu",
	"res://ui/credits.tscn": "menu",
	"res://hub/hub.tscn": "street",
	"res://levels/circuit/circuit.tscn": "race",
	"res://levels/arena/arena.tscn": "fight",
	"res://cutscene/cutscene.tscn": "story",
}
const EFFECTS_FOLDER := "res://audio/sfx/%s.wav"

var music_player := AudioStreamPlayer.new()
var current_music := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player.bus = "Music"
	add_child(music_player)
	get_tree().node_added.connect(_on_node_added)
	get_tree().scene_changed.connect(_on_scene_changed)
	_on_scene_changed.call_deferred()


func _on_scene_changed() -> void:
	var scene := get_tree().current_scene
	if scene:
		play_music(SCENE_MUSIC.get(scene.scene_file_path, current_music))


## Fades the old music out and the new one in.
func play_music(track: String) -> void:
	if track == current_music or track == "":
		return
	current_music = track
	var stream: AudioStreamMP3 = MUSIC[track]
	stream.loop = true
	var tween := create_tween()
	if music_player.playing:
		tween.tween_property(music_player, "volume_db", -40.0, 0.6)
	tween.tween_callback(func() -> void:
		music_player.stream = stream
		music_player.play())
	tween.tween_property(music_player, "volume_db", -6.0, 0.8)


## Plays a sound effect once, not in 3D.
func play(effect: String, volume_db := 0.0, pitch := 1.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = load(EFFECTS_FOLDER % effect)
	player.bus = "Effects"
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


## Plays a sound effect from a place in the world, so it gets quieter with distance.
func play_at(effect: String, position: Vector3, volume_db := 0.0, pitch := 1.0) -> void:
	var scene := get_tree().current_scene
	if not scene is Node3D:
		play(effect, volume_db, pitch)
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = load(EFFECTS_FOLDER % effect)
	player.bus = "Effects"
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.finished.connect(player.queue_free)
	scene.add_child(player)
	player.global_position = position
	player.play()


## Gives every button a hover and click sound.
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.mouse_entered.connect(play.bind("ui_hover", -14.0))
		node.pressed.connect(play.bind("ui_click", -8.0))
