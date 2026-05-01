extends RefCounted
class_name LevelData

# 波次配置
class WaveConfig:
	var enemy_id: String = "plane_bullet_1"
	var count: int = 3
	var spawn_interval: float = 1.5
	var spawn_y_range: Vector2 = Vector2(100, 600)
	var delay_before_next: float = 3.0

	func _init(p_enemy_id: String = "", p_count: int = 0, p_interval: float = 1.5):
		enemy_id = p_enemy_id
		count = p_count
		spawn_interval = p_interval

# 关卡配置
var level_id: int = 0
var level_name: String = ""
var background_color: Color = Color(0.5, 0.5, 0.5)
var scroll_speed: float = 100.0
var level_length: float = 10000.0
var waves: Array = []
var boss_id: String = ""
var supply_drop_types: Array = []  # 本关会掉落的强化物类型

func _init(p_id: int = 0, p_name: String = ""):
	level_id = p_id
	level_name = p_name

# 添加波次
func add_wave(enemy_id: String, count: int, interval: float = 1.5, y_min: float = 100, y_max: float = 600, delay: float = 3.0):
	var wave = WaveConfig.new(enemy_id, count, interval)
	wave.spawn_y_range = Vector2(y_min, y_max)
	wave.delay_before_next = delay
	waves.append(wave)
	return self

# 设置强化掉落
func set_supply_drops(types: Array):
	supply_drop_types = types
	return self

# ========== 关卡工厂方法 ==========

static func create_level_1() -> LevelData:
	var level = LevelData.new(0, "Training Ground")
	level.background_color = Color(0.9, 0.85, 0.75)
	level.scroll_speed = 100.0
	level.level_length = 8000.0
	level.supply_drop_types = ["bullet_count", "fire_rate"]

	# 第1波：简单飞机
	level.add_wave("plane_bullet_1", 3, 1.5, 200, 500, 2.0)
	# 第2波：更多飞机
	level.add_wave("plane_bullet_1", 5, 1.2, 150, 600, 2.0)
	# 第3波：引入双发飞机
	level.add_wave("plane_bullet_2", 3, 1.5, 200, 500, 2.0)
	# 第4波：混合
	level.add_wave("plane_bullet_1", 4, 1.0, 150, 600, 1.5)
	level.add_wave("plane_bullet_2", 3, 1.5, 200, 500, 3.0)
	# 第5波：轰炸机
	level.add_wave("plane_bomb_1", 3, 2.0, 100, 400, 2.0)

	return level

static func create_level_2() -> LevelData:
	var level = LevelData.new(1, "Border Defense")
	level.background_color = Color(0.8, 0.75, 0.65)
	level.scroll_speed = 120.0
	level.level_length = 10000.0
	level.supply_drop_types = ["bullet_power", "bullet_count", "fire_rate"]

	# 更难的配置
	level.add_wave("plane_bullet_1", 5, 1.0, 150, 600, 2.0)
	level.add_wave("plane_bullet_2", 4, 1.2, 200, 500, 2.0)
	level.add_wave("plane_bullet_3", 3, 1.5, 150, 550, 2.0)
	level.add_wave("plane_bomb_1", 4, 1.8, 100, 400, 2.0)
	level.add_wave("plane_bullet_2", 5, 1.0, 150, 600, 1.5)
	level.add_wave("plane_missile_1", 2, 2.5, 200, 500, 3.0)
	level.add_wave("helicopter_1", 3, 2.0, 100, 400, 2.0)

	return level

static func create_level_3() -> LevelData:
	var level = LevelData.new(2, "Industrial Zone")
	level.background_color = Color(0.7, 0.6, 0.5)
	level.scroll_speed = 140.0
	level.level_length = 12000.0
	level.supply_drop_types = ["bullet_power", "bullet_count", "fire_rate"]

	level.add_wave("plane_bullet_2", 5, 1.0, 150, 600, 2.0)
	level.add_wave("plane_bullet_3", 4, 1.2, 150, 550, 2.0)
	level.add_wave("plane_bomb_2", 3, 2.0, 100, 400, 2.0)
	level.add_wave("plane_missile_1", 3, 2.0, 200, 500, 2.0)
	level.add_wave("helicopter_1", 4, 1.8, 100, 400, 2.0)
	level.add_wave("tank_ground_1", 3, 2.5, 800, 900, 3.0)

	return level

static func get_level(level_id: int) -> LevelData:
	match level_id:
		0: return create_level_1()
		1: return create_level_2()
		2: return create_level_3()
		_: return create_level_1()

static func get_total_levels() -> int:
	return 3
