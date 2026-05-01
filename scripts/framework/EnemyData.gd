extends RefCounted
class_name EnemyData

# 敌人 = 机体 + 行为 + 攻击 + 特殊能力
# 四维完全独立，自由组合

var id: String = ""
var display_name: String = ""

# 四维组件
var chassis: Chassis           # 机体：决定外观、血量、基础分
var behavior: EnemyBehavior    # 行为：决定移动方式
var attack_pattern: AttackPattern  # 攻击：决定武器类型
var special_ability: SpecialAbility  # 特殊能力：额外机制

func _init(p_id: String = "", p_name: String = ""):
	id = p_id
	display_name = p_name

# 获取总难度分数 = 机体分 + 攻击分 + 能力分
func get_total_difficulty() -> int:
	var chassis_score = chassis.base_difficulty if chassis else 0
	var attack_score = attack_pattern.difficulty_score if attack_pattern else 0
	var ability_score = 2 if special_ability and special_ability.ability_type != SpecialAbility.AbilityType.NONE else 0
	return chassis_score + attack_score + ability_score

# 获取最大血量（来自机体）
func get_max_health() -> int:
	return chassis.max_health if chassis else 10

# 获取击败得分（来自机体）
func get_points() -> int:
	return chassis.points if chassis else 50

# 获取外观颜色（来自机体）
func get_body_color() -> Color:
	return chassis.body_color if chassis else Color.WHITE

# 获取机体类型
func get_chassis_type() -> int:
	return chassis.chassis_type if chassis else Chassis.ChassisType.PLANE_SMALL

# ========== 工厂方法：自由组合 ==========

# 基础方法：给定四个维度，创建敌人
static func create_enemy(p_chassis: Chassis, p_behavior: EnemyBehavior, 
						 p_attack: AttackPattern, p_ability: SpecialAbility = null,
						 p_id: String = "", p_name: String = "") -> EnemyData:
	var data = EnemyData.new(p_id, p_name)
	data.chassis = p_chassis
	data.behavior = p_behavior
	data.attack_pattern = p_attack
	data.special_ability = p_ability if p_ability else SpecialAbility.none()
	return data

# 快速创建：只指定ID，系统随机组合
static func create_random_enemy(difficulty_limit: int = 10) -> EnemyData:
	var data = EnemyData.new()
	
	# 随机选择机体
	var chassis_types = [Chassis.plane_small(), Chassis.plane_medium(), 
						 Chassis.plane_large(), Chassis.helicopter(), Chassis.tank()]
	data.chassis = chassis_types[randi() % chassis_types.size()]
	
	# 随机选择行为
	var behaviors = [EnemyBehavior.straight(), EnemyBehavior.sine_wave(),
					 EnemyBehavior.zigzag(), EnemyBehavior.hover(),
					 EnemyBehavior.turn_back(), EnemyBehavior.ground_move()]
	data.behavior = behaviors[randi() % behaviors.size()]
	
	# 随机选择攻击
	var attacks = [AttackPattern.single(), AttackPattern.double_shot(),
				   AttackPattern.triple_shot(), AttackPattern.bomb_drop(),
				   AttackPattern.missile()]
	data.attack_pattern = attacks[randi() % attacks.size()]
	
	# 无特殊能力（后面关卡再加）
	data.special_ability = SpecialAbility.none()
	
	# 生成ID
	data.id = "random_" + str(randi())
	data.display_name = data.chassis.display_name
	
	return data

# ========== 预设组合（使用有意义的名称） ==========

# 战斗机系列
static func create_fighter_a() -> EnemyData:
	return create_enemy(
		Chassis.plane_small(),
		EnemyBehavior.straight(),
		AttackPattern.single(),
		SpecialAbility.none(),
		"fighter_a", "Fighter A"
	)

static func create_fighter_b() -> EnemyData:
	return create_enemy(
		Chassis.plane_small(),
		EnemyBehavior.straight(),
		AttackPattern.double_shot(),
		SpecialAbility.none(),
		"fighter_b", "Fighter B"
	)

static func create_fighter_c() -> EnemyData:
	return create_enemy(
		Chassis.plane_medium(),
		EnemyBehavior.sine_wave(),
		AttackPattern.triple_shot(),
		SpecialAbility.none(),
		"fighter_c", "Fighter C"
	)

# 轰炸机系列
static func create_light_bomber() -> EnemyData:
	return create_enemy(
		Chassis.plane_small(),
		EnemyBehavior.turn_back(),
		AttackPattern.bomb_drop(),
		SpecialAbility.none(),
		"light_bomber", "Light Bomber"
	)

static func create_bomber_a() -> EnemyData:
	return create_enemy(
		Chassis.plane_medium(),
		EnemyBehavior.turn_back(),
		AttackPattern.bomb_drop(),
		SpecialAbility.none(),
		"bomber_a", "Bomber A"
	)

static func create_bomber_b() -> EnemyData:
	return create_enemy(
		Chassis.plane_large(),
		EnemyBehavior.turn_back(),
		AttackPattern.bomb_drop(),
		SpecialAbility.none(),
		"bomber_b", "Bomber B"
	)

# 导弹载机
static func create_missile_carrier() -> EnemyData:
	return create_enemy(
		Chassis.plane_large(),
		EnemyBehavior.sine_wave(),
		AttackPattern.missile(),
		SpecialAbility.none(),
		"missile_carrier", "Missile Carrier"
	)

# 直升机
static func create_attack_heli() -> EnemyData:
	return create_enemy(
		Chassis.helicopter(),
		EnemyBehavior.hover(),
		AttackPattern.double_shot(),
		SpecialAbility.none(),
		"attack_heli", "Attack Helicopter"
	)

# 地面单位
static func create_ground_tank() -> EnemyData:
	return create_enemy(
		Chassis.tank(),
		EnemyBehavior.ground_move(),
		AttackPattern.single(),
		SpecialAbility.none(),
		"ground_tank", "Ground Tank"
	)

# 带特殊能力的敌人
static func create_shielded_bomber() -> EnemyData:
	return create_enemy(
		Chassis.plane_large(),
		EnemyBehavior.turn_back(),
		AttackPattern.bomb_drop(),
		SpecialAbility.shield(20),
		"shielded_bomber", "Shielded Bomber"
	)

static func create_evasive_fighter() -> EnemyData:
	return create_enemy(
		Chassis.plane_small(),
		EnemyBehavior.zigzag(),
		AttackPattern.double_shot(),
		SpecialAbility.evasion(0.3),
		"evasive_fighter", "Evasive Fighter"
	)

static func get_all_enemy_types() -> Dictionary:
	return {
		"fighter_a": create_fighter_a(),
		"fighter_b": create_fighter_b(),
		"fighter_c": create_fighter_c(),
		"light_bomber": create_light_bomber(),
		"bomber_a": create_bomber_a(),
		"bomber_b": create_bomber_b(),
		"missile_carrier": create_missile_carrier(),
		"attack_heli": create_attack_heli(),
		"ground_tank": create_ground_tank(),
		"shielded_bomber": create_shielded_bomber(),
		"evasive_fighter": create_evasive_fighter(),
	}
