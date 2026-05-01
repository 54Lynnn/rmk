extends Node

signal wave_started(wave_num, total_waves, wave_info)
signal wave_completed(wave_num)
signal all_waves_completed()
signal enemy_spawned(enemy_id)
signal enemy_destroyed(enemy)

var current_level: int = 0
var enemies_killed: int = 0
var total_enemies_spawned: int = 0

# 使用难度预算系统
var difficulty_budget: DifficultyBudget
var spawn_timer: float = 0.0
var level_active: bool = false
var level_completed: bool = false

# 生成间隔（根据难度动态调整）
var current_spawn_interval: float = 1.5

func _ready():
	pass

func start_level(level: int):
	current_level = level
	enemies_killed = 0
	total_enemies_spawned = 0
	spawn_timer = 0.0
	level_active = true
	level_completed = false

	# 创建难度预算
	difficulty_budget = DifficultyBudget.get_budget_for_level(level)

	emit_signal("wave_started", 1, 1, {
		"level": level,
		"budget": difficulty_budget.budget_per_interval,
		"duration": difficulty_budget.level_duration
	})

func update_wave(delta: float, scroll_speed: float):
	if not level_active or level_completed:
		return

	spawn_timer += delta

	# 更新难度预算
	var budget_result = difficulty_budget.update(delta)

	# 检查关卡是否完成
	if budget_result.budget_empty and spawn_timer > 3.0:
		# 等待场上敌人清理完
		var remaining_enemies = get_tree().get_nodes_in_group("enemies").size()
		if remaining_enemies == 0:
			level_completed = true
			level_active = false
			emit_signal("all_waves_completed")
		return

	# 根据预算结果生成敌人
	if budget_result.should_spawn:
		var enemy_id = budget_result.enemy_id
		if enemy_id != "":
			# 计算生成间隔（根据剩余预算动态调整）
			var status = difficulty_budget.get_status()
			var budget_ratio = float(status.current_budget) / float(difficulty_budget.budget_per_interval)
			current_spawn_interval = lerp(difficulty_budget.spawn_interval_min, difficulty_budget.spawn_interval_max, budget_ratio)

			if spawn_timer >= current_spawn_interval:
				spawn_timer = 0.0
				emit_signal("enemy_spawned", enemy_id)
				total_enemies_spawned += 1

func on_enemy_destroyed():
	enemies_killed += 1
	emit_signal("enemy_destroyed", null)

func get_level_progress() -> float:
	if difficulty_budget:
		return difficulty_budget.get_progress()
	return 0.0

func get_remaining_budget() -> int:
	if difficulty_budget:
		return difficulty_budget.current_budget
	return 0

func is_level_active() -> bool:
	return level_active

func is_level_completed() -> bool:
	return level_completed

func get_total_spawned() -> int:
	return total_enemies_spawned

func get_total_killed() -> int:
	return enemies_killed

func get_budget_status() -> Dictionary:
	if difficulty_budget:
		return difficulty_budget.get_status()
	return {}
