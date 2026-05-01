extends RefCounted
class_name DifficultyBudget

# 难度预算配置
var budget_per_interval: int = 10       # 每5秒的预算
var interval_seconds: float = 5.0       # 预算间隔
var level_duration: float = 60.0        # 关卡总时长
var spawn_interval_min: float = 0.5     # 最小生成间隔
var spawn_interval_max: float = 2.0     # 最大生成间隔

# 可用敌人池（按难度排序）
var available_enemies: Array = []

# 当前状态
var current_budget: int = 0
var total_budget_used: int = 0
var elapsed_time: float = 0.0
var interval_timer: float = 0.0

func _init(p_budget: int = 10, p_interval: float = 5.0, p_duration: float = 60.0):
	budget_per_interval = p_budget
	interval_seconds = p_interval
	level_duration = p_duration
	current_budget = budget_per_interval

# 添加可用敌人到池子
func add_enemy(enemy_id: String):
	var all_enemies = EnemyData.get_all_enemy_types()
	if all_enemies.has(enemy_id):
		available_enemies.append(enemy_id)

# 添加多个敌人
func add_enemies(enemy_ids: Array):
	for id in enemy_ids:
		add_enemy(id)

# 获取敌人的难度分数
func get_enemy_difficulty(enemy_id: String) -> int:
	var all_enemies = EnemyData.get_all_enemy_types()
	if all_enemies.has(enemy_id):
		return all_enemies[enemy_id].get_total_difficulty()
	return 999

# 根据当前预算选择敌人
func select_enemy_for_budget() -> String:
	if available_enemies.is_empty():
		return ""

	# 过滤出预算内的敌人
	var affordable = []
	for enemy_id in available_enemies:
		var cost = get_enemy_difficulty(enemy_id)
		if cost <= current_budget:
			affordable.append({"id": enemy_id, "cost": cost})

	if affordable.is_empty():
		# 如果预算不够，选最便宜的
		var cheapest = available_enemies[0]
		var min_cost = get_enemy_difficulty(cheapest)
		for enemy_id in available_enemies:
			var cost = get_enemy_difficulty(enemy_id)
			if cost < min_cost:
				min_cost = cost
				cheapest = enemy_id
		return cheapest

	# 随机选择一个（倾向于用满预算）
	affordable.shuffle()
	# 优先选择接近预算上限的
	affordable.sort_custom(func(a, b): return a.cost > b.cost)

	# 70%概率选贵的，30%概率随机
	if randf() < 0.7 and affordable[0].cost <= current_budget:
		return affordable[0].id
	else:
		return affordable[randi() % affordable.size()].id

# 消费预算
func spend_budget(amount: int) -> bool:
	if amount > current_budget:
		return false
	current_budget -= amount
	total_budget_used += amount
	return true

# 更新（每帧调用）
func update(delta: float) -> Dictionary:
	elapsed_time += delta
	interval_timer += delta

	var result = {
		"should_spawn": false,
		"enemy_id": "",
		"budget_empty": false
	}

	# 检查是否需要补充预算
	if interval_timer >= interval_seconds:
		interval_timer = 0.0
		current_budget += budget_per_interval

	# 检查是否可以生成敌人
	if current_budget > 0:
		var enemy_id = select_enemy_for_budget()
		if enemy_id != "":
			var cost = get_enemy_difficulty(enemy_id)
			if cost <= current_budget:
				spend_budget(cost)
				result.should_spawn = true
				result.enemy_id = enemy_id

	# 检查关卡是否结束
	if elapsed_time >= level_duration and current_budget <= 0:
		result.budget_empty = true

	return result

# 获取当前难度进度（0-1）
func get_progress() -> float:
	return elapsed_time / level_duration

# 获取当前预算状态
func get_status() -> Dictionary:
	return {
		"current_budget": current_budget,
		"total_used": total_budget_used,
		"elapsed": elapsed_time,
		"progress": get_progress()
	}

# ========== 关卡预设 ==========

static func create_level_1_budget() -> DifficultyBudget:
	var budget = DifficultyBudget.new(10, 5.0, 60.0)
	# 关卡1：基础敌人，无特殊能力
	budget.add_enemies([
		"fighter_a",      # 小飞机+直飞+单发 = 2分
		"fighter_b",      # 小飞机+直飞+双发 = 3分
		"light_bomber"    # 小飞机+折返+投弹 = 4分
	])
	return budget

static func create_level_2_budget() -> DifficultyBudget:
	var budget = DifficultyBudget.new(12, 5.0, 60.0)
	# 关卡2：加入更复杂的组合
	budget.add_enemies([
		"fighter_a",          # 2分
		"fighter_b",          # 3分
		"fighter_c",          # 中飞机+正弦+三发 = 5分
		"bomber_a",           # 中飞机+折返+投弹 = 5分
		"missile_carrier"     # 大飞机+正弦+导弹 = 7分
	])
	return budget

static func create_level_3_budget() -> DifficultyBudget:
	var budget = DifficultyBudget.new(15, 5.0, 60.0)
	# 关卡3：加入特殊能力
	budget.add_enemies([
		"fighter_b",          # 3分
		"fighter_c",          # 5分
		"bomber_b",           # 大飞机+折返+投弹 = 6分
		"missile_carrier",    # 7分
		"attack_heli",        # 直升机+悬停+双发 = 5分
		"ground_tank",        # 坦克+地面+单发 = 5分
		"shielded_bomber",    # 大飞机+折返+投弹+护盾 = 8分
		"evasive_fighter"     # 小飞机+折线+双发+闪避 = 6分
	])
	return budget

static func get_budget_for_level(level: int) -> DifficultyBudget:
	match level:
		0: return create_level_1_budget()
		1: return create_level_2_budget()
		2: return create_level_3_budget()
		_: return create_level_1_budget()
