extends RefCounted
class_name EnemyBehavior

enum BehaviorType {
	STRAIGHT,       # 直飞：直线匀速飞行
	SINE_WAVE,      # 正弦波：波浪形飞行
	ZIGZAG,         # 折线：Z字形飞行
	DIVE,           # 俯冲：向下俯冲
	HOVER,          # 悬停：上下浮动
	TURN_BACK,      # 折返：飞到中心点折返
	GROUND_MOVE,    # 地面：沿地面移动
	STRAFE          # 扫射：左右来回
}

var behavior_type: int = BehaviorType.STRAIGHT
var speed: float = 200.0
var amplitude: float = 50.0      # 摆动幅度（正弦/折线用）
var frequency: float = 2.0       # 摆动频率
var turn_point_x: float = 960.0  # 折返点X坐标
var has_turned: bool = false
var move_direction: Vector2 = Vector2.LEFT

func _init(p_type: int = BehaviorType.STRAIGHT):
	behavior_type = p_type
	_setup()

func _setup():
	match behavior_type:
		BehaviorType.STRAIGHT:
			speed = 200.0
			move_direction = Vector2.LEFT
		BehaviorType.SINE_WAVE:
			speed = 180.0
			amplitude = 50.0
			frequency = 2.0
			move_direction = Vector2.LEFT
		BehaviorType.ZIGZAG:
			speed = 160.0
			amplitude = 80.0
			frequency = 1.5
			move_direction = Vector2.LEFT
		BehaviorType.DIVE:
			speed = 220.0
			move_direction = Vector2(-1, 0.3).normalized()
		BehaviorType.HOVER:
			speed = 100.0
			amplitude = 30.0
			frequency = 1.0
			move_direction = Vector2.LEFT
		BehaviorType.TURN_BACK:
			speed = 150.0
			turn_point_x = 960.0
			has_turned = false
			move_direction = Vector2.LEFT
		BehaviorType.GROUND_MOVE:
			speed = 80.0
			move_direction = Vector2.LEFT
		BehaviorType.STRAFE:
			speed = 120.0
			amplitude = 200.0
			frequency = 0.5
			move_direction = Vector2.LEFT

# 计算下一帧位置
func calculate_movement(current_pos: Vector2, delta: float, time: float) -> Vector2:
	var new_pos = current_pos

	match behavior_type:
		BehaviorType.STRAIGHT:
			new_pos += move_direction * speed * delta

		BehaviorType.SINE_WAVE:
			new_pos += move_direction * speed * delta
			new_pos.y += sin(time * frequency) * amplitude * delta

		BehaviorType.ZIGZAG:
			new_pos += move_direction * speed * delta
			var zigzag_offset = sin(time * frequency * PI) * amplitude
			new_pos.y += zigzag_offset * delta * 2

		BehaviorType.DIVE:
			new_pos += move_direction * speed * delta
			new_pos.y += speed * 0.3 * delta

		BehaviorType.HOVER:
			new_pos += move_direction * speed * delta
			new_pos.y += sin(time * frequency) * amplitude * delta

		BehaviorType.TURN_BACK:
			if not has_turned:
				new_pos += move_direction * speed * delta
				# 检查是否到达折返点
				if move_direction.x < 0 and new_pos.x <= turn_point_x:
					has_turned = true
					move_direction = Vector2.RIGHT
				elif move_direction.x > 0 and new_pos.x >= turn_point_x:
					has_turned = true
					move_direction = Vector2.LEFT
			else:
				new_pos += move_direction * speed * delta

		BehaviorType.GROUND_MOVE:
			new_pos += move_direction * speed * delta
			# 保持在地面
			new_pos.y = max(new_pos.y, 800)

		BehaviorType.STRAFE:
			new_pos += move_direction * speed * delta
			var strafe_offset = sin(time * frequency) * amplitude
			new_pos.x += strafe_offset * delta

	return new_pos

# 检查是否飞出屏幕
func is_off_screen(pos: Vector2, screen_width: float, screen_height: float) -> bool:
	match behavior_type:
		BehaviorType.TURN_BACK:
			# 折返飞需要飞出两侧才算
			return pos.x < -200 or pos.x > screen_width + 200
		_:
			return pos.x < -200 or pos.x > screen_width + 200 or pos.y > screen_height + 200

# 工厂方法
static func straight() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.STRAIGHT)

static func sine_wave() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.SINE_WAVE)

static func zigzag() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.ZIGZAG)

static func dive() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.DIVE)

static func hover() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.HOVER)

static func turn_back() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.TURN_BACK)

static func ground_move() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.GROUND_MOVE)

static func strafe() -> EnemyBehavior:
	return EnemyBehavior.new(BehaviorType.STRAFE)
