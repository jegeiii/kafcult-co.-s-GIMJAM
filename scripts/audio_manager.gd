extends Node

@onready var music_player := AudioStreamPlayer.new()

func _ready():
	music_player.bus = "Music"
	add_child(music_player)
	bgm_player.bus = "Music"
	add_child(bgm_player)
	bgm_player.stream = load(bgms[0])
	bgm()

@onready var bgms: Array[String] = [
	"res://audio/Eerie_BGM_Slow.wav",
	"res://audio/Eerie_BGM_Escalated ver.wav",
	"res://audio/Eerie_BGM_Distorted_Whatever_Thingamajig_What the hell(1).wav.wav"
]
@onready var bgm_player := AudioStreamPlayer.new()

var bgm_idx = 0
func bgm():
	bgm_player.play()
	var random_idx: int = randi_range(0, 2)
	while bgm_idx == random_idx:
		random_idx = randi_range(0, 2)
	bgm_idx = random_idx
	await bgm_player.finished
	bgm_player.stream = load(bgms[bgm_idx])
	bgm()

func play_sfx(sound_path: String, pitch := 1.0):
	var player := AudioStreamPlayer.new()
	var sound = load(sound_path)

	player.stream = sound
	player.bus = "SFX"
	player.pitch_scale = pitch

	add_child(player)
	player.play()
	
	player.finished.connect(player.queue_free)


func play_music(music: AudioStream):
	if music_player.stream == music and music_player.playing:
		return

	music_player.stream = music
	
	if not music_player.finished.is_connected(_on_music_finished):
		music_player.finished.connect(_on_music_finished)
	
	music_player.play()

func pause_music():
	music_player.stream_paused = true

func resume_music():
	music_player.stream_paused = false
	
func _on_music_finished():
	music_player.play()
