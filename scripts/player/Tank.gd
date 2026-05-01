extends CharacterBody2D

signal tank_destroyed()
signal health_changed(current, max_hp)
signal power_changed(power_type, value)

# 使用PlayerStats框架
var stats: PlayerStats

var fire_cooldown: float = 0.0
var shield_active: bool = false
var shield_health: float = 0.0
var invulnerable: bool = false
var invul_timer: float = 0.0

var screen_size: Vector2
var mouse_position: Vector2
var target_position: Vector2
var ground_y: float = 900.0
var dead_zone: float = 50.0
var aim_angle: float = 0.0

func _ready():
	stats = PlayerStats.new()
	stats.stat_changed.connect(_on_stat_changed)
	screen_size = get_viewport_rect().size
	ground_y = screen_size.y - 100
	target_position = position
	add_to_group("player")
	queue_redraw()

func _draw():
	var tank_color = Color(0.15, 0.45, 0.15)
	var tank_shadow = Color(0.1, 0.35, 0.1)

	# 坦克底盘
	var chassis_rect = Rect2(-35, -22, 70, 44)
	draw_rect(chassis_rect, tank_color)
	draw_rect(chassis_rect, tank_shadow, false, 2)

	# 履带
	var track_left = Rect2(-38, -26, 76, 8)
	var track_right = Rect2(-38, 18, 76, 8)
	draw_rect(track_left, Color(0.1, 0.1, 0.1))
	draw_rect(track_right, Color(0.1, 0.1, 0.1))

	for i in range(8):
		var x_pos = -35 + i * 10
		draw_line(Vector2(x_pos, -26), Vector2(x_pos, -18), Color(0.2, 0.2, 0.2), 1)
		draw_line(Vector2(x_pos, 18), Vector2(x_pos, 26), Color(0.2, 0.2, 0.2), 1)

	# 炮塔底座
	draw_circle(Vector2(0, 0), 18, Color(0.2, 0.5, 0.2))
	draw_circle(Vector2(0, 0), 18, tank_shadow, false, 2)

	# 炮管
	var barrel_length = 55
	var barrel_end = Vector2(cos(aim_angle) * barrel_length, sin(aim_angle) * barrel_length)
	draw_line(Vector2(0, 0), barrel_end, Color(0.3, 0.3, 0.3), 10)
	draw_line(Vector2(0, 0), barrel_end, Color(0.1, 0.1, 0.1), 2)

	draw_circle(barrel_end, 6, Color(0.2, 0.2, 0.2))
	draw_circle(Vector2(0, 0), 8, Color(0.3, 0.6, 0.3))
	draw_circle(Vector2(0, 0), 4, Color(0.4, 0.7, 0.4))

	# 驾驶舱
	draw_rect(Rect2(-20, -12, 25, 24), Color(0.2, 0.4, 0.2))
	draw_rect(Rect2(-15, -8, 15, 16), Color(0.3, 0.5, 0.3))

	# 护盾效果
	if shield_active:
		draw_circle(Vector2(0, 0), 40, Color(0, 0.8, 1, 0.3))
		draw_circle(Vector2(0, 0), 38, Color(0, 1, 1, 0.5), false, 2)

func _process(delta):
	if GameManager.game_state == GameManager.GameState.PLAYING or GameManager.game_state == GameManager.GameState.BOSS_FIGHT:
		_handle_mouse_input(delta)
		_update_cooldowns(delta)
		_auto_shoot(delta)
		if invulnerable:
			invul_timer -= delta
			modulate = Color(1, 1, 1, 0.5 + sin(invul_timer * 20) * 0.3)
			if invul_timer <= 0:
				invulnerable = false
				modulate = Color.WHITE
		queue_redraw()

func _handle_mouse_input(delta):
	mouse_position = get_global_mouse_position()
	var direction_to_mouse = mouse_position - position
	aim_angle = direction_to_mouse.angle()
	aim_angle = clamp(aim_angle, -PI * 0.8, PI * 0.8)

	target_position = Vector2(mouse_position.x, ground_y)

	var distance_to_target = position.distance_to(target_position)
	if distance_to_target > dead_zone:
		var move_direction = (target_position - position).normalized()
		position += move_direction * stats.move_speed * delta

	position.x = clamp(position.x, 50, screen_size.x - 50)
	position.y = ground_y

func _update_cooldowns(delta):
	fire_cooldown = max(0, fire_cooldown - delta)

func _auto_shoot(delta):
	if fire_cooldown > 0:
		return
	fire_cooldown = stats.get_fire_interval()

	var barrel_length = 55
	var bullet_pos = position + Vector2(cos(aim_angle) * barrel_length, sin(aim_angle) * barrel_length)
	ParticleManager.muzzle_flash(bullet_pos)

	var angle_offset_rad = deg_to_rad(10.0)

	if stats.bullet_count == 1:
		_spawn_bullet(bullet_pos, Vector2(cos(aim_angle), sin(aim_angle)))
	else:
		var total_spread = (stats.bullet_count - 1) * angle_offset_rad
		var start_angle = aim_angle - total_spread / 2.0
		for i in range(stats.bullet_count):
			var current_angle = start_angle + i * angle_offset_rad
			var direction = Vector2(cos(current_angle), sin(current_angle))
			_spawn_bullet(bullet_pos, direction)

func _spawn_bullet(pos: Vector2, direction: Vector2):
	var bullet_scene = load("res://scenes/weapons/Bullet.tscn")
	if bullet_scene:
		var b = bullet_scene.instantiate()
		b.position = pos
		b.direction = direction
		b.damage = stats.bullet_power
		b.set_owner_type(0)
		get_parent().add_child(b)

func take_damage(amount: int):
	if invulnerable or shield_active:
		if shield_active:
			shield_health -= amount
			if shield_health <= 0:
				shield_active = false
		return
	stats.health -= amount
	invulnerable = true
	invul_timer = 0.5
	emit_signal("health_changed", stats.health, stats.max_health)
	ParticleManager.explode(global_position, "small", Color.YELLOW)
	AudioManager.play_sfx("bullethit")
	if stats.health <= 0:
		stats.health = 0
		emit_signal("tank_destroyed")

func heal(amount: int):
	stats.health = min(stats.health + amount, stats.max_health)
	emit_signal("health_changed", stats.health, stats.max_health)

func _on_stat_changed(stat_name: String, value):
	emit_signal("power_changed", stat_name, value)

# ========== 强化系统（使用PlayerStats） ==========

func increase_bullet_power():
	stats.increase_bullet_power(5)
	ParticleManager.explode(global_position, "small", Color.RED)
	AudioManager.play_sfx("powerup")

func increase_bullet_count():
	stats.increase_bullet_count()
	ParticleManager.explode(global_position, "small", Color.BLUE)
	AudioManager.play_sfx("powerup")

func increase_fire_rate():
	stats.increase_fire_rate()
	ParticleManager.explode(global_position, "small", Color.GREEN)
	AudioManager.play_sfx("powerup")

func get_shots_per_second() -> float:
	return stats.shots_per_second

# ========== 升级系统（商店购买） ==========

func update_stats():
	var armor_lvl = GameManager.get_upgrade_level("armor")
	stats.max_health = 100 + (armor_lvl - 1) * 25
	if stats.health > stats.max_health:
		stats.health = stats.max_health
	emit_signal("health_changed", stats.health, stats.max_health)

func activate_shield():
	shield_active = true
	shield_health = 200

func boost_speed():
	stats.move_speed = min(stats.move_speed + 50, 800)
	ParticleManager.explode(global_position, "small", Color.YELLOW)
	AudioManager.play_sfx("powerup")

func upgrade_weapon():
	increase_bullet_power()

func reset_powerups():
	stats.bullet_power = 10
	stats.bullet_count = 1
	stats.shots_per_second = 4.0
	emit_signal("power_changed", "bullet_power", stats.bullet_power)
	emit_signal("power_changed", "bullet_count", stats.bullet_count)
	emit_signal("power_changed", "fire_rate", stats.shots_per_second)
