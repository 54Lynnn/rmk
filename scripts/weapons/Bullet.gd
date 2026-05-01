extends Area2D

enum BulletOwner { PLAYER, ENEMY }

var direction: Vector2 = Vector2.RIGHT
var speed: float = 800.0
var damage: int = 1
var owner_type: int = BulletOwner.PLAYER
var lifetime: float = 3.0
var pierce: bool = false
var hit_targets: Array = []

signal bullet_expired()

func _ready():
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	_update_collision_mask()
	add_to_group("player_bullets")

func _update_collision_mask():
	if owner_type == 0:
		# 玩家子弹可以击中敌人和敌人的投掷物
		collision_layer = 2
		collision_mask = 4 | 16  # 敌人层 + 敌人投掷物层
	else:
		collision_layer = 8
		collision_mask = 2  # 玩家层

func set_owner_type(type: int):
	owner_type = type
	_update_collision_mask()

func _draw():
	if owner_type == 0:
		# 玩家子弹 - 黄色发光效果
		draw_circle(Vector2.ZERO, 6, Color(1, 1, 0, 0.8))
		draw_circle(Vector2.ZERO, 4, Color(1, 1, 0.5, 0.9))
		draw_circle(Vector2.ZERO, 2, Color.WHITE)
		# 子弹尾迹
		draw_rect(Rect2(-15, -2, 15, 4), Color(1, 1, 0, 0.4))
	else:
		# 敌人子弹 - 红色
		draw_circle(Vector2.ZERO, 5, Color(1, 0.2, 0, 0.8))
		draw_circle(Vector2.ZERO, 3, Color(1, 0.5, 0.5, 0.9))
		draw_circle(Vector2.ZERO, 1, Color.WHITE)
		# 子弹尾迹
		draw_rect(Rect2(-12, -2, 12, 4), Color(1, 0.2, 0, 0.4))

func _physics_process(delta):
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0:
		_destroy()
	queue_redraw()

func _on_area_entered(area: Area2D):
	if owner_type == 0:
		# 玩家子弹击中敌人
		if area.is_in_group("enemies") and not area in hit_targets:
			_on_hit(area)
		# 玩家子弹击中敌人投掷物（炸弹、导弹）
		elif area.is_in_group("enemy_projectiles") and not area in hit_targets:
			_on_hit_projectile(area)
	elif owner_type == 1:
		if area.is_in_group("player") and not area in hit_targets:
			_on_hit(area)

func _on_body_entered(body: Node2D):
	if owner_type == 1:
		if body.is_in_group("player") and not body in hit_targets:
			_on_hit(body)

func _on_hit(target):
	if target in hit_targets:
		return
	hit_targets.append(target)
	if target.has_method("take_damage"):
		target.take_damage(damage)
	ParticleManager.explode(global_position, "small", Color.ORANGE)
	if not pierce:
		_destroy()

func _on_hit_projectile(projectile):
	# 击中敌人投掷物
	if projectile.has_method("_take_damage"):
		projectile._take_damage(damage)
		ParticleManager.explode(global_position, "small", Color.YELLOW)
		_destroy()

func _destroy():
	queue_free()
	emit_signal("bullet_expired")
