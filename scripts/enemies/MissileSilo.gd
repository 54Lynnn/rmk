extends Area2D

signal enemy_destroyed(enemy, points)

var health: int = 150
var max_health: int = 150
var points: int = 500
var fire_rate: float = 3.0
var fire_cooldown: float = 0.0
var alive: bool = true
var screen_width: float = 0

func _ready():
	screen_width = get_viewport_rect().size.x
	add_to_group("enemies")
	queue_redraw()

func _draw():
	if not alive:
		return
	
	# 发射井主体 - 灰色圆柱形
	draw_rect(Rect2(-20, -40, 40, 60), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(-20, -40, 40, 60), Color(0.2, 0.2, 0.2), false, 2)
	
	# 顶部圆形盖子
	draw_circle(Vector2(0, -40), 22, Color(0.5, 0.5, 0.5))
	draw_circle(Vector2(0, -40), 20, Color(0.6, 0.6, 0.6))
	
	# 红色警示灯
	draw_circle(Vector2(0, -55), 5, Color(1, 0, 0, 0.8 + sin(Time.get_time_dict_from_system()["second"]) * 0.2))
	
	# 底部基座
	draw_rect(Rect2(-30, 20, 60, 15), Color(0.3, 0.3, 0.3))
	
	# 导弹发射口
	draw_rect(Rect2(-8, -60, 16, 25), Color(0.2, 0.2, 0.2))
	
	# 侧面细节
	draw_line(Vector2(-15, -20), Vector2(-15, 10), Color(0.3, 0.3, 0.3), 2)
	draw_line(Vector2(15, -20), Vector2(15, 10), Color(0.3, 0.3, 0.3), 2)

func _process(delta):
	if not alive:
		return
	
	fire_cooldown -= delta
	if fire_cooldown <= 0:
		fire_cooldown = fire_rate
		_fire_missile()
	
	queue_redraw()

func _fire_missile():
	if not GameManager or GameManager.game_state != GameManager.GameState.PLAYING:
		return
	
	# 发射向上飞的导弹
	var missile = load("res://scenes/weapons/Missile.tscn")
	if missile:
		var m = missile.instantiate()
		m.position = global_position + Vector2(0, -60)
		m.direction = Vector2.UP
		m.speed = 200.0
		m.set_owner_type(1)  # 敌人拥有的导弹
		get_parent().add_child(m)
	
	AudioManager.play_sfx("missilelaunch")
	ParticleManager.muzzle_flash(global_position + Vector2(0, -60))

func take_damage(amount: int):
	if not alive:
		return
	health -= amount
	ParticleManager.explode(global_position, "small", Color.YELLOW)
	if health <= 0:
		die()

func die():
	if not alive:
		return
	alive = false
	ParticleManager.big_explosion(global_position)
	AudioManager.play_sfx("bigexplode")
	ScoreManager.add_score(points)
	
	# 显示得分弹出
	var popup = Label.new()
	popup.text = str(points)
	popup.position = global_position
	popup.z_index = 100
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.add_theme_font_size_override("font_size", 28)
	popup.add_theme_color_override("font_color", Color.YELLOW)
	popup.add_theme_color_override("font_outline_color", Color.BLACK)
	popup.add_theme_constant_override("outline_size", 3)
	get_tree().root.add_child(popup)
	
	var tween = create_tween()
	tween.tween_property(popup, "position:y", popup.position.y - 100, 1.5)
	tween.parallel().tween_property(popup, "modulate:a", 0.0, 1.5)
	tween.tween_callback(func(): popup.queue_free())
	
	emit_signal("enemy_destroyed", self, points)
	queue_free()
