extends Node2D

signal supply_dropped(position, power_type)

var speed: float = 150.0
var drop_position_x: float = 960.0
var has_dropped: bool = false
var power_up_type: int = 0

func _ready():
	# 从屏幕右侧外进入
	position = Vector2(2100, 150)
	queue_redraw()

func _draw():
	# 绘制救援直升机 - 白色医疗风格
	var body_color = Color(0.9, 0.9, 0.95)
	var red_cross = Color(0.9, 0.2, 0.2)

	# 机身
	draw_ellipse(Vector2.ZERO, 35, 15, body_color)
	# 驾驶舱
	draw_circle(Vector2(15, -5), 8, Color(0.3, 0.5, 0.8))
	# 主旋翼
	draw_line(Vector2(-40, -18), Vector2(40, -18), Color(0.3, 0.3, 0.3), 3)
	# 尾翼
	draw_line(Vector2(-30, 0), Vector2(-50, -12), Color(0.3, 0.3, 0.3), 3)
	# 尾旋翼
	draw_line(Vector2(-50, -15), Vector2(-50, -5), Color(0.4, 0.4, 0.4), 2)
	# 起落架
	draw_line(Vector2(-15, 15), Vector2(-15, 25), Color(0.3, 0.3, 0.3), 2)
	draw_line(Vector2(15, 15), Vector2(15, 25), Color(0.3, 0.3, 0.3), 2)

	# 红十字标志
	draw_rect(Rect2(-8, -8, 16, 16), Color.WHITE)
	draw_rect(Rect2(-2, -6, 4, 12), red_cross)
	draw_rect(Rect2(-6, -2, 12, 4), red_cross)

	# 如果还没投放，显示一个指示器
	if not has_dropped:
		var indicator_y = sin(Time.get_time_dict_from_system()["second"] * 5) * 5
		draw_triangle(Vector2(0, 25 + indicator_y), 8, Color(1, 1, 0, 0.8))

func draw_triangle(pos: Vector2, size: float, color: Color):
	var points = [
		pos + Vector2(0, size),
		pos + Vector2(-size * 0.7, -size * 0.3),
		pos + Vector2(size * 0.7, -size * 0.3)
	]
	draw_polygon(points, [color])

func _process(delta):
	# 向左飞行
	position.x -= speed * delta

	# 到达投放位置时投放
	if not has_dropped and position.x <= drop_position_x:
		_drop_supply()

	# 飞出屏幕左侧后销毁
	if position.x < -200:
		queue_free()

	queue_redraw()

func _drop_supply():
	has_dropped = true
	emit_signal("supply_dropped", global_position, power_up_type)

func set_drop_type(type: int):
	power_up_type = type

func set_drop_position_x(x: float):
	drop_position_x = x
