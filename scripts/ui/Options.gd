extends Control

@onready var sfx_slider: HSlider = $Panel/AudioSection/SFXSlider
@onready var music_slider: HSlider = $Panel/AudioSection/MusicSlider
@onready var fullscreen_check: CheckBox = $Panel/VideoSection/FullscreenCheck
@onready var resolution_option: OptionButton = $Panel/VideoSection/ResolutionOption
@onready var difficulty_option: OptionButton = $Panel/GameplaySection/DifficultyOption
@onready var done_button: Button = $Panel/DoneButton

var resolutions = [
	Vector2i(1920, 1080),
	Vector2i(1600, 900),
	Vector2i(1366, 768),
	Vector2i(1280, 720),
	Vector2i(1024, 576)
]

func _ready():
	_setup_audio()
	_setup_video()
	_setup_gameplay()
	if done_button:
		done_button.pressed.connect(_on_done_pressed)

func _setup_audio():
	if sfx_slider:
		var sfx_db = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))
		sfx_slider.value = db_to_linear(sfx_db) * 100
		sfx_slider.value_changed.connect(_on_sfx_changed)
	
	if music_slider:
		var music_db = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
		music_slider.value = db_to_linear(music_db) * 100
		music_slider.value_changed.connect(_on_music_changed)

func _setup_video():
	if fullscreen_check:
		fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	
	if resolution_option:
		resolution_option.clear()
		for i in range(resolutions.size()):
			var res = resolutions[i]
			resolution_option.add_item(str(res.x) + "x" + str(res.y), i)
		resolution_option.item_selected.connect(_on_resolution_selected)

func _setup_gameplay():
	if difficulty_option:
		difficulty_option.clear()
		difficulty_option.add_item("EASY", 0)
		difficulty_option.add_item("NORMAL", 1)
		difficulty_option.add_item("HARD", 2)
		difficulty_option.add_item("INSANE", 3)
		difficulty_option.item_selected.connect(_on_difficulty_selected)

func _on_sfx_changed(value: float):
	var volume_db = linear_to_db(value / 100.0)
	AudioManager.set_sfx_volume(volume_db)

func _on_music_changed(value: float):
	var volume_db = linear_to_db(value / 100.0)
	AudioManager.set_music_volume(volume_db)

func _on_fullscreen_toggled(enabled: bool):
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_resolution_selected(index: int):
	var res = resolutions[index]
	DisplayServer.window_set_size(res)

func _on_difficulty_selected(index: int):
	match index:
		0: GameManager.set_difficulty("easy")
		1: GameManager.set_difficulty("normal")
		2: GameManager.set_difficulty("hard")
		3: GameManager.set_difficulty("insane")

func _on_done_pressed():
	AudioManager.play_sfx("buttondown")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
