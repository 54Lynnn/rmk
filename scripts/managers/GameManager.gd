extends Node

signal score_updated(score)
signal health_changed(health, max_health)
signal level_completed(level)
signal game_over()
signal wave_changed(wave_num, total_waves)
signal boss_spawned(boss_name)
signal boss_defeated(boss_name)
signal auto_collecting_powerups()

enum GameState { MENU, PLAYING, PAUSED, SHOP, LEVEL_COMPLETE, GAME_OVER, BOSS_FIGHT }

var game_state: int = GameState.MENU
var current_level: int = 0
var current_wave: int = 0
var score: int = 0
var total_score: int = 0
var health: int = 100
var max_health: int = 100
var lives: int = 3
var level_progress: float = 0.0
var combo_count: int = 0
var max_combo: int = 0
var enemies_killed: int = 0
var total_enemies_killed: int = 0
var boss_encounter_level: int = 0
var difficulty_multiplier: float = 1.0

var upgrades = {
	"cannon": 1,
	"speed": 1,
	"armor": 1,
	"missile": 0,
	"laser": 0,
	"megameter": 0,
	"megalaser": 0
}

var score_to_add: int = 0

func _ready():
	process_mode = PROCESS_MODE_ALWAYS

func start_game():
	current_level = 0
	total_score = 0
	total_enemies_killed = 0
	_reset_level_state()
	game_state = GameState.PLAYING
	emit_signal("wave_changed", 0, 0)

func start_level(level: int):
	current_level = level
	_reset_level_state()
	game_state = GameState.PLAYING
	var level_info = _get_level_data(level)
	max_health = 100 + (upgrades["armor"] - 1) * 25
	health = max_health
	emit_signal("health_changed", health, max_health)

func _get_level_data(level: int) -> Dictionary:
	return GameData.LEVEL_DATA.get(level, {})

func _reset_level_state():
	current_wave = 0
	score = 0
	combo_count = 0
	max_combo = 0
	enemies_killed = 0
	level_progress = 0.0
	boss_encounter_level = 0
	difficulty_multiplier = 1.0 + current_level * 0.1

func add_score(points: int):
	var combo_bonus = 1.0 + (combo_count * 0.1)
	var final_points = int(points * combo_bonus)
	score += final_points
	total_score += final_points
	combo_count += 1
	if combo_count > max_combo:
		max_combo = combo_count
	emit_signal("score_updated", score)

func add_combo():
	combo_count += 1
	if combo_count > max_combo:
		max_combo = combo_count

func reset_combo():
	combo_count = 0

func take_damage(amount: int):
	health -= amount
	if health <= 0:
		health = 0
		lives -= 1
		emit_signal("health_changed", health, max_health)
		if lives <= 0:
			game_state = GameState.GAME_OVER
			emit_signal("game_over")
		else:
			health = max_health
			emit_signal("health_changed", health, max_health)
	else:
		emit_signal("health_changed", health, max_health)

func heal(amount: int):
	health = min(health + amount, max_health)
	emit_signal("health_changed", health, max_health)

func complete_level():
	game_state = GameState.LEVEL_COMPLETE
	# 自动拾取所有未拾取的强化掉落物
	_auto_collect_powerups()
	emit_signal("level_completed", current_level)

func _auto_collect_powerups():
	# 获取所有未拾取的强化掉落物
	var power_ups = get_tree().get_nodes_in_group("powerups")
	if power_ups.size() == 0:
		return

	# 获取玩家
	var players = get_tree().get_nodes_in_group("player")
	if players.size() == 0:
		return
	var player = players[0]

	emit_signal("auto_collecting_powerups")

	# 让所有强化掉落物飞向玩家
	for power_up in power_ups:
		if power_up.has_method("start_auto_collect"):
			power_up.start_auto_collect(player)

func set_wave(wave: int, total: int):
	current_wave = wave
	emit_signal("wave_changed", wave, total)

func get_upgrade_level(upgrade_name: String) -> int:
	return upgrades.get(upgrade_name, 0)

func upgrade_level(upgrade_name: String):
	if upgrades.has(upgrade_name):
		var current = upgrades[upgrade_name]
		var max_level = GameData.UPGRADE_COSTS.size()
		if current < max_level - 1:
			upgrades[upgrade_name] = current + 1
			return true
	return false

func get_upgrade_cost(upgrade_name: String) -> int:
	if upgrades.has(upgrade_name):
		var current = upgrades[upgrade_name]
		if current < GameData.UPGRADE_COSTS.size():
			return GameData.UPGRADE_COSTS[current]
	return -1

func pause_game():
	if game_state == GameState.PLAYING or game_state == GameState.BOSS_FIGHT:
		game_state = GameState.PAUSED
	elif game_state == GameState.PAUSED:
		game_state = GameState.PLAYING

func get_level_boss(level: int) -> String:
	return GameData.BOSS_LEVEL_MAP.get(level, "")

func has_boss(level: int) -> bool:
	var boss = GameData.BOSS_LEVEL_MAP.get(level, null)
	return boss != null and boss != ""

func get_total_waves_for_level(level: int) -> int:
	if level < GameData.WAVE_DATA.size():
		return GameData.WAVE_DATA[level].size()
	return 0

func get_wave_data(level: int, wave: int):
	if level < GameData.WAVE_DATA.size() and wave < GameData.WAVE_DATA[level].size():
		return GameData.WAVE_DATA[level][wave]
	return null

func set_difficulty(difficulty: String):
	match difficulty:
		"easy":
			difficulty_multiplier = 0.7
			lives = 5
		"normal":
			difficulty_multiplier = 1.0
			lives = 3
		"hard":
			difficulty_multiplier = 1.5
			lives = 2
		"insane":
			difficulty_multiplier = 2.0
			lives = 1

func get_difficulty() -> String:
	if difficulty_multiplier <= 0.8:
		return "easy"
	elif difficulty_multiplier <= 1.2:
		return "normal"
	elif difficulty_multiplier <= 1.8:
		return "hard"
	else:
		return "insane"
