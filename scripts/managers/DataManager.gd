extends Node

var craft_data: Dictionary = {}
var wave_data: Array = []
var level_data: Dictionary = {}
var boss_data: Dictionary = {}
var boss_level_map: Dictionary = {}
var survival_data: Dictionary = {}

func _ready():
	load_all_data()

func load_all_data():
	craft_data = GameData.CRAFT_DATA.duplicate(true)
	wave_data = GameData.WAVE_DATA.duplicate(true)
	level_data = GameData.LEVEL_DATA.duplicate(true)
	boss_data = GameData.BOSS_DATA.duplicate(true)
	boss_level_map = GameData.BOSS_LEVEL_MAP.duplicate(true)

func get_craft(id: String) -> Dictionary:
	return craft_data.get(id, {})

func get_craft_points(id: String) -> int:
	var c = craft_data.get(id, {})
	return c.get("points", 0)

func get_craft_armor(id: String) -> int:
	var c = craft_data.get(id, {})
	return c.get("armor", 0)

func get_level_info(level: int) -> Dictionary:
	return level_data.get(level, {})

func get_boss_info(boss_name: String) -> Dictionary:
	return boss_data.get(boss_name, {})

func get_boss_level_info(boss_name: String, level: String) -> Dictionary:
	var boss = boss_data.get(boss_name, {})
	return boss.get(level, {})

func get_boss_for_level(level: int) -> String:
	return boss_level_map.get(level, "")

func has_boss(level: int) -> bool:
	var boss = boss_level_map.get(level, null)
	return boss != null and boss != ""

func get_wave_count(level: int) -> int:
	if level < wave_data.size():
		return wave_data[level].size()
	return 0

func get_wave(level: int, wave: int) -> Dictionary:
	if level < wave_data.size() and wave < wave_data[level].size():
		return wave_data[level][wave].duplicate(true)
	return {}

func get_level_length(level: int) -> int:
	var info = level_data.get(level, {})
	return info.get("length", 10000)

func get_survival_wave(difficulty: int, wave: int) -> Dictionary:
	var diff_data = survival_data.get(difficulty, {})
	var waves = diff_data.get("waves", [])
	if wave < waves.size():
		return waves[wave].duplicate(true)
	return {}

func get_upgrade_name(key: String) -> String:
	return GameData.UPGRADE_NAMES.get(key, key)

func get_upgrade_desc(key: String) -> String:
	return GameData.UPGRADE_DESCRIPTIONS.get(key, "")

func get_upgrade_cost(level: int) -> int:
	if level < GameData.UPGRADE_COSTS.size():
		return GameData.UPGRADE_COSTS[level]
	return -1

func get_max_upgrade_level() -> int:
	return GameData.UPGRADE_COSTS.size()
