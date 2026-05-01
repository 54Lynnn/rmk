extends CanvasLayer

@onready var score_label: Label = $TopBar/ScoreLabel
@onready var health_bar: ProgressBar = $TopBar/HealthContainer/HealthBar
@onready var wave_label: Label = $WaveLabel
@onready var progress_bar: ProgressBar = $TopBar/ProgressBar
@onready var combo_label: Label = $ComboLabel
@onready var menu_button: Button = $TopBar/MenuButton
@onready var lives_container: HBoxContainer = $LivesContainer

func _ready():
	_update_display()
	_update_lives_display()
	GameManager.score_updated.connect(_on_score_updated)
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.wave_changed.connect(_on_wave_changed)
	if menu_button:
		menu_button.pressed.connect(_on_menu_pressed)

func _process(_delta):
	if GameManager.game_state == GameManager.GameState.PLAYING or GameManager.game_state == GameManager.GameState.BOSS_FIGHT:
		var game = get_node("/root/Game")
		if game and game.has_method("get_level_progress"):
			var progress = game.get_level_progress()
			progress_bar.value = progress * 100
		if combo_label and GameManager.combo_count > 1:
			combo_label.text = "COMBO x" + str(GameManager.combo_count)
			combo_label.visible = true
		elif combo_label:
			combo_label.visible = false

func _on_menu_pressed():
	AudioManager.play_sfx("buttondown")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_score_updated(_score):
	_update_display()

func _on_health_changed(health: int, max_health: int):
	health_bar.value = float(health) / float(max_health) * 100
	if health_bar.value < 25:
		health_bar.modulate = Color.RED
	elif health_bar.value < 50:
		health_bar.modulate = Color.YELLOW
	else:
		health_bar.modulate = Color.GREEN

func _on_wave_changed(wave: int, total: int):
	if wave_label:
		wave_label.text = "WAVE " + str(wave) + "/" + str(total)

func _update_display():
	if score_label:
		score_label.text = str(GameManager.score)
	if health_bar:
		health_bar.value = float(GameManager.health) / float(GameManager.max_health) * 100
	_update_lives_display()

func _update_lives_display():
	if not lives_container:
		return
	var lives = GameManager.lives if GameManager.lives >= 0 else 0
	for i in range(lives_container.get_child_count()):
		var icon = lives_container.get_child(i)
		if icon is Label:
			icon.visible = i < lives

func update_boss_health_bar(boss_name: String, health_ratio: float):
	var boss_bar = $BossHealthBar
	if boss_bar:
		boss_bar.visible = true
		boss_bar.value = health_ratio * 100
		var boss_name_label = $BossHealthBar/BossName
		if boss_name_label:
			boss_name_label.text = boss_name

func hide_boss_health_bar():
	var boss_bar = $BossHealthBar
	if boss_bar:
		boss_bar.visible = false
