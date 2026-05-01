extends Node
class_name Entity

signal health_changed(current, max_hp)
signal died()

var entity_name: String = ""
var max_health: int = 100
var health: int = 100
var speed: float = 100.0
var alive: bool = true

func _init(name: String = "", hp: int = 100, spd: float = 100.0):
	entity_name = name
	max_health = hp
	health = hp
	speed = spd

func take_damage(amount: int) -> bool:
	if not alive:
		return false
	health -= amount
	emit_signal("health_changed", health, max_health)
	if health <= 0:
		health = 0
		die()
		return true
	return false

func heal(amount: int):
	health = min(health + amount, max_health)
	emit_signal("health_changed", health, max_health)

func die():
	if not alive:
		return
	alive = false
	emit_signal("died")

func get_health_ratio() -> float:
	return float(health) / float(max_health) if max_health > 0 else 0.0
