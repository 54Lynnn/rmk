extends Area2D

signal enemy_destroyed(enemy, points)
signal enemy_off_screen(enemy)

# 使用EnemyData框架
var enemy_data: EnemyData
var health: int = 10
var max_health: int = 10
var points: int = 50
var fire_rate: float = 2.0
var fire_cooldown: float = 0.0

var screen_width: float = 0
var screen_height: float = 0
var move_timer: float = 0.0
var alive: bool = true
var _show_hp: bool = false

var entry_done: bool = false
var entry_speed: float = 400.0

func _ready():
	screen_width = get_viewport_rect().size.x
	screen_height = get_viewport_rect().size.y
	add_to_group("enemies")

func initialize(data: EnemyData):
	enemy_data = data
	# 从chassis获取血量和分数
	max_health = data.get_max_health()
	health = max_health
	points = data.get_points()
	# 使用AttackPattern的fire_rate
	fire_rate = data.attack_pattern.fire_rate if data.attack_pattern else 2.0
	fire_cooldown = fire_rate
	move_timer = randf_range(0, 5)
	entry_done = false
	alive = true
	queue_redraw()

func initialize_by_id(id: String):
	var all_types = EnemyData.get_all_enemy_types()
	if all_types.has(id):
		initialize(all_types[id])
	else:
		# 默认创建一个基础敌人
		initialize(EnemyData.create_plane_bullet_1())

func _draw():
	if not entry_done or not alive or enemy_data == null:
		return

	var color = enemy_data.get_body_color()
	var chassis_type = enemy_data.get_chassis_type()

	match chassis_type:
		Chassis.ChassisType.PLANE_SMALL, Chassis.ChassisType.PLANE_MEDIUM, Chassis.ChassisType.PLANE_LARGE:
			_draw_fighter(color)
		Chassis.ChassisType.HELICOPTER:
			_draw_helicopter(color)
		Chassis.ChassisType.TANK:
			_draw_ground_vehicle(color)
		_:
			_draw_default(color)

func _draw_fighter(color: Color):
	# 机身
	draw_rect(Rect2(-20, -8, 50, 16), color)
	# 机头
	draw_polygon([Vector2(30, 0), Vector2(15, -8), Vector2(15, 8)], [color])
	# 机翼
	draw_polygon([Vector2(-5, -8), Vector2(-15, -20), Vector2(5, -8)], [color])
	draw_polygon([Vector2(-5, 8), Vector2(-15, 20), Vector2(5, 8)], [color])
	# 尾翼
	draw_polygon([Vector2(-20, -8), Vector2(-30, -15), Vector2(-20, -5)], [color])
	draw_polygon([Vector2(-20, 8), Vector2(-30, 15), Vector2(-20, 5)], [color])
	# 驾驶舱
	draw_circle(Vector2(5, -3), 5, Color(0.3, 0.5, 0.8))

func _draw_bomber(color: Color):
	# 大机身
	draw_ellipse(Vector2.ZERO, 35, 15, color)
	# 机翼
	draw_rect(Rect2(-10, -25, 30, 10), color)
	draw_rect(Rect2(-10, 15, 30, 10), color)
	# 驾驶舱
	draw_circle(Vector2(15, -5), 6, Color(0.3, 0.3, 0.3))
	# 引擎
	draw_circle(Vector2(-20, -8), 4, Color(0.2, 0.2, 0.2))
	draw_circle(Vector2(-20, 8), 4, Color(0.2, 0.2, 0.2))

func _draw_missile_carrier(color: Color):
	# 机身
	draw_rect(Rect2(-25, -10, 55, 20), color)
	# 机头
	draw_polygon([Vector2(30, 0), Vector2(15, -10), Vector2(15, 10)], [color])
	# 大机翼
	draw_polygon([Vector2(-5, -10), Vector2(-20, -28), Vector2(5, -10)], [color])
	draw_polygon([Vector2(-5, 10), Vector2(-20, 28), Vector2(5, 10)], [color])
	# 导弹挂载指示
	draw_circle(Vector2(0, 12), 4, Color(0.8, 0.2, 0.2))
	draw_circle(Vector2(0, -12), 4, Color(0.8, 0.2, 0.2))

func _draw_helicopter(color: Color):
	# 机身
	draw_ellipse(Vector2.ZERO, 25, 12, color)
	# 驾驶舱
	draw_circle(Vector2(10, -5), 8, Color(0.3, 0.3, 0.3))
	# 主旋翼
	draw_line(Vector2(-30, -15), Vector2(30, -15), Color(0.4, 0.4, 0.4), 2)
	# 尾翼
	draw_line(Vector2(-25, 0), Vector2(-40, -10), Color(0.4, 0.4, 0.4), 3)
	# 尾旋翼
	draw_line(Vector2(-40, -15), Vector2(-40, -5), Color(0.5, 0.5, 0.5), 1)
	# 起落架
	draw_line(Vector2(-10, 12), Vector2(-10, 20), Color(0.3, 0.3, 0.3), 2)
	draw_line(Vector2(10, 12), Vector2(10, 20), Color(0.3, 0.3, 0.3), 2)

func _draw_ground_vehicle(color: Color):
	# 车身
	draw_rect(Rect2(-25, -12, 50, 24), color)
	# 履带
	draw_rect(Rect2(-28, -16, 56, 6), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-28, 10, 56, 6), Color(0.1, 0.1, 0.1))
	# 炮塔
	draw_circle(Vector2(0, 0), 10, Color(0.3, 0.3, 0.3))
	# 炮管
	draw_rect(Rect2(0, -3, 30, 6), Color(0.2, 0.2, 0.2))

func _draw_default(color: Color):
	var w = 40
	var h = 30
	draw_rect(Rect2(-w/2, -h/2, w, h), color)
	draw_rect(Rect2(-w/2, -h/2, w, h), Color.BLACK, false, 1.5)

func _process(delta):
	if not alive:
		return
	if not entry_done:
		_entry_animation(delta)
		return
	_move(delta)
	_fire(delta)
	_update_special_ability(delta)
	_check_offscreen()
	queue_redraw()

func _update_special_ability(delta):
	if not enemy_data or not enemy_data.special_ability:
		return

	var players = get_tree().get_nodes_in_group("player")
	var player = players[0] if players.size() > 0 else null
	var player_pos = player.global_position if player else global_position

	var result = enemy_data.special_ability.update(delta, global_position, player_pos)

	# 处理再生
	if result.regen_amount > 0:
		health = min(health + int(result.regen_amount), max_health)
		if _show_hp:
			$HealthBar.value = float(health) / float(max_health) * 100

	# 处理召唤
	if result.should_summon:
		_spawn_enemy(result.summon_enemy_id)

func _spawn_enemy(enemy_id: String):
	var enemy_scene = load("res://scenes/enemies/Enemy.tscn")
	if not enemy_scene:
		return
	var enemy = enemy_scene.instantiate()
	enemy.initialize_by_id(enemy_id)
	enemy.position = global_position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
	get_parent().add_child(enemy)

func _entry_animation(delta):
	modulate.a = min(1.0, modulate.a + delta * 4)
	position.x -= entry_speed * delta
	if position.x <= screen_width - 50:
		entry_done = true
		modulate.a = 1.0
		queue_redraw()

func _move(delta):
	move_timer += delta
	if enemy_data and enemy_data.behavior:
		# 使用EnemyBehavior框架计算移动
		position = enemy_data.behavior.calculate_movement(position, delta, move_timer)
	else:
		# 默认直线移动
		position.x -= 200 * delta

func _fire(delta):
	if fire_rate <= 0 or not entry_done:
		return
	fire_cooldown -= delta
	if fire_cooldown <= 0:
		fire_cooldown = fire_rate
		_fire_attack()

func _fire_attack():
	if not GameManager or GameManager.game_state != GameManager.GameState.PLAYING:
		return
	if enemy_data == null or enemy_data.attack_pattern == null:
		return

	var pattern = enemy_data.attack_pattern
	if pattern.count <= 0:
		return

	var players = get_tree().get_nodes_in_group("player")
	var player = players[0] if players.size() > 0 else null

	# 计算基础方向（指向玩家）
	var base_direction = Vector2.DOWN
	if player:
		base_direction = (player.global_position - global_position).normalized()

	# 使用AttackPattern获取所有发射方向
	var directions = pattern.get_fire_directions(base_direction)

	for dir in directions:
		_spawn_projectile_with_direction(
			pattern.projectile_type,
			pattern.damage,
			pattern.speed,
			pattern.projectile_health,
			dir,
			player
		)

func _spawn_projectile_with_direction(proj_type: String, damage: int, speed: float, proj_health: int, dir: Vector2, target: Node2D = null):
	var projectile_scene = load("res://scenes/weapons/EnemyProjectile.tscn")
	if not projectile_scene:
		return

	var projectile = projectile_scene.instantiate()
	var start_pos = global_position + Vector2(-20, 10)

	var type_map = {
		"bullet": 0,
		"bomb_small": 1,
		"bomb_medium": 2,
		"bomb_large": 3,
		"missile": 4
	}
	var type_int = type_map.get(proj_type, 0)

	projectile.initialize(type_int, start_pos, dir, target)
	# 设置投射物的自定义属性
	if projectile.has_method("set_custom_damage"):
		projectile.set_custom_damage(damage)
	if projectile.has_method("set_custom_speed"):
		projectile.set_custom_speed(speed)
	if projectile.has_method("set_custom_health") and proj_health < 999999:
		projectile.set_custom_health(proj_health)

	get_parent().add_child(projectile)

func _check_offscreen():
	if enemy_data and enemy_data.behavior:
		if enemy_data.behavior.is_off_screen(position, screen_width, screen_height):
			queue_free()
			emit_signal("enemy_off_screen", self)
	else:
		if position.x < -200 or position.x > screen_width + 200:
			if position.y < -200 or position.y > screen_height + 200:
				queue_free()
				emit_signal("enemy_off_screen", self)
		if position.x < -200:
			queue_free()
			emit_signal("enemy_off_screen", self)

func take_damage(amount: int):
	if not alive:
		return

	# 处理特殊能力（护盾、闪避、装甲等）
	var actual_damage = amount
	if enemy_data and enemy_data.special_ability:
		actual_damage = enemy_data.special_ability.on_take_damage(amount)
		# 检查护盾是否破裂
		if enemy_data.special_ability.check_shield_broken():
			_shield_broken_counter_attack()
		# 如果闪避了
		if actual_damage == 0 and amount > 0:
			ParticleManager.explode(global_position, "small", Color.CYAN)
			return

	health -= actual_damage
	if not _show_hp:
		_show_hp = true
		$HealthBar.visible = true
	$HealthBar.value = float(health) / float(max_health) * 100
	ParticleManager.explode(global_position, "small", Color.YELLOW)
	if health <= 0:
		die()

func _shield_broken_counter_attack():
	# 护盾破裂时向玩家反击
	if not enemy_data or not enemy_data.special_ability:
		return
	var pattern = enemy_data.special_ability.counter_attack_pattern
	if not pattern:
		return

	var players = get_tree().get_nodes_in_group("player")
	var player = players[0] if players.size() > 0 else null
	if not player:
		return

	var base_direction = (player.global_position - global_position).normalized()
	var directions = pattern.get_fire_directions(base_direction)

	for dir in directions:
		_spawn_projectile_with_direction(
			pattern.projectile_type,
			pattern.damage,
			pattern.speed,
			pattern.projectile_health,
			dir,
			player
		)

	# 视觉反馈
	ParticleManager.explode(global_position, "medium", Color.BLUE)
	AudioManager.play_sfx("bigexplode")

func die():
	if not alive:
		return
	alive = false
	$HealthBar.visible = false

	# 处理死亡时的特殊能力（分裂、自爆）
	if enemy_data and enemy_data.special_ability:
		var death_result = enemy_data.special_ability.on_death(global_position)

		# 处理分裂
		if death_result.should_split:
			_split_into_smaller_enemies(death_result.split_count, death_result.split_enemy_id)

		# 处理自爆
		if death_result.should_explode:
			_suicide_explosion(death_result.explode_damage, death_result.explode_range)

	var size = "medium"
	if max_health > 200:
		size = "large"
	elif max_health > 50:
		size = "medium"
	else:
		size = "small"
	ParticleManager.big_explosion(global_position) if max_health > 100 else ParticleManager.explode(global_position, size, Color.ORANGE)
	ParticleManager.spawn_debris(global_position, 3)
	AudioManager.play_sfx("smallexplode")
	ScoreManager.add_score(points)
	_show_score_popup()
	emit_signal("enemy_destroyed", self, points)
	queue_free()

func _split_into_smaller_enemies(count: int, enemy_id: String):
	var enemy_scene = load("res://scenes/enemies/Enemy.tscn")
	if not enemy_scene:
		return

	for i in range(count):
		var enemy = enemy_scene.instantiate()
		enemy.initialize_by_id(enemy_id)
		# 在死亡位置周围分散生成
		var offset = Vector2(randf_range(-50, 50), randf_range(-50, 50))
		enemy.position = global_position + offset
		get_parent().add_child(enemy)

func _suicide_explosion(damage: int, range_radius: float):
	# 检查玩家是否在范围内
	var players = get_tree().get_nodes_in_group("player")
	for player in players:
		if global_position.distance_to(player.global_position) < range_radius:
			player.take_damage(damage)
	# 爆炸效果
	ParticleManager.big_explosion(global_position)
	AudioManager.play_sfx("bigexplode")

func _show_score_popup():
	var popup = Label.new()
	popup.set_script(preload("res://scripts/ui/ScorePopup.gd"))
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

func get_health_ratio() -> float:
	return float(health) / float(max_health) if max_health > 0 else 0.0
