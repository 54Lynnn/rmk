extends Control

@onready var scores_container: VBoxContainer = $ScoresContainer
@onready var back_button: Button = $BackButton

func _ready():
	_populate_scores()
	if back_button:
		back_button.pressed.connect(_on_back_pressed)

func _populate_scores():
	var scores = ScoreManager.get_high_scores()
	for i in range(min(scores.size(), 10)):
		var entry = scores[i]
		var hbox = HBoxContainer.new()
		var rank = Label.new()
		rank.text = "#" + str(i + 1)
		rank.size_flags_horizontal = SIZE_EXPAND
		var score_val = Label.new()
		score_val.text = str(entry.get("score", 0))
		score_val.size_flags_horizontal = SIZE_EXPAND
		hbox.add_child(rank)
		hbox.add_child(score_val)
		scores_container.add_child(hbox)

func _on_back_pressed():
	AudioManager.play_sfx("buttonup")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
