extends Control

@onready var new_high_score_label: Label = $Panel/NewHighScoreLabel
@onready var score_label: Label = $Panel/ScoreLabel
@onready var enemies_destroyed_label: Label = $Panel/StatsContainer/EnemiesDestroyedLabel
@onready var kill_percentage_label: Label = $Panel/StatsContainer/KillPercentageLabel
@onready var friendlies_destroyed_label: Label = $Panel/StatsContainer/FriendliesDestroyedLabel
@onready var level_reached_label: Label = $Panel/StatsContainer/LevelReachedLabel
@onready var try_again_button: Button = $Panel/ButtonsContainer/TryAgainButton
@onready var quit_button: Button = $Panel/ButtonsContainer/QuitButton

func _ready():
	if not GameManager:
		return
	
	# 检查是否新高分
	var is_new_high_score = ScoreManager.is_high_score(GameManager.total_score)
	if new_high_score_label:
		new_high_score_label.visible = is_new_high_score
	
	# 更新分数显示
	if score_label:
		score_label.text = str(GameManager.total_score)
	
	# 更新统计信息
	if enemies_destroyed_label:
		enemies_destroyed_label.text = "ENEMIES DESTROYED: " + str(GameManager.total_enemies_killed)
	
	# 计算击杀率
	var total_enemies = GameManager.total_enemies_killed + GameManager.enemies_escaped
	var kill_percentage = 0.0
	if total_enemies > 0:
		kill_percentage = float(GameManager.total_enemies_killed) / float(total_enemies) * 100
	if kill_percentage_label:
		kill_percentage_label.text = "KILL PERCENTAGE: " + str(int(kill_percentage)) + "%"
	
	# 友军伤害（暂时为0）
	if friendlies_destroyed_label:
		friendlies_destroyed_label.text = "FRIENDLIES DESTROYED: 0"
	
	# 到达关卡
	if level_reached_label:
		level_reached_label.text = "LEVEL REACHED: " + str(GameManager.current_level + 1)
	
	# 保存分数
	ScoreManager.add_high_score(GameManager.total_score, GameManager.current_level)
	ScoreManager.save_save_data()
	
	# 连接按钮
	if try_again_button:
		try_again_button.pressed.connect(_on_try_again_pressed)
	if quit_button:
		quit_button.pressed.connect(_on_quit_pressed)

func _on_try_again_pressed():
	AudioManager.play_sfx("buttondown")
	GameManager.start_game()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_quit_pressed():
	AudioManager.play_sfx("buttondown")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
