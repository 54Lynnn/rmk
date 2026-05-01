extends RefCounted
class_name Chassis

enum ChassisType {
	PLANE_SMALL,    # 小飞机
	PLANE_MEDIUM,   # 中飞机
	PLANE_LARGE,    # 大飞机
	HELICOPTER,     # 直升机
	TANK,           # 坦克
}

var chassis_type: int = ChassisType.PLANE_SMALL
var display_name: String = ""
var max_health: int = 10
var base_difficulty: int = 1
var points: int = 50
var body_color: Color = Color.WHITE
var size_scale: float = 1.0

func _init(p_type: int = ChassisType.PLANE_SMALL):
	chassis_type = p_type
	_setup()

func _setup():
	match chassis_type:
		ChassisType.PLANE_SMALL:
			display_name = "Small Plane"
			max_health = 10
			base_difficulty = 1
			points = 50
			body_color = Color(0.8, 0.4, 0.2)
			size_scale = 1.0
		ChassisType.PLANE_MEDIUM:
			display_name = "Medium Plane"
			max_health = 15
			base_difficulty = 2
			points = 70
			body_color = Color(0.6, 0.6, 0.8)
			size_scale = 1.2
		ChassisType.PLANE_LARGE:
			display_name = "Large Plane"
			max_health = 20
			base_difficulty = 3
			points = 100
			body_color = Color(0.3, 0.4, 0.8)
			size_scale = 1.5
		ChassisType.HELICOPTER:
			display_name = "Helicopter"
			max_health = 25
			base_difficulty = 3
			points = 90
			body_color = Color(0.2, 0.5, 0.2)
			size_scale = 1.0
		ChassisType.TANK:
			display_name = "Tank"
			max_health = 30
			base_difficulty = 3
			points = 80
			body_color = Color(0.3, 0.5, 0.2)
			size_scale = 1.3

# 工厂方法
static func plane_small() -> Chassis:
	return Chassis.new(ChassisType.PLANE_SMALL)

static func plane_medium() -> Chassis:
	return Chassis.new(ChassisType.PLANE_MEDIUM)

static func plane_large() -> Chassis:
	return Chassis.new(ChassisType.PLANE_LARGE)

static func helicopter() -> Chassis:
	return Chassis.new(ChassisType.HELICOPTER)

static func tank() -> Chassis:
	return Chassis.new(ChassisType.TANK)
