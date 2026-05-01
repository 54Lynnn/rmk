extends Area2D

enum ProjectileType { BULLET, BOMB_SMALL, BOMB_MEDIUM, BOMB_LARGE, MISSILE }

var type: int = ProjectileType.BULLET
var direction: Vector2 = Vector2.DOWN
var speed: float = 200.0
var damage: int = 1
var health: int = 1
var max_health: int = 1
var lifetime: float = 10.0
var rotation_speed: float = 0.0
var target: Node2D = null

func _ready():
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	add_to_group("enemy_projectiles")
	_setup_collision()

func _setup_collision():
	# 敌人投掷物可以被我方子弹击中（除了不可摧毁的子弹）
	if type == ProjectileType.BULLET:
		collision_layer = 16  # 敌人子弹层
		collision_mask = 2    # 只检测玩家
	else:
		collision_layer = 16  # 敌人投掷物层
		collision_mask = 3    # 检测玩家和我方子弹

func initialize(projectile_type: int, start_position: Vector2, dir: Vector2, target_node: Node2D = null):
	type = projectile_type
	position = start_position
	direction = dir
	target = target_node
	
	match type:
		ProjectileType.BULLET:
			speed = 300.0
			damage = 1
			health = 999999  # 不可摧毁
			max_health = 999999
			rotation_speed = 0
		ProjectileType.BOMB_SMALL:
			speed = 150.0
			damage = 5
			health = 10
			max_health = 10
			rotation_speed = randf_range(-2, 2)
		ProjectileType.BOMB_MEDIUM:
			speed = 120.0
			damage = 10
			health = 20
			max_health = 20
			rotation_speed = randf_range(-1, 1)
		ProjectileType.BOMB_LARGE:
			speed = 80.0
			damage = 20
			health = 50
			max_health = 50
			rotation_speed = randf_range(-0.5, 0.5)
		ProjectileType.MISSILE:
			speed = 200.0
			damage = 15
			health = 15
			max_health = 15
			rotation_speed = 0
	
	queue_redraw()

func _draw():
	match type:
		ProjectileType.BULLET:
			# 子弹 - 红色椭圆，不可摧毁
			draw_ellipse(Vector2.ZERO, 6, 3, Color(1, 0.3, 0.3))
			# 尾迹
			draw_line(Vector2(0, 0), Vector2(0, 15), Color(1, 0.5, 0.5, 0.5), 2)
		ProjectileType.BOMB_SMALL:
			# 小炸弹 - 红色圆形
			draw_circle(Vector2.ZERO, 8, Color(0.8, 0.2, 0.2))
			draw_circle(Vector2.ZERO, 6, Color(1, 0.3, 0.3))
			# 引信
			draw_line(Vector2(0, -8), Vector2(0, -12), Color(0.5, 0.5, 0.5), 2)
		ProjectileType.BOMB_MEDIUM:
			# 中炸弹 - 橙色圆形，更大
			draw_circle(Vector2.ZERO, 12, Color(0.8, 0.4, 0.1))
			draw_circle(Vector2.ZERO, 9, Color(1, 0.5, 0.2))
			# 引信
			draw_line(Vector2(0, -12), Vector2(0, -18), Color(0.5, 0.5, 0.5), 3)
			# 血量指示
			var health_ratio = float(health) / float(max_health)
			draw_arc(Vector2.ZERO, 14, 0, PI * 2 * health_ratio, 32, Color(0, 1, 0, 0.8), 2)
		ProjectileType.BOMB_LARGE:
			# 大炸弹 - 黑色圆形，最大
			draw_circle(Vector2.ZERO, 18, Color(0.1, 0.1, 0.1))
			draw_circle(Vector2.ZERO, 15, Color(0.2, 0.2, 0.2))
			# 引信
			draw_line(Vector2(0, -18), Vector2(0, -25), Color(0.5, 0.5, 0.5), 4)
			# 血量指示
			var health_ratio = float(health) / float(max_health)
			draw_arc(Vector2.ZERO, 20, 0, PI * 2 * health_ratio, 32, Color(1, 0, 0, 0.8), 3)
		ProjectileType.MISSILE:
			# 导弹 - 灰色长条
			draw_rect(Rect2(-4, -12, 8, 24), Color(0.4, 0.4, 0.4))
			# 弹头
			draw_circle(Vector2(0, -12), 5, Color(0.8, 0.2, 0.2))
			# 尾翼
			draw_polygon([Vector2(-4, 12), Vector2(-8, 18), Vector2(0, 12)], [Color(0.3, 0.3, 0.3)])
			draw_polygon([Vector2(4, 12), Vector2(8, 18), Vector2(0, 12)], [Color(0.3, 0.3, 0.3)])
			# 尾焰
			draw_rect(Rect2(-2, 12, 4, 8), Color(1, 0.5, 0.2, 0.8))

func _physics_process(delta):
	# 导弹追踪逻辑
	if type == ProjectileType.MISSILE and is_instance_valid(target):
		var dir_to_target = (target.global_position - global_position).normalized()
		direction = direction.lerp(dir_to_target, 2.0 * delta).normalized()
		rotation = direction.angle() + PI / 2
	elif rotation_speed != 0:
		rotation += rotation_speed * delta
	
	position += direction * speed * delta
	lifetime -= delta
	
	if lifetime <= 0 or position.y > 1200:
		queue_free()
	
	queue_redraw()

func _on_area_entered(area: Area2D):
	# 检测是否被玩家子弹击中
	if area.is_in_group("player_bullets"):
		_take_damage(area.damage)
		area._destroy()
	# 检测是否击中玩家
	elif area.is_in_group("player"):
		_hit_player()

func _on_body_entered(body: Node2D):
	# 检测是否击中玩家
	if body.is_in_group("player"):
		_hit_player()

func _take_damage(amount: int):
	if type == ProjectileType.BULLET:
		return  # 子弹不可摧毁
	
	health -= amount
	ParticleManager.explode(global_position, "small", Color.YELLOW)
	
	if health <= 0:
		_destroy()

func _hit_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0 and is_instance_valid(players[0]):
		players[0].take_damage(damage)
	_destroy()

func set_custom_damage(new_damage: int):
	damage = new_damage

func set_custom_speed(new_speed: float):
	speed = new_speed

func set_custom_health(new_health: int):
	health = new_health
	max_health = new_health

func _destroy():
	if type != ProjectileType.BULLET:
		ParticleManager.explode(global_position, "medium", Color.ORANGE)
		AudioManager.play_sfx("smallexplode")
	queue_free()
