extends RefCounted
class_name PlayerStats

signal stat_changed(stat_name, value)

var max_health: int = 100
var health: int = 100
var bullet_power: int = 10
var bullet_count: int = 1
var shots_per_second: float = 4.0
var move_speed: float = 600.0

func _init():
	pass

func reset():
	max_health = 100
	health = 100
	bullet_power = 10
	bullet_count = 1
	shots_per_second = 4.0
	move_speed = 600.0
	emit_signal("stat_changed", "all", 0)

func set_max_health(value: int):
	max_health = value
	emit_signal("stat_changed", "max_health", max_health)

func set_health(value: int):
	health = clamp(value, 0, max_health)
	emit_signal("stat_changed", "health", health)

func increase_bullet_power(amount: int = 5):
	bullet_power += amount
	emit_signal("stat_changed", "bullet_power", bullet_power)

func increase_bullet_count():
	if bullet_count < 7:
		bullet_count += 1
		emit_signal("stat_changed", "bullet_count", bullet_count)

func increase_fire_rate():
	var new_rate = shots_per_second * 1.1
	if new_rate >= 6.0:
		new_rate = 6.0
	shots_per_second = new_rate
	emit_signal("stat_changed", "shots_per_second", shots_per_second)

func get_fire_interval() -> float:
	return 1.0 / shots_per_second
