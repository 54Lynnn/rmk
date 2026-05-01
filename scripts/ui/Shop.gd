extends Control

@onready var points_label: Label = $PointsLabel
@onready var main_button: Button = $MainButton
@onready var go_button: Button = $GoButton

var weapon_slots = []
var weapon_data = [
	{"name": "shield", "icon": "🛡️", "level": 0},
	{"name": "lightning", "icon": "⚡", "level": 3},
	{"name": "explosive", "icon": "💥", "level": 2},
	{"name": "missile", "icon": "🚀", "level": 0},
	{"name": "fire", "icon": "🔥", "level": 0},
	{"name": "laser", "icon": "⚡", "level": 3}
]

func _ready():
	_setup_weapon_slots()
	_update_points_display()
	if main_button:
		main_button.pressed.connect(_on_main_pressed)
	if go_button:
		go_button.pressed.connect(_on_go_pressed)

func _setup_weapon_slots():
	var left_weapons = $LeftWeapons
	var right_weapons = $RightWeapons
	
	for i in range(3):
		var slot = left_weapons.get_child(i)
		if slot:
			var icon = slot.get_node("Icon")
			var level = slot.get_node("Level")
			var plus_btn = slot.get_node("PlusButton")
			var minus_btn = slot.get_node("MinusButton")
			
			if icon:
				icon.text = weapon_data[i]["icon"]
			if level:
				level.text = str(weapon_data[i]["level"])
			if plus_btn:
				plus_btn.pressed.connect(_on_upgrade_pressed.bind(i, 1))
			if minus_btn:
				minus_btn.pressed.connect(_on_upgrade_pressed.bind(i, -1))
			
			weapon_slots.append({"slot": slot, "level": level, "index": i})
	
	for i in range(3):
		var slot = right_weapons.get_child(i)
		if slot:
			var icon = slot.get_node("Icon")
			var level = slot.get_node("Level")
			var plus_btn = slot.get_node("PlusButton")
			var minus_btn = slot.get_node("MinusButton")
			
			if icon:
				icon.text = weapon_data[i + 3]["icon"]
			if level:
				level.text = str(weapon_data[i + 3]["level"])
			if plus_btn:
				plus_btn.pressed.connect(_on_upgrade_pressed.bind(i + 3, 1))
			if minus_btn:
				minus_btn.pressed.connect(_on_upgrade_pressed.bind(i + 3, -1))
			
			weapon_slots.append({"slot": slot, "level": level, "index": i + 3})

func _on_upgrade_pressed(weapon_index: int, change: int):
	var new_level = weapon_data[weapon_index]["level"] + change
	if new_level >= 0 and new_level <= 5:
		weapon_data[weapon_index]["level"] = new_level
		_update_weapon_display(weapon_index)
		AudioManager.play_sfx("buttondown")

func _update_weapon_display(index: int):
	for slot_data in weapon_slots:
		if slot_data["index"] == index:
			if slot_data["level"]:
				slot_data["level"].text = str(weapon_data[index]["level"])
			break

func _update_points_display():
	if points_label:
		points_label.text = "POINTS REMAINING: " + str(GameManager.total_score)

func _on_main_pressed():
	AudioManager.play_sfx("buttondown")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_go_pressed():
	AudioManager.play_sfx("buttondown")
	var next_level = GameManager.current_level + 1
	if next_level < 10:
		ScoreManager.unlock_level(next_level)
		GameManager.current_level = next_level
		GameManager.start_level(next_level)
		get_tree().change_scene_to_file("res://scenes/Game.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
