extends Area2D

enum PowerUpType { BULLET_POWER, BULLET_COUNT, FIRE_RATE, SHIELD, HEALTH, BOMB }

var type: int = PowerUpType.BULLET_POWER
var fall_speed: float = 200.0
var ground_y: float = 900.0
var is_on_ground: bool = false
var lifetime: float = 30.0
var auto_collecting: bool = false
var auto_collect_speed: float = 800.0
var target_player: Node2D = null

signal power_up_collected(type)

func _ready():
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	add_to_group("powerups")
	# 获取地面Y坐标
	var screen_size = get_viewport_rect().size
	ground_y = screen_size.y - 60
	queue_redraw()

func _draw():
	match type:
		PowerUpType.BULLET_POWER:
			# 子弹威力 - 红色P字母
			draw_circle(Vector2.ZERO, 20, Color(0.9, 0.2, 0.2, 0.9))
			draw_circle(Vector2.ZERO, 17, Color(1, 0.3, 0.3, 0.95))
			draw_string(ThemeDB.fallback_font, Vector2(-8, 7), "P", HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color.WHITE)
		PowerUpType.BULLET_COUNT:
			# 子弹数量 - 蓝色N字母
			draw_circle(Vector2.ZERO, 20, Color(0.2, 0.5, 0.9, 0.9))
			draw_circle(Vector2.ZERO, 17, Color(0.3, 0.6, 1, 0.95))
			draw_string(ThemeDB.fallback_font, Vector2(-8, 7), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color.WHITE)
		PowerUpType.FIRE_RATE:
			# 射击速度 - 绿色S字母
			draw_circle(Vector2.ZERO, 20, Color(0.2, 0.8, 0.3, 0.9))
			draw_circle(Vector2.ZERO, 17, Color(0.3, 0.9, 0.4, 0.95))
			draw_string(ThemeDB.fallback_font, Vector2(-8, 7), "S", HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color.WHITE)
		PowerUpType.SHIELD:
			# 护盾 - 青色SH字母
			draw_circle(Vector2.ZERO, 20, Color(0.2, 0.8, 0.8, 0.9))
			draw_circle(Vector2.ZERO, 17, Color(0.3, 0.9, 0.9, 0.95))
			draw_string(ThemeDB.fallback_font, Vector2(-12, 7), "SH", HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color.WHITE)
		PowerUpType.HEALTH:
			# 生命 - 红色H字母
			draw_circle(Vector2.ZERO, 20, Color(0.9, 0.2, 0.2, 0.9))
			draw_circle(Vector2.ZERO, 17, Color(1, 0.3, 0.3, 0.95))
			draw_string(ThemeDB.fallback_font, Vector2(-8, 7), "H", HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color.WHITE)
		PowerUpType.BOMB:
			# 炸弹 - 橙色B字母
			draw_circle(Vector2.ZERO, 20, Color(0.9, 0.5, 0.2, 0.9))
			draw_circle(Vector2.ZERO, 17, Color(1, 0.6, 0.3, 0.95))
			draw_string(ThemeDB.fallback_font, Vector2(-8, 7), "B", HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color.WHITE)

func _process(delta):
	if auto_collecting and target_player:
		# 自动飞向玩家
		var direction = (target_player.global_position - global_position).normalized()
		position += direction * auto_collect_speed * delta
		if global_position.distance_to(target_player.global_position) < 30:
			_collect(target_player)
	elif not is_on_ground:
		# 垂直向下掉落
		position.y += fall_speed * delta
		# 检查是否到达地面
		if position.y >= ground_y:
			position.y = ground_y
			is_on_ground = true
			fall_speed = 0
	else:
		# 在地面上停留，有生命周期
		lifetime -= delta
		if lifetime <= 0:
			queue_free()
		# 地面上的闪烁效果提示即将消失
		if lifetime < 5.0:
			modulate.a = 0.5 + sin(lifetime * 10) * 0.5
	queue_redraw()

func _on_area_entered(area: Area2D):
	if area.is_in_group("player"):
		_collect(area)

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		_collect(body)

func _collect(player):
	_apply_power_up(player)
	queue_free()

func _apply_power_up(player):
	match type:
		PowerUpType.BULLET_POWER:
			if player.has_method("increase_bullet_power"):
				player.increase_bullet_power()
			AudioManager.play_sfx("powerup")
		PowerUpType.BULLET_COUNT:
			if player.has_method("increase_bullet_count"):
				player.increase_bullet_count()
			AudioManager.play_sfx("powerup")
		PowerUpType.FIRE_RATE:
			if player.has_method("increase_fire_rate"):
				player.increase_fire_rate()
			AudioManager.play_sfx("powerup")
		PowerUpType.SHIELD:
			if player.has_method("activate_shield"):
				player.activate_shield()
			AudioManager.play_sfx("powerup")
		PowerUpType.HEALTH:
			if player.has_method("heal"):
				player.heal(25)
			AudioManager.play_sfx("powerup")
		PowerUpType.BOMB:
			# 清屏炸弹效果
			AudioManager.play_sfx("bigexplode")
			var enemies = get_tree().get_nodes_in_group("enemies")
			for enemy in enemies:
				if enemy.has_method("take_damage"):
					enemy.take_damage(999)

func set_power_up_type(power_type: int):
	type = power_type
	queue_redraw()

func start_auto_collect(player: Node2D):
	auto_collecting = true
	target_player = player
	is_on_ground = false
