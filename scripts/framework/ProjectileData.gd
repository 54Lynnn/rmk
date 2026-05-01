extends RefCounted
class_name ProjectileData

enum ProjectileType {
	BULLET,
	BOMB_SMALL,
	BOMB_MEDIUM,
	BOMB_LARGE,
	MISSILE
}

var type: int = ProjectileType.BULLET
var damage: int = 10
var speed: float = 300.0
var health: int = 999999
var can_be_destroyed: bool = false
var lifetime: float = 5.0
var color: Color = Color.WHITE

func _init(p_type: int = ProjectileType.BULLET):
	type = p_type
	_setup()

func _setup():
	match type:
		ProjectileType.BULLET:
			damage = 10
			speed = 300.0
			health = 999999
			can_be_destroyed = false
			lifetime = 5.0
			color = Color(1, 0.3, 0.3)
		ProjectileType.BOMB_SMALL:
			damage = 5
			speed = 150.0
			health = 10
			can_be_destroyed = true
			lifetime = 8.0
			color = Color(0.8, 0.2, 0.2)
		ProjectileType.BOMB_MEDIUM:
			damage = 10
			speed = 120.0
			health = 20
			can_be_destroyed = true
			lifetime = 10.0
			color = Color(0.8, 0.4, 0.1)
		ProjectileType.BOMB_LARGE:
			damage = 20
			speed = 80.0
			health = 50
			can_be_destroyed = true
			lifetime = 12.0
			color = Color(0.1, 0.1, 0.1)
		ProjectileType.MISSILE:
			damage = 15
			speed = 200.0
			health = 15
			can_be_destroyed = true
			lifetime = 8.0
			color = Color(0.4, 0.4, 0.4)

static func from_string(type_name: String) -> ProjectileData:
	match type_name:
		"bullet": return ProjectileData.new(ProjectileType.BULLET)
		"bomb_small": return ProjectileData.new(ProjectileType.BOMB_SMALL)
		"bomb_medium": return ProjectileData.new(ProjectileType.BOMB_MEDIUM)
		"bomb_large": return ProjectileData.new(ProjectileType.BOMB_LARGE)
		"missile": return ProjectileData.new(ProjectileType.MISSILE)
		_: return ProjectileData.new(ProjectileType.BULLET)
