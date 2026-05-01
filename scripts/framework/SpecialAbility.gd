extends RefCounted
class_name SpecialAbility

enum AbilityType {
	NONE,           # 无特殊能力
	SHIELD,         # 护盾：格挡一定伤害后破裂，破裂时反击
	EVASION,        # 闪避：有概率躲避攻击
	SPLIT,          # 分裂：死亡时分裂成多个小敌人
	SUICIDE,        # 自爆：靠近玩家时爆炸
	SUMMON,         # 召唤：定期召唤小兵
	REGEN,          # 再生：缓慢恢复血量
	ARMORED         # 装甲：减少受到的伤害
}

var ability_type: int = AbilityType.NONE

# 护盾参数
var shield_health: int = 20
var shield_max_health: int = 20
var shield_active: bool = false
var shield_broken_counter_attack: bool = true  # 破裂时是否反击
var counter_attack_pattern: AttackPattern = null  # 反击用的攻击模式

# 闪避参数
var evasion_chance: float = 0.2  # 20%闪避概率

# 分裂参数
var split_count: int = 2
var split_enemy_id: String = "plane_bullet_1"

# 自爆参数
var suicide_range: float = 100.0
var suicide_damage: int = 30

# 召唤参数
var summon_interval: float = 5.0
var summon_enemy_id: String = "plane_bullet_1"
var summon_timer: float = 0.0

# 再生参数
var regen_rate: float = 2.0  # 每秒恢复2点血
var regen_timer: float = 0.0

# 装甲参数
var damage_reduction: int = 5  # 减少5点伤害

func _init(p_type: int = AbilityType.NONE):
	ability_type = p_type
	_setup()

func _setup():
	match ability_type:
		AbilityType.NONE:
			pass
		AbilityType.SHIELD:
			shield_health = 20
			shield_max_health = 20
			shield_active = true
			shield_broken_counter_attack = true
			counter_attack_pattern = AttackPattern.double_shot()
		AbilityType.EVASION:
			evasion_chance = 0.2
		AbilityType.SPLIT:
			split_count = 2
			split_enemy_id = "plane_bullet_1"
		AbilityType.SUICIDE:
			suicide_range = 100.0
			suicide_damage = 30
		AbilityType.SUMMON:
			summon_interval = 5.0
			summon_enemy_id = "plane_bullet_1"
			summon_timer = 0.0
		AbilityType.REGEN:
			regen_rate = 2.0
			regen_timer = 0.0
		AbilityType.ARMORED:
			damage_reduction = 5

# 处理受到伤害
func on_take_damage(damage: int) -> int:
	match ability_type:
		AbilityType.SHIELD:
			if shield_active:
				shield_health -= damage
				if shield_health <= 0:
					shield_active = false
					return 0  # 护盾吸收了所有伤害
				return 0  # 护盾吸收了伤害
			return damage
		AbilityType.EVASION:
			if randf() < evasion_chance:
				return 0  # 闪避成功，不受伤害
			return damage
		AbilityType.ARMORED:
			return max(1, damage - damage_reduction)  # 减少伤害，至少1点
		_:
			return damage

# 检查护盾是否破裂（需要触发反击）
func check_shield_broken() -> bool:
	if ability_type == AbilityType.SHIELD and not shield_active and shield_broken_counter_attack:
		shield_broken_counter_attack = false  # 只反击一次
		return true
	return false

# 更新（每帧调用）
func update(delta: float, enemy_pos: Vector2, player_pos: Vector2) -> Dictionary:
	var result = {
		"should_counter_attack": false,
		"counter_attack_pattern": null,
		"should_split": false,
		"should_suicide": false,
		"should_summon": false,
		"summon_enemy_id": "",
		"regen_amount": 0
	}

	match ability_type:
		AbilityType.SUICIDE:
			if enemy_pos.distance_to(player_pos) < suicide_range:
				result.should_suicide = true

		AbilityType.SUMMON:
			summon_timer += delta
			if summon_timer >= summon_interval:
				summon_timer = 0.0
				result.should_summon = true
				result.summon_enemy_id = summon_enemy_id

		AbilityType.REGEN:
			regen_timer += delta
			if regen_timer >= 1.0:
				regen_timer = 0.0
				result.regen_amount = regen_rate

	return result

# 死亡时处理
func on_death(enemy_pos: Vector2) -> Dictionary:
	var result = {
		"should_split": false,
		"split_count": 0,
		"split_enemy_id": "",
		"should_explode": false,
		"explode_damage": 0,
		"explode_range": 0.0
	}

	match ability_type:
		AbilityType.SPLIT:
			result.should_split = true
			result.split_count = split_count
			result.split_enemy_id = split_enemy_id

		AbilityType.SUICIDE:
			result.should_explode = true
			result.explode_damage = suicide_damage
			result.explode_range = suicide_range

	return result

# 获取能力描述
func get_description() -> String:
	match ability_type:
		AbilityType.NONE: return ""
		AbilityType.SHIELD: return "护盾(" + str(shield_max_health) + ")"
		AbilityType.EVASION: return "闪避(" + str(int(evasion_chance * 100)) + "%)"
		AbilityType.SPLIT: return "分裂(" + str(split_count) + ")"
		AbilityType.SUICIDE: return "自爆"
		AbilityType.SUMMON: return "召唤"
		AbilityType.REGEN: return "再生"
		AbilityType.ARMORED: return "装甲"
		_: return ""

# 工厂方法
static func none() -> SpecialAbility:
	return SpecialAbility.new(AbilityType.NONE)

static func shield(p_health: int = 20) -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.SHIELD)
	ability.shield_health = p_health
	ability.shield_max_health = p_health
	return ability

static func evasion(chance: float = 0.2) -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.EVASION)
	ability.evasion_chance = chance
	return ability

static func split(count: int = 2, enemy_id: String = "plane_bullet_1") -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.SPLIT)
	ability.split_count = count
	ability.split_enemy_id = enemy_id
	return ability

static func suicide(range: float = 100.0, damage: int = 30) -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.SUICIDE)
	ability.suicide_range = range
	ability.suicide_damage = damage
	return ability

static func summon(interval: float = 5.0, enemy_id: String = "plane_bullet_1") -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.SUMMON)
	ability.summon_interval = interval
	ability.summon_enemy_id = enemy_id
	return ability

static func regen(rate: float = 2.0) -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.REGEN)
	ability.regen_rate = rate
	return ability

static func armored(reduction: int = 5) -> SpecialAbility:
	var ability = SpecialAbility.new(AbilityType.ARMORED)
	ability.damage_reduction = reduction
	return ability
