extends Control

@onready var mission_button: Button = $LeftButtonsContainer/MissionButton
@onready var survival_button: Button = $LeftButtonsContainer/SurvivalButton
@onready var heroes_button: Button = $RightButtonsContainer/HeroesButton
@onready var options_button: Button = $RightButtonsContainer/OptionsButton
@onready var help_button: Button = $RightButtonsContainer/HelpButton
@onready var quit_button: Button = $RightButtonsContainer/QuitButton

func _ready():
	if mission_button:
		mission_button.pressed.connect(_on_mission_pressed)
	if survival_button:
		survival_button.pressed.connect(_on_survival_pressed)
	if heroes_button:
		heroes_button.pressed.connect(_on_heroes_pressed)
	if options_button:
		options_button.pressed.connect(_on_options_pressed)
	if help_button:
		help_button.pressed.connect(_on_help_pressed)
	if quit_button:
		quit_button.pressed.connect(_on_quit_pressed)

func _on_mission_pressed():
	AudioManager.play_sfx("buttondown")
	GameManager.start_game()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_survival_pressed():
	AudioManager.play_sfx("buttondown")
	# TODO: Implement survival mode
	GameManager.start_game()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_heroes_pressed():
	AudioManager.play_sfx("buttondown")
	# TODO: Implement heroes screen
	pass

func _on_options_pressed():
	AudioManager.play_sfx("buttondown")
	get_tree().change_scene_to_file("res://scenes/Options.tscn")

func _on_help_pressed():
	AudioManager.play_sfx("buttondown")
	# TODO: Implement help screen
	pass

func _on_quit_pressed():
	AudioManager.play_sfx("buttondown")
	if ScoreManager:
		ScoreManager.save_save_data()
	get_tree().quit()
