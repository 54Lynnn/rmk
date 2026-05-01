extends Node

var high_scores: Array = []
var total_score: int = 0
var total_enemies_killed: int = 0
var total_bosses_killed: int = 0
var total_deaths: int = 0
var longest_combo: int = 0
var levels_unlocked: int = 1
var achievements: Dictionary = {}
var current_session_kills: int = 0
var current_session_bosses: int = 0

const SAVE_PATH = "user://save_data.dat"

func _ready():
	load_save_data()

func add_score(points: int):
	total_score += points

func add_kill():
	current_session_kills += 1
	total_enemies_killed += 1

func add_boss_kill():
	current_session_bosses += 1
	total_bosses_killed += 1

func add_death():
	total_deaths += 1

func update_combo(combo: int):
	if combo > longest_combo:
		longest_combo = combo

func unlock_level(level: int):
	if level >= levels_unlocked:
		levels_unlocked = level + 1

func is_level_unlocked(level: int) -> bool:
	return level < levels_unlocked

func add_high_score(score: int, level: int = -1):
	high_scores.append({
		"score": score,
		"level": level,
		"date": Time.get_unix_time_from_system()
	})
	high_scores.sort_custom(func(a, b): return a.score > b.score)
	if high_scores.size() > 10:
		high_scores.resize(10)

func get_high_scores() -> Array:
	return high_scores

func get_top_score() -> int:
	if high_scores.size() > 0:
		return high_scores[0].score
	return 0

func reset_session_stats():
	current_session_kills = 0
	current_session_bosses = 0

func save_save_data():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data = {
			"total_score": total_score,
			"total_enemies_killed": total_enemies_killed,
			"total_bosses_killed": total_bosses_killed,
			"total_deaths": total_deaths,
			"longest_combo": longest_combo,
			"levels_unlocked": levels_unlocked,
			"high_scores": high_scores,
			"achievements": achievements
		}
		file.store_var(data)
		file.close()

func load_save_data():
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data = file.get_var()
		total_score = data.get("total_score", 0)
		total_enemies_killed = data.get("total_enemies_killed", 0)
		total_bosses_killed = data.get("total_bosses_killed", 0)
		total_deaths = data.get("total_deaths", 0)
		longest_combo = data.get("longest_combo", 0)
		levels_unlocked = data.get("levels_unlocked", 1)
		high_scores = data.get("high_scores", [])
		achievements = data.get("achievements", {})
		file.close()
