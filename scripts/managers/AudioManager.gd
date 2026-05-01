extends Node

var music_bus: int
var sfx_bus: int
var music_playing: bool = false
var current_music: AudioStream = null

var sfx_cache: Dictionary = {}

func _ready():
	music_bus = AudioServer.get_bus_index("Music")
	sfx_bus = AudioServer.get_bus_index("SFX")
	if music_bus == -1:
		music_bus = AudioServer.get_bus_index("Master")
	if sfx_bus == -1:
		sfx_bus = AudioServer.get_bus_index("Master")

func play_music(stream: AudioStream, volume: float = -10.0):
	if current_music == stream and music_playing:
		return
	current_music = stream
	var player = AudioStreamPlayer.new()
	player.bus = "Music" if music_bus >= 0 else "Master"
	player.stream = stream
	player.volume_db = volume
	player.autoplay = true
	add_child(player)
	player.connect("finished", Callable(player, "queue_free"))
	music_playing = true

func stop_music():
	for child in get_children():
		if child is AudioStreamPlayer:
			child.stop()
			child.queue_free()
	music_playing = false
	current_music = null

func play_sfx(name: String, volume: float = 0.0):
	var path = "res://assets/audio/" + name + ".ogg"
	if not sfx_cache.has(path):
		var stream = load(path) as AudioStream
		if not stream:
			return
		sfx_cache[path] = stream
	var player = AudioStreamPlayer2D.new()
	player.bus = "SFX" if sfx_bus >= 0 else "Master"
	player.stream = sfx_cache[path]
	player.volume_db = volume
	add_child(player)
	player.play()
	player.connect("finished", Callable(player, "queue_free"))

func play_sfx_at_position(name: String, position: Vector2, volume: float = 0.0):
	var path = "res://assets/audio/" + name + ".ogg"
	if not sfx_cache.has(path):
		var stream = load(path) as AudioStream
		if not stream:
			return
		sfx_cache[path] = stream
	var player = AudioStreamPlayer2D.new()
	player.bus = "SFX" if sfx_bus >= 0 else "Master"
	player.stream = sfx_cache[path]
	player.volume_db = volume
	player.position = position
	add_child(player)
	player.play()
	player.connect("finished", Callable(player, "queue_free"))

func set_music_volume(volume: float):
	var idx = AudioServer.get_bus_index("Music")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, volume)

func set_sfx_volume(volume: float):
	var idx = AudioServer.get_bus_index("SFX")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, volume)

func preload_sfx(names: Array):
	for name in names:
		var path = "res://assets/audio/" + name + ".ogg"
		if not sfx_cache.has(path):
			var stream = load(path) as AudioStream
			if stream:
				sfx_cache[path] = stream
