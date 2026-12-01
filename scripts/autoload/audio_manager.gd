extends Node

# AudioManager - musica y sfx ligeros para bajo rendimiento
# Usa AudioStreamPlayer simples, sin mezclas pesadas.

var music_player: AudioStreamPlayer
var sfx_pool: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE := 8

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_pool.append(p)

func play_music(stream: AudioStream, loop: bool = true) -> void:
	if stream == null:
		return
	music_player.stream = stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_sfx(stream: AudioStream, pitch: float = 1.0) -> void:
	if stream == null:
		return
	for p in sfx_pool:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = pitch
			p.play()
			return
	# si todos ocupados, usar el primero
	sfx_pool[0].stream = stream
	sfx_pool[0].pitch_scale = pitch
	sfx_pool[0].play()
