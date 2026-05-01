extends Control

const LEVEL_COUNT = 10

@onready var title_label: Label = $TitleLabel
@onready var map_label: Label = $MapContainer/MapLabel
@onready var population_label: Label = $IntelPanel/PopulationLabel
@onready var export_label: Label = $IntelPanel/ExportLabel
@onready var description_label: Label = $IntelPanel/DescriptionLabel
@onready var enemy_name: Label = $IntelPanel/EnemyName
@onready var enemy_weapon: Label = $IntelPanel/EnemyWeapon
@onready var enemy_armor: Label = $IntelPanel/EnemyArmor
@onready var enemy_score: Label = $IntelPanel/EnemyScore
@onready var enemy_icon: Label = $IntelPanel/EnemyIcon
@onready var invade_button: Button = $InvadeButton
@onready var back_button: Button = $BackButton

var current_level: int = 0

var level_data = [
	{
		"name": "MISSION 1",
		"location": "TRAINING GROUNDS",
		"population": "1,500",
		"export": "Military training equipment",
		"description": "Basic training for new Atomic Tank pilots. Learn the ropes here!",
		"enemy": {"name": "Training Drone", "weapon": "Basic lasers", "armor": 50, "score": 100, "icon": "🤖"}
	},
	{
		"name": "MISSION 2", 
		"location": "BORDER OUTPOST",
		"population": "5,200",
		"export": "Border defense systems",
		"description": "Enemy forces have gathered at the border. Stop their advance!",
		"enemy": {"name": "Scout Helicopter", "weapon": "Light missiles", "armor": 80, "score": 300, "icon": "🚁"}
	},
	{
		"name": "MISSION 3",
		"location": "INDUSTRIAL ZONE",
		"population": "12,000",
		"export": "Heavy machinery",
		"description": "The enemy's industrial complex produces their war machines. Destroy it!",
		"enemy": {"name": "Bomber Jet", "weapon": "Bombs", "armor": 120, "score": 500, "icon": "✈️"}
	},
	{
		"name": "MISSION 4",
		"location": "NAVAL BASE",
		"population": "8,500",
		"export": "Naval vessels",
		"description": "Enemy naval forces are preparing to strike. Sink them!",
		"enemy": {"name": "Destroyer Ship", "weapon": "Naval cannons", "armor": 150, "score": 800, "icon": "🚢"}
	},
	{
		"name": "MISSION 5",
		"location": "AIRFIELD",
		"population": "3,200",
		"export": "Aircraft parts",
		"description": "The enemy airfield launches constant attacks. Take it out!",
		"enemy": {"name": "Fighter Squadron", "weapon": "Air-to-air missiles", "armor": 100, "score": 600, "icon": "🛩️"}
	},
	{
		"name": "MISSION 6",
		"location": "MOUNTAIN FORTRESS",
		"population": "2,800",
		"export": "Rare minerals",
		"description": "A heavily fortified mountain base. Break through their defenses!",
		"enemy": {"name": "Tank Battalion", "weapon": "Heavy cannons", "armor": 200, "score": 1000, "icon": "🚗"}
	},
	{
		"name": "MISSION 7",
		"location": "DESERT OUTPOST",
		"population": "4,500",
		"export": "Oil and fuel",
		"description": "Enemy fuel supplies in the desert. Cut off their resources!",
		"enemy": {"name": "Missile Truck", "weapon": "Surface-to-surface missiles", "armor": 130, "score": 700, "icon": "🚛"}
	},
	{
		"name": "MISSION 8",
		"location": "JUNGLE HIDEOUT",
		"population": "6,700",
		"export": "Exotic weapons",
		"description": "Hidden deep in the jungle, this base develops secret weapons!",
		"enemy": {"name": "Stealth Bomber", "weapon": "Stealth missiles", "armor": 160, "score": 1200, "icon": "🛸"}
	},
	{
		"name": "MISSION 9",
		"location": "KILLINGRAD",
		"population": "45,203,201",
		"export": "High-tech equipment",
		"description": "This vast metropolis is the heart of the enemy empire. Don't fail us now, Atomic Tank!",
		"enemy": {"name": "KB-72 Mokum assault helicopter", "weapon": "Air-to-surface missiles", "armor": 180, "score": 2000, "icon": "🚁"}
	},
	{
		"name": "MISSION 10",
		"location": "ENEMY CAPITAL",
		"population": "78,500,000",
		"export": "Government secrets",
		"description": "The final assault on the enemy capital. End this war!",
		"enemy": {"name": "Emperor's Mech", "weapon": "Ultimate laser cannon", "armor": 500, "score": 5000, "icon": "🤖"}
	}
]

func _ready():
	current_level = GameManager.current_level
	_update_level_display()
	if invade_button:
		invade_button.pressed.connect(_on_invade_pressed)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)

func _update_level_display():
	var data = level_data[current_level]
	
	if title_label:
		title_label.text = data["name"]
	if map_label:
		map_label.text = data["location"]
	if population_label:
		population_label.text = "Population: " + data["population"]
	if export_label:
		export_label.text = "Primary Export: " + data["export"]
	if description_label:
		description_label.text = data["description"]
	
	var enemy = data["enemy"]
	if enemy_name:
		enemy_name.text = enemy["name"]
	if enemy_weapon:
		enemy_weapon.text = "Weapon: " + enemy["weapon"]
	if enemy_armor:
		enemy_armor.text = "Armor: " + str(enemy["armor"])
	if enemy_score:
		enemy_score.text = "Score: " + str(enemy["score"])
	if enemy_icon:
		enemy_icon.text = enemy["icon"]

func _on_invade_pressed():
	AudioManager.play_sfx("buttondown")
	GameManager.start_level(current_level)
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_back_pressed():
	AudioManager.play_sfx("buttonup")
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
