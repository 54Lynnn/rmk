extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 500.0
var damage: int = 5
var lifetime: float = 5.0
var homing_strength: float = 2.0
var hit_targets: Array = []
var target: Node2D = null
var owner_type: int = 0  # 0 = player, 1 = enemy
var trail_timer: float = 0.0

func _ready():
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	_update_collision_mask()

func _update_collision_mask():
	if owner_type == 0:
		collision_mask = 4  # 击中敌人
	else:
		collision_mask = 2  # 击中玩家

func set_owner_type(type: int):
	owner_type = type
	_update_collision_mask()

func _draw():
	if owner_type == 0:
		# 玩家导弹 - 橙色带火焰效果
		draw_rect(Rect2(-8, -4, 16, 8), Color(1, 0.6, 0.2))
		draw_rect(Rect2(-8, -4, 16, 8), Color(0.8, 0.4, 0), false, 1)
		draw_circle(Vector2(8, 0), 4, Color(1, 0.3, 0))
		# 尾焰
		draw_rect(Rect2(-20, -3, 12, 6), Color(1, 0.8, 0.2, 0.8))
		draw_rect(Rect2(-25, -2, 8, 4), Color(1, 0.9, 0.5, 0.6))
	else:
		# 敌人导弹 - 灰色带红色弹头
		draw_rect(Rect2(-8, -4, 16, 8), Color(0.5, 0.5, 0.5))
		draw_rect(Rect2(-8, -4, 16, 8), Color(0.3, 0.3, 0.3), false, 1)
		draw_circle(Vector2(8, 0), 4, Color(0.8, 0.2, 0.2))
		# 尾焰
		draw_rect(Rect2(-18, -2, 10, 4), Color(1, 0.5, 0.2, 0.7))

func _physics_process(delta):
	# 追踪逻辑
	if owner_type == 0:
		# 玩家导弹追踪敌人
		if is_instance_valid(target) and target:
			var dir_to_target = (target.global_position - global_position).normalized()
			direction = direction.lerp(dir_to_target, homing_strength * delta).normalized()
		else:
			# 寻找最近敌人
			_find_nearest_enemy()
	else:
		# 敌人导弹追踪玩家
		if is_instance_valid(target) and target:
			var dir_to_target = (target.global_position - global_position).normalized()
			direction = direction.lerp(dir_to_target, homing_strength * delta).normalized()
		else:
			_find_player()
	
	speed += delta * 100
	position += direction * speed * delta
	lifetime -= delta
	
	# 生成尾迹粒子
	trail_timer += delta
	if trail_timer > 0.05:
		trail_timer = 0
		ParticleManager.explode(global_position - direction * 10, "tiny", Color(1, 0.8, 0.2, 0.5))
	
	if lifetime <= 0:
		_destroy()
	queue_redraw()

func _find_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var nearest_dist = 1000.0
	for enemy in enemies:
		if is_instance_valid(enemy):
			var dist = global_position.distance_to(enemy.global_position)
			if dist < nearest_dist:
				nearest_dist = dist
				nearest = enemy
	target = nearest

func _find_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0 and is_instance_valid(players[0]):
		target = players[0]

func _on_area_entered(area: Area2D):
	if owner_type == 0:
		if area.is_in_group("enemies") and not area in hit_targets:
			_hit_target(area)
	else:
		if area.is_in_group("player") and not area in hit_targets:
			_hit_target(area)

func _on_body_entered(body: Node2D):
	if owner_type == 0:
		if body.is_in_group("enemies") and not body in hit_targets:
			_hit_target(body)
	else:
		if body.is_in_group("player") and not body in hit_targets:
			_hit_target(body)

func _hit_target(target_obj):
	hit_targets.append(target_obj)
	if target_obj.has_method("take_damage"):
		target_obj.take_damage(damage)
	ParticleManager.big_explosion(global_position)
	AudioManager.play_sfx("smallexplode")
	_destroy()

func set_target(t: Node2D):
	target = t

func _destroy():
	ParticleManager.explode(global_position, "medium", Color.ORANGE_RED)
	queue_free()
