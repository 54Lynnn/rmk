extends Node2D

var scroll_speed: float = 0.0
var level_length: int = 10000
var current_level: int = 0
var distance_traveled: float = 0.0
var is_paused: bool = false
var current_wave: int = 0
var total_waves: int = 0

var player_tank: Node2D
var enemy_container: Node
var bullet_container: Node
var hud: CanvasLayer
var background_container: Node2D
var ground_container: Node2D
var pause_menu: CanvasLayer
var city_container: Node2D

var supply_helicopter_spawned: bool = false
var supply_drop_index: int = 0

func _ready():
	on_game_start()
	GameManager.level_completed.connect(_on_level_completed)
	GameManager.game_over.connect(_on_game_over)

func _on_level_completed(_level):
	# 等待自动拾取动画完成（给2秒时间让强化物飞向玩家）
	var tw = create_tween()
	tw.tween_interval(2.5)
	tw.tween_callback(func():
		get_tree().change_scene_to_file("res://scenes/Shop.tscn")
	)

func _on_game_over():
	var tw = create_tween()
	tw.tween_interval(1.0)
	tw.tween_callback(func():
		get_tree().change_scene_to_file("res://scenes/GameOver.tscn")
	)

func on_game_start():
	current_level = GameManager.current_level
	level_length = DataManager.get_level_length(current_level)
	var level_info = DataManager.get_level_info(current_level)
	scroll_speed = 100.0 + current_level * 10
	supply_helicopter_spawned = false
	supply_drop_index = 0
	setup_background()
	setup_city_background()
	setup_player()
	setup_containers()
	setup_wave_system()
	setup_hud()
	_show_get_ready()

func setup_background():
	background_container = Node2D.new()
	background_container.name = "BackgroundContainer"
	add_child(background_container)
	if background_container:
		var bg = ColorRect.new()
		bg.color = _get_bg_color(current_level)
		bg.size = Vector2(1920, 1080)
		bg.position = Vector2(0, 0)
		bg.z_index = -10
		background_container.add_child(bg)
	ground_container = Node2D.new()
	ground_container.name = "GroundContainer"
	add_child(ground_container)
	
	# 道路
	var road = ColorRect.new()
	road.color = Color(0.3, 0.3, 0.3)
	road.size = Vector2(1920 * 10, 80)
	road.position = Vector2(0, 960)
	road.z_index = 5
	ground_container.add_child(road)
	
	# 道路标线
	for i in range(50):
		var line = ColorRect.new()
		line.color = Color(1, 1, 1, 0.8)
		line.size = Vector2(40, 4)
		line.position = Vector2(i * 80, 995)
		line.z_index = 6
		ground_container.add_child(line)

func setup_city_background():
	city_container = Node2D.new()
	city_container.name = "CityContainer"
	city_container.z_index = -5
	add_child(city_container)
	
	# 生成城市建筑背景
	var building_colors = [
		Color(0.6, 0.5, 0.4),
		Color(0.5, 0.45, 0.35),
		Color(0.7, 0.6, 0.5),
		Color(0.55, 0.5, 0.4),
		Color(0.65, 0.55, 0.45)
	]
	
	var building_positions = [
		Vector2(100, 600), Vector2(250, 550), Vector2(400, 620),
		Vector2(550, 580), Vector2(700, 640), Vector2(850, 560),
		Vector2(1000, 610), Vector2(1150, 570), Vector2(1300, 630),
		Vector2(1450, 590), Vector2(1600, 650), Vector2(1750, 580),
		Vector2(1900, 620), Vector2(2050, 560), Vector2(2200, 640)
	]
	
	var building_sizes = [
		Vector2(80, 300), Vector2(60, 350), Vector2(100, 280),
		Vector2(70, 320), Vector2(90, 260), Vector2(50, 380),
		Vector2(85, 310), Vector2(65, 340), Vector2(95, 270),
		Vector2(75, 330), Vector2(55, 370), Vector2(80, 300),
		Vector2(70, 320), Vector2(90, 280), Vector2(60, 360)
	]
	
	for i in range(building_positions.size()):
		var building = ColorRect.new()
		building.color = building_colors[i % building_colors.size()]
		building.size = building_sizes[i]
		building.position = building_positions[i]
		building.z_index = -5
		city_container.add_child(building)
		
		# 添加窗户
		for row in range(5):
			for col in range(3):
				var window = ColorRect.new()
				window.color = Color(0.8, 0.9, 1, 0.6)
				window.size = Vector2(8, 12)
				window.position = building_positions[i] + Vector2(10 + col * 25, 20 + row * 30)
				window.z_index = -4
				city_container.add_child(window)

func _get_bg_color(level: int) -> Color:
	match level:
		0: return Color(0.9, 0.85, 0.75)  # 训练场 - 明亮
		1: return Color(0.8, 0.75, 0.65)  # 边境 - 黄昏
		2: return Color(0.7, 0.6, 0.5)   # 工业区 - 棕色
		3: return Color(0.6, 0.7, 0.8)   # 海军基地 - 蓝色
		4: return Color(0.8, 0.8, 0.7)   # 机场 - 灰白
		5: return Color(0.5, 0.6, 0.7)   # 山地 - 灰蓝
		6: return Color(0.9, 0.8, 0.6)   # 沙漠 - 黄色
		7: return Color(0.4, 0.7, 0.5)   # 丛林 - 绿色
		8: return Color(0.6, 0.4, 0.3)   # 城市 - 棕色
		9: return Color(0.9, 0.5, 0.3)   # 首都 - 橙红
		_: return Color(0.5, 0.5, 0.5)

func setup_player():
	player_tank = load("res://scenes/player/Tank.tscn").instantiate()
	player_tank.position = Vector2(200, 850)
	add_child(player_tank)
	player_tank.connect("tank_destroyed", Callable(self, "_on_player_destroyed"))

func setup_containers():
	enemy_container = Node.new()
	enemy_container.name = "EnemyContainer"
	add_child(enemy_container)
	bullet_container = Node.new()
	bullet_container.name = "BulletContainer"
	add_child(bullet_container)

func setup_wave_system():
	current_wave = 0
	total_waves = GameManager.get_total_waves_for_level(current_level)
	WaveManager.start_level(current_level)
	WaveManager.connect("enemy_spawned", Callable(self, "_spawn_enemy"))
	WaveManager.connect("wave_started", Callable(self, "_on_wave_started"))
	WaveManager.connect("all_waves_completed", Callable(self, "_on_all_waves_completed"))

func setup_hud():
	hud = load("res://scenes/ui/HUD.tscn").instantiate()
	add_child(hud)

func _process(delta):
	if (GameManager.game_state == GameManager.GameState.PLAYING or GameManager.game_state == GameManager.GameState.BOSS_FIGHT) and not is_paused:
		_update_scroll(delta)
		WaveManager.update_wave(delta, scroll_speed)

func _update_scroll(delta):
	distance_traveled += scroll_speed * delta
	if distance_traveled >= level_length:
		distance_traveled = level_length
		GameManager.complete_level()

	# 检查是否需要生成救援直升机（关卡进度1/3处）
	var progress = distance_traveled / level_length
	if not supply_helicopter_spawned and progress >= 0.33:
		_spawn_supply_helicopter()

	scroll_speed = min(300, 100 + current_level * 10 + int(distance_traveled / 1000) * 10)

	# 滚动地面
	if ground_container:
		for child in ground_container.get_children():
			child.position.x -= scroll_speed * delta
			if child.position.x < -1920:
				child.position.x += 1920 * 10

	# 滚动城市背景（较慢）
	if city_container:
		for child in city_container.get_children():
			child.position.x -= scroll_speed * 0.3 * delta
			if child.position.x < -200:
				child.position.x += 2200

func _spawn_enemy(craft_id: String):
	if not enemy_container:
		return
	var enemy_scene = load("res://scenes/enemies/Enemy.tscn")
	if not enemy_scene:
		return
	var enemy = enemy_scene.instantiate()
	# 使用新框架初始化
	enemy.initialize_by_id(craft_id)
	var y_pos = randf_range(100, 800)
	enemy.position = Vector2(1920 + 100, y_pos)
	enemy_container.add_child(enemy)
	enemy.connect("enemy_destroyed", Callable(self, "_on_enemy_destroyed"))
	enemy.connect("enemy_off_screen", Callable(self, "_on_enemy_offscreen"))

func _on_wave_started(wave_num: int, total: int, _info):
	current_wave = wave_num
	AudioManager.play_sfx("alert")

func _on_all_waves_completed():
	if GameManager.has_boss(current_level):
		var boss_name = GameManager.get_level_boss(current_level)
		_show_boss_encounter(boss_name)
	else:
		GameManager.complete_level()

func _show_boss_encounter(boss_name: String):
	GameManager.game_state = GameManager.GameState.PAUSED
	
	var encounter_layer = CanvasLayer.new()
	encounter_layer.name = "BossEncounterLayer"
	
	# 半透明背景
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.4)
	overlay.size = Vector2(1920, 1080)
	encounter_layer.add_child(overlay)
	
	# Boss名称和攻击方式
	var boss_data = _get_boss_data(boss_name)
	
	# 遭遇文字
	var encounter_label = Label.new()
	encounter_label.text = "ENCOUNTERED: " + boss_name
	encounter_label.position = Vector2(560, 350)
	encounter_label.size = Vector2(800, 60)
	encounter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	encounter_label.add_theme_font_size_override("font_size", 36)
	encounter_label.add_theme_color_override("font_color", Color.WHITE)
	encounter_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	encounter_label.add_theme_constant_override("shadow_offset_x", 3)
	encounter_label.add_theme_constant_override("shadow_offset_y", 3)
	encounter_layer.add_child(encounter_label)
	
	# 攻击方式列表
	var attacks_label = Label.new()
	attacks_label.text = "\n".join(PackedStringArray(boss_data["attacks"]))
	attacks_label.position = Vector2(660, 420)
	attacks_label.size = Vector2(600, 150)
	attacks_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	attacks_label.add_theme_font_size_override("font_size", 28)
	attacks_label.add_theme_color_override("font_color", Color(1, 0.8, 0.8))
	attacks_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	attacks_label.add_theme_constant_override("shadow_offset_x", 2)
	attacks_label.add_theme_constant_override("shadow_offset_y", 2)
	encounter_layer.add_child(attacks_label)
	
	add_child(encounter_layer)
	
	# 显示危险警告
	_show_danger_warning()
	
	# 3秒后开始Boss战
	var tween = create_tween()
	tween.tween_interval(3.0)
	tween.tween_callback(func():
		encounter_layer.queue_free()
		_spawn_boss(boss_name)
	)

func _show_danger_warning():
	var danger_layer = CanvasLayer.new()
	danger_layer.name = "DangerLayer"
	
	var danger_label = Label.new()
	danger_label.text = "DANGER!"
	danger_label.position = Vector2(760, 200)
	danger_label.size = Vector2(400, 80)
	danger_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	danger_label.add_theme_font_size_override("font_size", 48)
	danger_label.add_theme_color_override("font_color", Color(1, 0, 0))
	danger_label.add_theme_color_override("font_shadow_color", Color(0.5, 0, 0))
	danger_label.add_theme_constant_override("shadow_offset_x", 4)
	danger_label.add_theme_constant_override("shadow_offset_y", 4)
	danger_layer.add_child(danger_label)
	
	get_tree().root.add_child(danger_layer)
	
	# 闪烁效果
	var blink_tween = create_tween()
	blink_tween.tween_property(danger_label, "modulate:a", 0.2, 0.3)
	blink_tween.tween_property(danger_label, "modulate:a", 1.0, 0.3)
	blink_tween.set_loops(5)
	
	# 2秒后移除
	var remove_tween = create_tween()
	remove_tween.tween_interval(2.0)
	remove_tween.tween_callback(func():
		danger_layer.queue_free()
	)

func _get_boss_data(boss_name: String) -> Dictionary:
	match boss_name:
		"H-BOT":
			return {
				"name": "H-BOT",
				"attacks": ["- CRUSHING ATTACK", "- HOMING MISSILES", "- EYE BEAMS"],
				"health": 2000,
				"speed": 0.5
			}
		"MEGATRON":
			return {
				"name": "MEGATRON",
				"attacks": ["- LASER CANNON", "- MISSILE SALVO", "- SHIELD BASH"],
				"health": 3000,
				"speed": 0.3
			}
		_:
			return {
				"name": boss_name,
				"attacks": ["- UNKNOWN ATTACKS"],
				"health": 1500,
				"speed": 0.5
			}

func _spawn_boss(boss_name: String):
	var boss_scene = load("res://scenes/bosses/Boss.tscn")
	if not boss_scene:
		return
	var boss = boss_scene.instantiate()
	var encounter_times = _get_boss_encounter_count(boss_name)
	var level_str = "Level1"
	if encounter_times > 0:
		level_str = "Level2"
	boss.initialize(boss_name, level_str)
	boss.position = Vector2(1600, 500)
	enemy_container.add_child(boss)
	boss.connect("boss_defeated", Callable(self, "_on_boss_defeated"))
	boss.connect("boss_health_changed", Callable(self, "_on_boss_health_changed"))
	GameManager.game_state = GameManager.GameState.BOSS_FIGHT
	
	# 显示Boss血条
	if hud:
		hud.update_boss_health_bar(boss_name, 1.0)

func _on_boss_health_changed(boss_name: String, health_ratio: float):
	if hud:
		hud.update_boss_health_bar(boss_name, health_ratio)

func _get_boss_encounter_count(boss_name: String) -> int:
	var count = 0
	for level in range(current_level):
		if GameManager.get_level_boss(level) == boss_name:
			count += 1
	return count

func _on_enemy_destroyed(_enemy, _points):
	WaveManager.on_enemy_destroyed()
	GameManager.add_score(_points)
	GameManager.enemies_killed += 1

func _on_enemy_offscreen(_enemy):
	pass

func _on_boss_defeated(_boss_name):
	GameManager.complete_level()

func _on_player_destroyed():
	AudioManager.play_sfx("tankexplode")
	ParticleManager.big_explosion(player_tank.global_position)
	if GameManager.lives > 0:
		_respawn_player()
	else:
		GameManager.game_state = GameManager.GameState.GAME_OVER

func _respawn_player():
	player_tank.position = Vector2(200, 850)
	player_tank.health = player_tank.max_health
	player_tank.invulnerable = true
	player_tank.invul_timer = 2.0
	# 死亡后重置关卡强化属性
	player_tank.reset_powerups()
	GameManager.game_state = GameManager.GameState.PLAYING

func _input(event):
	if event.is_action_pressed("pause"):
		_toggle_pause()
	# 暂停时按空格或点击继续
	if is_paused and (event.is_action_pressed("p1_shoot") or event is InputEventMouseButton):
		_toggle_pause()

func _toggle_pause():
	is_paused = not is_paused
	if is_paused:
		GameManager.pause_game()
		_show_pause_menu()
	else:
		GameManager.pause_game()
		_hide_pause_menu()

func _show_get_ready():
	GameManager.game_state = GameManager.GameState.PAUSED
	var get_ready_layer = CanvasLayer.new()
	get_ready_layer.name = "GetReadyLayer"
	
	# 背景暗化
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.3)
	overlay.size = Vector2(1920, 1080)
	get_ready_layer.add_child(overlay)
	
	# GET READY 文字
	var get_ready_label = Label.new()
	get_ready_label.text = "GET READY"
	get_ready_label.position = Vector2(660, 400)
	get_ready_label.size = Vector2(600, 120)
	get_ready_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	get_ready_label.add_theme_font_size_override("font_size", 72)
	get_ready_label.add_theme_color_override("font_color", Color(1, 0.6, 0))
	get_ready_label.add_theme_color_override("font_shadow_color", Color(0.5, 0.2, 0))
	get_ready_label.add_theme_constant_override("shadow_offset_x", 4)
	get_ready_label.add_theme_constant_override("shadow_offset_y", 4)
	get_ready_layer.add_child(get_ready_label)
	
	add_child(get_ready_layer)
	
	# 3秒后开始游戏
	var tween = create_tween()
	tween.tween_interval(3.0)
	tween.tween_callback(func():
		get_ready_layer.queue_free()
		GameManager.game_state = GameManager.GameState.PLAYING
	)
	
	# 文字闪烁效果
	var blink_tween = create_tween()
	blink_tween.tween_property(get_ready_label, "modulate:a", 0.3, 0.5)
	blink_tween.tween_property(get_ready_label, "modulate:a", 1.0, 0.5)
	blink_tween.set_loops(3)

func _show_pause_menu():
	if not pause_menu:
		pause_menu = CanvasLayer.new()
		
		# 半透明背景
		var overlay = ColorRect.new()
		overlay.color = Color(0, 0, 0, 0.6)
		overlay.size = Vector2(1920, 1080)
		pause_menu.add_child(overlay)
		
		# 暂停提示文字
		var pause_label = Label.new()
		pause_label.text = "Paused - Press spacebar or click anywhere to continue"
		pause_label.position = Vector2(460, 500)
		pause_label.size = Vector2(1000, 60)
		pause_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pause_label.add_theme_font_size_override("font_size", 28)
		pause_label.add_theme_color_override("font_color", Color.WHITE)
		pause_label.add_theme_color_override("font_shadow_color", Color.BLACK)
		pause_label.add_theme_constant_override("shadow_offset_x", 2)
		pause_label.add_theme_constant_override("shadow_offset_y", 2)
		pause_menu.add_child(pause_label)
		
		add_child(pause_menu)

func _hide_pause_menu():
	if pause_menu:
		pause_menu.queue_free()
		pause_menu = null
	is_paused = false
	GameManager.pause_game()

func _on_main_menu_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func get_level_progress() -> float:
	if level_length > 0:
		return distance_traveled / level_length
	return 0.0

func _spawn_supply_helicopter():
	supply_helicopter_spawned = true

	var heli_scene = load("res://scenes/items/SupplyHelicopter.tscn")
	if not heli_scene:
		return

	var heli = heli_scene.instantiate()
	# 设置投放位置为屏幕中央
	heli.set_drop_position_x(960)

	# 决定投放哪种强化物
	var power_type = _get_next_supply_type()
	heli.set_drop_type(power_type)

	heli.connect("supply_dropped", Callable(self, "_on_supply_dropped"))
	add_child(heli)

	# 显示提示
	_show_supply_warning()

func _get_next_supply_type() -> int:
	# 根据当前关卡和玩家状态决定投放哪种强化物
	var current_level = GameManager.current_level

	# 第一关不掉落子弹威力
	if current_level == 0:
		# 第一关只掉落子弹数量或射速
		var rand = randi() % 2
		if rand == 0:
			return 1  # BULLET_COUNT
		else:
			return 2  # FIRE_RATE

	# 从第二关开始，按顺序循环投放三种强化物
	# 0=BULLET_POWER, 1=BULLET_COUNT, 2=FIRE_RATE
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player = players[0]
		# 检查哪些强化还可以继续获得
		var available_types = []

		# 子弹威力 - 从第二关开始可以掉落
		if current_level >= 1:
			available_types.append(0)  # BULLET_POWER

		# 子弹数量 - 最多到7
		if player.bullet_count < 7:
			available_types.append(1)  # BULLET_COUNT

		# 射击速度 - 最多到1秒6发
		if player.get_shots_per_second() < 6.0:
			available_types.append(2)  # FIRE_RATE

		if available_types.size() > 0:
			# 按顺序循环选择
			var type = available_types[supply_drop_index % available_types.size()]
			supply_drop_index += 1
			return type

	# 默认返回子弹威力
	return 0

func _on_supply_dropped(drop_pos: Vector2, power_type: int):
	var power_up_scene = load("res://scenes/items/PowerUp.tscn")
	if not power_up_scene:
		return
	var power_up = power_up_scene.instantiate()
	power_up.position = drop_pos
	power_up.set_power_up_type(power_type)
	add_child(power_up)

func _show_supply_warning():
	var warning_layer = CanvasLayer.new()
	warning_layer.name = "SupplyWarningLayer"

	var warning_label = Label.new()
	warning_label.text = "SUPPLY INCOMING!"
	warning_label.position = Vector2(660, 150)
	warning_label.size = Vector2(600, 60)
	warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_label.add_theme_font_size_override("font_size", 36)
	warning_label.add_theme_color_override("font_color", Color(0, 1, 0))
	warning_label.add_theme_color_override("font_shadow_color", Color(0, 0.5, 0))
	warning_label.add_theme_constant_override("shadow_offset_x", 3)
	warning_label.add_theme_constant_override("shadow_offset_y", 3)
	warning_layer.add_child(warning_label)

	add_child(warning_layer)

	# 2秒后移除
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_callback(func():
		warning_layer.queue_free()
	)

	# 闪烁效果
	var blink_tween = create_tween()
	blink_tween.tween_property(warning_label, "modulate:a", 0.3, 0.3)
	blink_tween.tween_property(warning_label, "modulate:a", 1.0, 0.3)
	blink_tween.set_loops(3)
