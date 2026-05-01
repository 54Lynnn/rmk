extends RefCounted
class_name AttackPattern

enum PatternType {
	SINGLE,       # 单发
	DOUBLE,       # 双发
	TRIPLE,       # 三发
	SHOTGUN,      # 霰弹
	BURST,        # 连射
	BOMB_DROP,    # 投弹
	MISSILE,      # 导弹
	NONE          # 不攻击
}

var pattern_type: int = PatternType.SINGLE
var projectile_type: String = "bullet"
var count: int = 1
var spread_angle: float = 0.0
var damage: int = 10
var speed: float = 300.0
var fire_rate: float = 2.0
var projectile_health: int = 999999

# 难度分数
var difficulty_score: int = 1

func _init(p_type: int = PatternType.SINGLE):
	pattern_type = p_type
	_setup()

func _setup():
	match pattern_type:
		PatternType.SINGLE:
			projectile_type = "bullet"
			count = 1
			spread_angle = 0.0
			damage = 10
			speed = 300.0
			fire_rate = 2.0
			difficulty_score = 1
		PatternType.DOUBLE:
			projectile_type = "bullet"
			count = 2
			spread_angle = 30.0
			damage = 10
			speed = 300.0
			fire_rate = 2.5
			difficulty_score = 2
		PatternType.TRIPLE:
			projectile_type = "bullet"
			count = 3
			spread_angle = 45.0
			damage = 10
			speed = 300.0
			fire_rate = 2.0
			difficulty_score = 3
		PatternType.SHOTGUN:
			projectile_type = "bullet"
			count = 5
			spread_angle = 60.0
			damage = 8
			speed = 250.0
			fire_rate = 3.0
			difficulty_score = 4
		PatternType.BURST:
			projectile_type = "bullet"
			count = 3
			spread_angle = 5.0
			damage = 10
			speed = 350.0
			fire_rate = 1.5
			difficulty_score = 3
		PatternType.BOMB_DROP:
			projectile_type = "bomb_small"
			count = 1
			spread_angle = 0.0
			damage = 5
			speed = 150.0
			fire_rate = 3.0
			projectile_health = 10
			difficulty_score = 2
		PatternType.MISSILE:
			projectile_type = "missile"
			count = 1
			spread_angle = 0.0
			damage = 15
			speed = 200.0
			fire_rate = 4.0
			projectile_health = 15
			difficulty_score = 4
		PatternType.NONE:
			count = 0
			fire_rate = 0.0
			difficulty_score = 0

# 获取发射方向列表
func get_fire_directions(base_direction: Vector2) -> Array:
	var directions = []
	if count <= 0:
		return directions
	
	if count == 1:
		directions.append(base_direction)
	else:
		var spread_rad = deg_to_rad(spread_angle)
		var base_angle = base_direction.angle()
		var start_angle = base_angle - spread_rad / 2.0
		
		for i in range(count):
			var angle = start_angle + (spread_rad / (count - 1)) * i
			directions.append(Vector2(cos(angle), sin(angle)))
	
	return directions

# 工厂方法
static func single() -> AttackPattern:
	return AttackPattern.new(PatternType.SINGLE)

static func double_shot() -> AttackPattern:
	return AttackPattern.new(PatternType.DOUBLE)

static func triple_shot() -> AttackPattern:
	return AttackPattern.new(PatternType.TRIPLE)

static func shotgun() -> AttackPattern:
	return AttackPattern.new(PatternType.SHOTGUN)

static func burst() -> AttackPattern:
	return AttackPattern.new(PatternType.BURST)

static func bomb_drop() -> AttackPattern:
	return AttackPattern.new(PatternType.BOMB_DROP)

static func missile() -> AttackPattern:
	return AttackPattern.new(PatternType.MISSILE)

static func none() -> AttackPattern:
	return AttackPattern.new(PatternType.NONE)
