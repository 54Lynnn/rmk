extends Node2D

signal boss_defeated(boss_name)
signal boss_attacked(attack_type)
signal boss_health_changed(boss_name, health_ratio)

var boss_name: String = ""
var encounter_level: int = 1
var health: int = 1000
var max_health: int = 1000
var score_value: int = 10000
var alive: bool = true
var state: String = "enter"
var state_timer: float = 0.0
var screen_width: float = 0
var screen_height: float = 0
var attack_pattern: int = 0
var move_direction: int = 1

func _ready():
	screen_width = get_viewport_rect().size.x
	screen_height = get_viewport_rect().size.y
	scale = Vector2(2, 2)
	modulate = Color(Color.WHITE, 0)
	add_to_group("enemies")

func _draw():
	if not alive:
		return
	
	match boss_name:
		"H-BOT":
			_draw_h_bot()
		"MEGATRON":
			_draw_megatron()
		_:
			_draw_default_boss()

func _draw_h_bot():
	# H-BOT - 大型机器人Boss
	var body_color = Color(0.6, 0.6, 0.7)
	var dark_color = Color(0.3, 0.3, 0.4)
	var red_color = Color(0.8, 0.2, 0.2)
	
	# 底座
	draw_rect(Rect2(-60, 80, 120, 40), dark_color)
	draw_rect(Rect2(-60, 80, 120, 40), Color.BLACK, false, 2)
	
	# 主体
	draw_rect(Rect2(-50, -20, 100, 100), body_color)
	draw_rect(Rect2(-50, -20, 100, 100), Color.BLACK, false, 2)
	
	# 胸部装甲
	draw_rect(Rect2(-40, -10, 80, 60), Color(0.5, 0.5, 0.6))
	
	# 蓝色核心
	draw_rect(Rect2(-15, 10, 30, 20), Color(0.2, 0.6, 1))
	draw_rect(Rect2(-15, 10, 30, 20), Color(0, 0.4, 0.8), false, 2)
	
	# 头部
	draw_circle(Vector2(0, -40), 25, body_color)
	draw_circle(Vector2(0, -40), 25, Color.BLACK, false, 2)
	
	# 头盔
	draw_circle(Vector2(0, -45), 20, Color(0.5, 0.5, 0.6))
	
	# 红色眼睛
	draw_circle(Vector2(-8, -42), 5, red_color)
	draw_circle(Vector2(8, -42), 5, red_color)
	
	# 左臂导弹发射器
	draw_rect(Rect2(-80, -10, 30, 60), dark_color)
	for i in range(3):
		for j in range(2):
			draw_circle(Vector2(-75 + j * 10, -5 + i * 15), 4, red_color)
	
	# 右臂导弹发射器
	draw_rect(Rect2(50, -10, 30, 60), dark_color)
	for i in range(3):
		for j in range(2):
			draw_circle(Vector2(55 + j * 10, -5 + i * 15), 4, red_color)
	
	# 腿部
	draw_rect(Rect2(-30, 80, 20, 40), dark_color)
	draw_rect(Rect2(10, 80, 20, 40), dark_color)

func _draw_megatron():
	# MEGATRON - 更大型机器人
	var body_color = Color(0.4, 0.4, 0.5)
	var dark_color = Color(0.2, 0.2, 0.3)
	
	# 大型底座
	draw_rect(Rect2(-80, 100, 160, 50), dark_color)
	
	# 主体
	draw_rect(Rect2(-60, -40, 120, 140), body_color)
	
	# 头部
	draw_rect(Rect2(-30, -70, 60, 40), Color(0.5, 0.5, 0.6))
	
	# 单眼
	draw_circle(Vector2(0, -55), 10, Color(1, 0, 0))
	
	# 大型炮管
	draw_rect(Rect2(60, -20, 80, 30), Color(0.3, 0.3, 0.4))
	draw_circle(Vector2(140, -5), 15, Color(0.8, 0.2, 0.2))

func _draw_default_boss():
	draw_circle(Vector2.ZERO, 40, Color(0.8, 0.1, 0.1))
	draw_circle(Vector2.ZERO, 40, Color.BLACK, false, 3)
	draw_circle(Vector2(0, -10), 15, Color(1, 0.8, 0.2))
	draw_circle(Vector2(0, -10), 8, Color(1, 0.3, 0.3))
	draw_rect(Rect2(-30, 20, 60, 10), Color(0.6, 0.1, 0.1))

func initialize(name_id: String, level: String = "Level1"):
	boss_name = name_id
	var boss_info = DataManager.get_boss_info(name_id)
	if boss_info.is_empty():
		return
	var level_info = boss_info.get(level, {})
	if level_info.is_empty() and level == "Level2":
		level_info = boss_info.get("Level1", {})
	var lvl_info = level_info.duplicate()
	health = lvl_info.get("armor", 1000)
	max_health = health
	score_value = lvl_info.get("score", 10000)
	if level == "Level2":
		encounter_level = 2
		scale = Vector2(2.5, 2.5)
	else:
		encounter_level = 1
	entry_animation()

func entry_animation():
	state = "enter"
	position = Vector2(screen_width + 100, screen_height * 0.5)
	state_timer = 0.0
	var tw = create_tween()
	tw.tween_property(self, "position:x", screen_width * 0.75, 2.0)
	tw.parallel().tween_property(self, "modulate:a", 1.0, 1.0)
	tw.tween_callback(_start_boss_fight)

func _start_boss_fight():
	state = "idle"
	state_timer = 0.0
	GameManager.game_state = GameManager.GameState.BOSS_FIGHT
	GameManager.emit_signal("boss_spawned", boss_name)

func _process(delta):
	if not alive:
		return
	state_timer += delta
	match state:
		"idle":
			_idle_behavior(delta)
		"attack":
			_attack_behavior(delta)
		"special":
			_special_behavior(delta)
	
	# Boss移动
	_move_boss(delta)
	queue_redraw()

func _move_boss(delta):
	# 上下移动
	position.y += move_direction * 50 * delta
	if position.y < 200:
		move_direction = 1
	elif position.y > 700:
		move_direction = -1

func _idle_behavior(delta):
	if state_timer > 2.0:
		state_timer = 0.0
		state = "attack"
		attack_pattern = (attack_pattern + 1) % 3

func _attack_behavior(delta):
	match boss_name:
		"H-BOT":
			_h_bot_attack(delta)
		"MEGATRON":
			_megatron_attack(delta)
		_:
			_default_attack(delta)

func _h_bot_attack(delta):
	match attack_pattern:
		0:  # 粉碎攻击 - 发射大子弹
			if state_timer > 0.5:
				state_timer = 0.0
				_fire_large_bullet()
			if state_timer > 3.0:
				state = "idle"
		1:  # 追踪导弹
			if state_timer > 1.0:
				state_timer = 0.0
				_fire_homing_missiles()
			if state_timer > 4.0:
				state = "idle"
		2:  # 眼束激光
			if state_timer > 0.3:
				state_timer = 0.0
				_fire_eye_beams()
			if state_timer > 2.0:
				state = "idle"

func _megatron_attack(delta):
	match attack_pattern:
		0:  # 激光炮
			if state_timer > 0.8:
				state_timer = 0.0
				_fire_laser()
			if state_timer > 3.0:
				state = "idle"
		1:  # 导弹齐射
			if state_timer > 0.2:
				state_timer = 0.0
				_fire_missile_salvo()
			if state_timer > 2.0:
				state = "idle"
		2:  # 护盾撞击
			if state_timer > 1.0:
				state_timer = 0.0
				_shield_bash()
			if state_timer > 2.0:
				state = "idle"

func _default_attack(delta):
	if state_timer > 1.0:
		state_timer = 0.0
		_fire_large_bullet()
	if state_timer > 3.0:
		state = "idle"

func _special_behavior(delta):
	state = "idle"

func _fire_large_bullet():
	var bullet = load("res://scenes/weapons/Bullet.tscn")
	if bullet:
		var b = bullet.instantiate()
		b.position = global_position + Vector2(-60, 0)
		b.direction = Vector2.LEFT
		b.speed = 400.0
		b.damage = 2
		b.set_owner_type(1)
		get_parent().add_child(b)

func _fire_homing_missiles():
	var missile = load("res://scenes/weapons/Missile.tscn")
	if missile:
		var m = missile.instantiate()
		m.position = global_position + Vector2(-80, -20)
		m.direction = Vector2.LEFT
		m.speed = 300.0
		m.set_owner_type(1)
		m._find_player()
		get_parent().add_child(m)

func _fire_eye_beams():
	# 眼束激光 - 向下发射
	var laser = load("res://scenes/weapons/Laser.tscn")
	if laser:
		var l = laser.instantiate()
		l.position = global_position + Vector2(0, 40)
		l.direction = Vector2.DOWN
		l.set_owner_type(1)
		get_parent().add_child(l)

func _fire_laser():
	var laser = load("res:\/scenes/weapons/Laser.tscn")
	if laser:
		var l = laser.instantiate()
		l.position = global_position + Vector2(-60, 0)
		l.direction = Vector2.LEFT
		l.set_owner_type(1)
		get_parent().add_child(l)

func _fire_missile_salvo():
	for i in range(3):
		var missile = load("res://scenes/weapons/Missile.tscn")
		if missile:
			var m = missile.instantiate()
			m.position = global_position + Vector2(-80, -20 + i * 20)
			m.direction = Vector2.LEFT.rotated(randf_range(-0.3, 0.3))
			m.speed = 250.0
			m.set_owner_type(1)
			get_parent().add_child(m)

func _shield_bash():
	# 护盾撞击 - 向前冲刺
	var tween = create_tween()
	tween.tween_property(self, "position:x", position.x - 200, 0.5)
	tween.tween_property(self, "position:x", screen_width * 0.75, 1.0)

func take_damage(amount: int):
	if not alive:
		return
	health -= amount
	ParticleManager.explode(global_position, "medium", Color(1, 0.5, 0))
	emit_signal("boss_health_changed", boss_name, get_health_ratio())
	if health <= 0:
		die()

func die():
	if not alive:
		return
	alive = false
	ParticleManager.big_explosion(global_position)
	ParticleManager.spawn_smoke(global_position)
	AudioManager.play_sfx("bigexplode")
	emit_signal("boss_defeated", boss_name)
	ScoreManager.add_score(score_value)
	GameManager.emit_signal("boss_defeated", boss_name)
	queue_free()

func get_health_ratio() -> float:
	return float(health) / float(max_health) if max_health > 0 else 0.0
