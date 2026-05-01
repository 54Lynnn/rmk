extends Node

enum WeaponType { NONE, MACHINE_GUN, MISSILE, LASER, MEGA_LASER, FLAMETHROWER, SHIELD }

const LEVEL_DATA = {
	0: {
		"name": "FRIGISTAN",
		"display_name": "Frigistan（冰雪之国）",
		"length": 10000,
		"bg": "frigistan",
		"enemy_color": Color.LIGHT_BLUE,
		"intel": [
			"人口：32,440\n主要出口：雪球\n\n这片冰封废土上部署着敌人的早期预警系统。原子坦克，别让我们失望！",
			"人口：23,815\n平均气温：-33°C\n\n在冬季，极昼的太阳永不落下。另外，记得穿好保暖内衣。"
		]
	},
	1: {
		"name": "BLASTNYA",
		"display_name": "Blastnya（爆炸海岸）",
		"length": 15000,
		"bg": "blastnya",
		"enemy_color": Color.ORANGE,
		"intel": [
			"人口：643,030\n主要出口：邮购新娘\n\nBlastnya壮丽的海岸吸引着游客和敌方指挥官。干掉他们，原子坦克！",
			"人口：523,984\n货币单位：Blastnik\n\n在冲突爆发前，Blastnya因其有利汇率而深受背包客欢迎。"
		]
	},
	2: {
		"name": "PETROVAKIA",
		"display_name": "Petrovakia（石油之国）",
		"length": 25000,
		"bg": "petrovakia",
		"enemy_color": Color.YELLOW_GREEN,
		"intel": [
			"人口：3,942,356\n主要出口：石油、原油、天然气\n\nPetrovakia的富饶油田滋养着敌人庞大的战争机器。原子坦克，别松懈！",
			"人口：3,212,456\n国鸟：猩红公鸡\n\n鲜为人知的是，Petrovakia拥有3000多种鸟类。"
		]
	},
	3: {
		"name": "DICTASTROIKA",
		"display_name": "Dictastroika（核子之地）",
		"length": 20000,
		"bg": "dictastroika",
		"enemy_color": Color.ORANGE_RED,
		"intel": [
			"人口：2,322,125\n主要出口：钚棒\n\n该地区的核反应堆为无数自由之敌提供能源和武器。",
			"人口：2,122,165\n政体：技术官僚制\n\nNuke-Corp的走狗们确保每月都有新反应堆建成。"
		]
	},
	4: {
		"name": "ZAMBLAMIA",
		"display_name": "Zamblamia（雨林之地）",
		"length": 30000,
		"bg": "zamblamia",
		"enemy_color": Color.GREEN,
		"intel": [
			"人口：1,212,496\n主要出口：Hambobolubia死亡面具\n\n敌人的军火库伪装在这片湿热雨林中。尽情扫射吧！",
			"人口：721,572\n平均气温：39.5°C\n\nZamblamia最常见的死因是蚊虫叮咬。当地蚊子可长至6英寸。"
		]
	},
	5: {
		"name": "TANKYLVANIA",
		"display_name": "Tankylvania（坦克尼亚）",
		"length": 30000,
		"bg": "tankylvania",
		"enemy_color": Color.PURPLE,
		"intel": [
			"人口：499,834\n主要出口：恐怖电影\n\n即使是至暗之夜，也挡不住原子正义的光芒！",
			"人口：417,549\n年均吸血鬼袭击次数：6\n\n当地特产'吐痰蝙蝠'能喷射麻痹毒液制服猎物。"
		]
	},
	6: {
		"name": "VODKAVANIA",
		"display_name": "Vodkavania（伏特加之国）",
		"length": 30000,
		"bg": "vodkavania",
		"enemy_color": Color.BLUE_VIOLET,
		"intel": [
			"人口：32,105,843\n主要出口：废墟\n\n这个饱受战火的国家在过去一个世纪中被入侵近50次。别被困住，原子坦克！",
			"人口：25,135,853\n主要产业：裹尸袋\n\n毫不意外，该地区的酗酒率高居世界之首。"
		]
	},
	7: {
		"name": "ANTAGONISTAN",
		"display_name": "Antagonistan（敌国斯坦）",
		"length": 30000,
		"bg": "antagonistan",
		"enemy_color": Color.SANDY_BROWN,
		"intel": [
			"人口：564,923\n主要出口：精美地毯\n\n这片荒漠之下隐藏着地下指挥所。注意温度！",
			"人口：521,425\n年降雨量：4厘米\n\n该地区的黑蝎子是世界上最毒的蛛形纲动物。上厕所时小心！"
		]
	},
	8: {
		"name": "KILLINGRAD",
		"display_name": "Killingrad（杀戮格勒）",
		"length": 30000,
		"bg": "killingrad",
		"enemy_color": Color.CRIMSON,
		"intel": [
			"人口：45,203,201\n主要出口：高科技设备\n\n这座大都会是敌人帝国的心脏。原子坦克，别在这时掉链子！",
			"人口：34,123,251\n始建于公元1350年\n\n虽然红星似乎在做最后的抵抗，但我们注意到该区域外有异常无线电信号..."
		]
	},
	9: {
		"name": "RED STAR HQ",
		"display_name": "Red Star HQ（红星总部）",
		"length": 30000,
		"bg": "red_star_hq",
		"enemy_color": Color.RED,
		"intel": [
			"人口：3,821,387\n\n凭借你的英勇、盟军的努力和几根橡胶水管，我们终于发现了红星秘密总部的位置！一劳永逸地结束这场战争吧！"
		]
	}
}

const CRAFT_DATA = {
	"PROPFIGHTER": { "name": "PROPFIGHTER", "desc": "R-44 Hominov 螺旋桨飞机", "arms": "无", "points": 50, "armor": 1, "speed": 1.0, "fire_rate": 0, "bullet_type": "none" },
	"SMALLJET": { "name": "SMALLJET", "desc": "RG-28 Bravski 喷气战斗机", "arms": "普通炸弹", "points": 100, "armor": 1, "speed": 1.5, "fire_rate": 0, "bullet_type": "dumb" },
	"BOMBER": { "name": "BOMBER", "desc": "T-83 Spetznak 轰炸机", "arms": "普通炸弹", "points": 250, "armor": 10, "speed": 0.8, "fire_rate": 80, "bullet_type": "dumb" },
	"JETFIGHTER": { "name": "JETFIGHTER", "desc": "MG-24 Nikzov 喷气战斗机", "arms": "激光制导炸弹", "points": 500, "armor": 6, "speed": 1.8, "fire_rate": 60, "bullet_type": "lgb" },
	"TRUCK": { "name": "TRUCK", "desc": "改装皮卡", "arms": "火箭推进榴弹", "points": 750, "armor": 40, "speed": 1.0, "fire_rate": 90, "bullet_type": "rpg" },
	"BIGBOMBER": { "name": "BIGBOMBER", "desc": "TS-31 Kriznek 地毯式轰炸机", "arms": "普通炸弹", "points": 750, "armor": 40, "speed": 0.6, "fire_rate": 60, "bullet_type": "dumb" },
	"SMALLCOPTER": { "name": "SMALLCOPTER", "desc": "KB-22 Czerk 轻型直升机", "arms": "能量炮", "points": 1000, "armor": 25, "speed": 1.2, "fire_rate": 30, "bullet_type": "bullet" },
	"MEDCOPTER": { "name": "MEDCOPTER", "desc": "KB-31 Grakin 突击直升机", "arms": "空对地导弹", "points": 1500, "armor": 80, "speed": 1.0, "fire_rate": 50, "bullet_type": "missile" },
	"BIGCOPTER": { "name": "BIGCOPTER", "desc": "KB-72 Mokum 突击直升机", "arms": "空对地导弹", "points": 2000, "armor": 180, "speed": 0.8, "fire_rate": 40, "bullet_type": "missile" },
	"DELTABOMBER": { "name": "DELTABOMBER", "desc": "TD-52 Vorskat 三角翼轰炸机", "arms": "碎片炸弹", "points": 1500, "armor": 30, "speed": 1.4, "fire_rate": 70, "bullet_type": "frag" },
	"DELTAJET": { "name": "DELTAJET", "desc": "TD-21 Shiznik 三角翼战斗机", "arms": "装甲炸弹", "points": 1500, "armor": 20, "speed": 1.8, "fire_rate": 65, "bullet_type": "armored" },
	"BIGMISSILE": { "name": "BIGMISSILE", "desc": "IM-35 Tachrok 弹道导弹", "arms": "", "points": 500, "armor": 10, "speed": 2.5, "fire_rate": 0, "bullet_type": "none" },
	"SUPERBOMBER": { "name": "SUPERBOMBER", "desc": "TA-21 Frinska 重型轰炸机", "arms": "装甲炸弹", "points": 2000, "armor": 90, "speed": 0.7, "fire_rate": 55, "bullet_type": "armored" },
	"FATBOMBER": { "name": "FATBOMBER", "desc": "TF-77 Havanski 原子轰炸机", "arms": "原子弹", "points": 3000, "armor": 300, "speed": 0.5, "fire_rate": 100, "bullet_type": "fatboy" },
	"BLIMP": { "name": "BLIMP", "desc": "H-51 Barskov 弹药飞艇", "arms": "普通炸弹", "points": 25000, "armor": 400, "speed": 0.3, "fire_rate": 40, "bullet_type": "dumb" },
	"SATELLITE": { "name": "SATELLITE", "desc": "CS-148 Romanov 攻击卫星", "arms": "激光", "points": 5000, "armor": 200, "speed": 1.5, "fire_rate": 40, "bullet_type": "laser" },
	"STRAFER": { "name": "STRAFER", "desc": "MG-17 Palinskat 对地攻击机", "arms": "能量炮", "points": 1500, "armor": 20, "speed": 2.5, "fire_rate": 20, "bullet_type": "bullet" },
	"ENEMYTANK": { "name": "ENEMYTANK", "desc": "T-63 Linstrad 坦克", "arms": "能量炮", "points": 7500, "armor": 150, "speed": 0.5, "fire_rate": 60, "bullet_type": "bullet" },
	"DOZER": { "name": "DOZER", "desc": "Shovak 推土机", "arms": "战争犁", "points": 8000, "armor": 400, "speed": 0.4, "fire_rate": 0, "bullet_type": "none" },
	"DEFLECTOR": { "name": "DEFLECTOR", "desc": "S-34 Reflex 战斗机", "arms": "偏转护盾/导弹", "points": 2000, "armor": 80, "speed": 1.6, "fire_rate": 45, "bullet_type": "missile" },
	"CRUISE": { "name": "CRUISE", "desc": "C-31 Fovraski 巡航导弹", "arms": "", "points": 500, "armor": 75, "speed": 3.0, "fire_rate": 0, "bullet_type": "none" }
}

const BOSS_DATA = {
	"Helicopter": {
		"name": "Helicopter",
		"display_name": "TWINBLADE - 双刃直升机",
		"Level1": { "armor": 300, "score": 10000, "turret_armor": 80, "turret_fire": 175, "launcher_armor": 100, "launcher_fire": 250, "missile_speed": 0.75 },
		"Level2": { "armor": 4000, "score": 80000, "turret_armor": 800, "turret_fire": 80, "launcher_armor": 1000, "launcher_fire": 150, "missile_speed": 1.0 }
	},
	"Battleship": {
		"name": "Battleship",
		"display_name": "BATTLESHIP - 战舰",
		"Level1": { "armor": 800, "score": 20000, "turret_armor": 200 },
		"Level2": { "armor": 3500, "score": 90000, "turret_armor": 1500 }
	},
	"Rainer": {
		"name": "Rainer",
		"display_name": "WAR BLIMP - 战争飞艇",
		"Level1": { "armor": 2700, "score": 30000, "fire": 80, "dish_down": 800, "dish_up": 400, "meteors": 15 },
		"Level2": { "armor": 9000, "score": 100000, "fire": 60, "dish_down": 800, "dish_up": 400, "meteors": 20 }
	},
	"Wrecker": {
		"name": "Wrecker",
		"display_name": "WAR WRECKER - 战争破坏者",
		"Level1": { "armor": 2500, "score": 40000, "longchain": false },
		"Level2": { "armor": 5500, "score": 110000, "longchain": true }
	},
	"Head": {
		"name": "Head",
		"display_name": "BUSTCZAR - 巨头像",
		"Level1": { "armor": 2800, "score": 60000, "speed": 3.0 },
		"Level2": { "armor": 5000, "score": 130000, "speed": 3.5 }
	},
	"Ape": {
		"name": "Ape",
		"display_name": "KOMMIE KONG - 共产金刚",
		"Level1": { "armor": 2500, "score": 50000, "throw": 0.04 },
		"Level2": { "armor": 6000, "score": 120000, "throw": 0.04 }
	},
	"Eye": {
		"name": "Eye",
		"display_name": "EYEBOT - 眼球机器人",
		"Level1": { "armor": 1500, "score": 50000, "fire": 60, "hand_armor": 300, "hand_fire": 20 },
		"Level2": { "armor": 2500, "score": 120000, "fire": 40, "hand_armor": 900, "hand_fire": 10 }
	},
	"Worm": {
		"name": "Worm",
		"display_name": "MECHWORM - 机械巨虫",
		"Level1": { "armor": 2000, "score": 50000, "fire": 40, "boulders": 8 },
		"Level2": { "armor": 4000, "score": 120000, "fire": 30, "boulders": 16 }
	},
	"Robot": {
		"name": "Robot",
		"display_name": "X-BOT - X机器人",
		"Level1": { "armor": 2200, "score": 70000, "fire": 300 },
		"Level2": { "armor": 4000, "score": 140000, "fire": 250 }
	},
	"Final": {
		"name": "Final",
		"display_name": "SECRET WEAPON - 终极秘密武器",
		"Level": { "armor": 15000, "score": 140000 }
	}
}

const WAVE_DATA = [
	[
		{ "length": 1000, "crafts": [{"id":"SMALLJET","qty":6},{"id":"PROPFIGHTER","qty":8}] },
		{ "length": 1000, "crafts": [{"id":"BOMBER","qty":2},{"id":"SMALLJET","qty":3},{"id":"PROPFIGHTER","qty":5}] }
	],
	[
		{ "length": 1100, "crafts": [{"id":"BOMBER","qty":4},{"id":"JETFIGHTER","qty":4},{"id":"PROPFIGHTER","qty":5}] },
		{ "length": 1100, "crafts": [{"id":"BOMBER","qty":5},{"id":"BIGBOMBER","qty":2},{"id":"PROPFIGHTER","qty":4}] },
		{ "length": 1100, "crafts": [{"id":"JETFIGHTER","qty":5},{"id":"SMALLJET","qty":7}] }
	],
	[
		{ "length": 1200, "crafts": [{"id":"BOMBER","qty":5},{"id":"TRUCK","qty":2},{"id":"PROPFIGHTER","qty":4}] },
		{ "length": 1200, "crafts": [{"id":"SMALLCOPTER","qty":4},{"id":"BIGBOMBER","qty":3}] },
		{ "length": 1200, "crafts": [{"id":"JETFIGHTER","qty":5},{"id":"BOMBER","qty":4},{"id":"BIGBOMBER","qty":3}] }
	],
	[
		{ "length": 1300, "crafts": [{"id":"DELTABOMBER","qty":5},{"id":"DELTAJET","qty":7}] },
		{ "length": 1300, "crafts": [{"id":"CRUISE","qty":4},{"id":"BIGMISSILE","qty":3},{"id":"SMALLJET","qty":7}] },
		{ "length": 1300, "crafts": [{"id":"SMALLCOPTER","qty":5},{"id":"MEDCOPTER","qty":3},{"id":"PROPFIGHTER","qty":4}] }
	],
	[
		{ "length": 1400, "crafts": [{"id":"SMALLCOPTER","qty":3},{"id":"MEDCOPTER","qty":2},{"id":"BIGCOPTER","qty":2}] },
		{ "length": 1400, "crafts": [{"id":"SUPERBOMBER","qty":4},{"id":"BIGBOMBER","qty":5}] },
		{ "length": 1400, "crafts": [{"id":"BLIMP","qty":4}] }
	],
	[
		{ "length": 1500, "crafts": [{"id":"FATBOMBER","qty":2},{"id":"DELTABOMBER","qty":5},{"id":"PROPFIGHTER","qty":4}] },
		{ "length": 1500, "crafts": [{"id":"STRAFER","qty":7},{"id":"BIGMISSILE","qty":3}] },
		{ "length": 1500, "crafts": [{"id":"DELTAJET","qty":14},{"id":"BIGBOMBER","qty":10}] }
	],
	[
		{ "length": 1600, "crafts": [{"id":"BIGCOPTER","qty":4},{"id":"ENEMYTANK","qty":3}] },
		{ "length": 1600, "crafts": [{"id":"SUPERBOMBER","qty":6},{"id":"DELTAJET","qty":10},{"id":"BIGMISSILE","qty":2}] },
		{ "length": 1600, "crafts": [{"id":"ENEMYTANK","qty":3},{"id":"CRUISE","qty":8}] }
	],
	[
		{ "length": 1700, "crafts": [{"id":"BLIMP","qty":4},{"id":"STRAFER","qty":8}] },
		{ "length": 1700, "crafts": [{"id":"BIGBOMBER","qty":16},{"id":"SUPERBOMBER","qty":8}] },
		{ "length": 1700, "crafts": [{"id":"FATBOMBER","qty":3},{"id":"CRUISE","qty":7},{"id":"DELTAJET","qty":10}] }
	],
	[
		{ "length": 1800, "crafts": [{"id":"SATELLITE","qty":4},{"id":"ENEMYTANK","qty":3}] },
		{ "length": 1800, "crafts": [{"id":"DOZER","qty":3},{"id":"SUPERBOMBER","qty":6},{"id":"BIGMISSILE","qty":3}] },
		{ "length": 1800, "crafts": [{"id":"CRUISE","qty":8},{"id":"BIGCOPTER","qty":5},{"id":"MEDCOPTER","qty":6}] },
		{ "length": 1800, "crafts": [{"id":"DEFLECTOR","qty":5},{"id":"BIGMISSILE","qty":3},{"id":"DELTABOMBER","qty":6}] },
		{ "length": 1800, "crafts": [{"id":"BLIMP","qty":5},{"id":"STRAFER","qty":10}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"SMALLCOPTER","qty":30}] },
		{ "length": 2000, "crafts": [{"id":"MEDCOPTER","qty":26}] },
		{ "length": 2000, "crafts": [{"id":"BIGCOPTER","qty":16}] },
		{ "length": 2000, "crafts": [{"id":"DELTABOMBER","qty":50}] },
		{ "length": 2000, "crafts": [{"id":"DELTAJET","qty":50}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":22}] },
		{ "length": 2000, "crafts": [{"id":"FATBOMBER","qty":7}] },
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":10}] },
		{ "length": 2000, "crafts": [{"id":"DEFLECTOR","qty":10}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"BIGBOMBER","qty":22},{"id":"SUPERBOMBER","qty":10}] },
		{ "length": 2000, "crafts": [{"id":"BOMBER","qty":40},{"id":"FATBOMBER","qty":5}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":10},{"id":"DELTABOMBER","qty":13},{"id":"BIGBOMBER","qty":11}] },
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":4},{"id":"BLIMP","qty":5},{"id":"BIGMISSILE","qty":3}] },
		{ "length": 2000, "crafts": [{"id":"ENEMYTANK","qty":4},{"id":"DOZER","qty":2},{"id":"BIGMISSILE","qty":3}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"DOZER","qty":4},{"id":"CRUISE","qty":12}] },
		{ "length": 2000, "crafts": [{"id":"TRUCK","qty":5},{"id":"SUPERBOMBER","qty":8},{"id":"STRAFER","qty":10},{"id":"ENEMYTANK","qty":4}] },
		{ "length": 2000, "crafts": [{"id":"DEFLECTOR","qty":6},{"id":"MEDCOPTER","qty":7},{"id":"BIGCOPTER","qty":5}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":8},{"id":"BIGBOMBER","qty":12},{"id":"DELTABOMBER","qty":10},{"id":"DELTAJET","qty":10}] },
		{ "length": 2000, "crafts": [{"id":"STRAFER","qty":16},{"id":"SATELLITE","qty":6}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"BLIMP","qty":4},{"id":"CRUISE","qty":9},{"id":"SUPERBOMBER","qty":7}] },
		{ "length": 2000, "crafts": [{"id":"SMALLCOPTER","qty":15},{"id":"MEDCOPTER","qty":10},{"id":"BIGCOPTER","qty":8}] },
		{ "length": 2000, "crafts": [{"id":"BIGCOPTER","qty":8},{"id":"ENEMYTANK","qty":6}] },
		{ "length": 2000, "crafts": [{"id":"DOZER","qty":3},{"id":"MEDCOPTER","qty":4},{"id":"SMALLCOPTER","qty":8}] },
		{ "length": 2000, "crafts": [{"id":"BIGCOPTER","qty":16},{"id":"BIGMISSILE","qty":4}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"CRUISE","qty":14},{"id":"SMALLCOPTER","qty":10},{"id":"BIGCOPTER","qty":6}] },
		{ "length": 2000, "crafts": [{"id":"DEFLECTOR","qty":10},{"id":"BLIMP","qty":4}] },
		{ "length": 2000, "crafts": [{"id":"DOZER","qty":3},{"id":"DELTAJET","qty":15},{"id":"DELTABOMBER","qty":10}] },
		{ "length": 2000, "crafts": [{"id":"ENEMYTANK","qty":4},{"id":"STRAFER","qty":10},{"id":"BIGMISSILE","qty":3}] },
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":5},{"id":"FATBOMBER","qty":4}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"STRAFER","qty":9},{"id":"SMALLCOPTER","qty":9},{"id":"DEFLECTOR","qty":5}] },
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":7},{"id":"CRUISE","qty":14}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":14},{"id":"BIGBOMBER","qty":15},{"id":"DELTABOMBER","qty":16}] },
		{ "length": 2000, "crafts": [{"id":"SMALLCOPTER","qty":10},{"id":"MEDCOPTER","qty":15},{"id":"BIGCOPTER","qty":10}] },
		{ "length": 2000, "crafts": [{"id":"STRAFER","qty":10},{"id":"ENEMYTANK","qty":5},{"id":"SUPERBOMBER","qty":10}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"BLIMP","qty":5},{"id":"FATBOMBER","qty":4}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":8},{"id":"BIGCOPTER","qty":8},{"id":"TRUCK","qty":5}] },
		{ "length": 2000, "crafts": [{"id":"BIGMISSILE","qty":3},{"id":"DELTAJET","qty":15},{"id":"MEDCOPTER","qty":10},{"id":"ENEMYTANK","qty":3}] },
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":5},{"id":"ENEMYTANK","qty":5},{"id":"BIGMISSILE","qty":4}] },
		{ "length": 2000, "crafts": [{"id":"CRUISE","qty":10},{"id":"DEFLECTOR","qty":8},{"id":"BIGCOPTER","qty":8}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"DOZER","qty":4},{"id":"BLIMP","qty":6}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":15},{"id":"STRAFER","qty":20}] },
		{ "length": 2000, "crafts": [{"id":"DELTABOMBER","qty":18},{"id":"BIGCOPTER","qty":10},{"id":"BIGMISSILE","qty":4}] },
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":5},{"id":"DEFLECTOR","qty":8},{"id":"DELTAJET","qty":10}] },
		{ "length": 2000, "crafts": [{"id":"SUPERBOMBER","qty":16},{"id":"FATBOMBER","qty":6}] }
	],
	[
		{ "length": 2000, "crafts": [{"id":"SATELLITE","qty":5},{"id":"ENEMYTANK","qty":5},{"id":"BIGMISSILE","qty":5}] },
		{ "length": 1000, "crafts": [{"id":"MEDCOPTER","qty":1},{"id":"BIGCOPTER","qty":1},{"id":"DELTABOMBER","qty":1},{"id":"DELTAJET","qty":1},{"id":"BIGMISSILE","qty":1},{"id":"SUPERBOMBER","qty":1},{"id":"SATELLITE","qty":1},{"id":"ENEMYTANK","qty":1}] },
		{ "length": 2000, "crafts": [{"id":"BIGMISSILE","qty":5},{"id":"SUPERBOMBER","qty":10},{"id":"STRAFER","qty":10},{"id":"BIGCOPTER","qty":5}] },
		{ "length": 2000, "crafts": [{"id":"DOZER","qty":3},{"id":"SATELLITE","qty":5},{"id":"CRUISE","qty":10}] }
	]
]

const BOSS_LEVEL_MAP = {
	0: null,
	1: null,
	2: null,
	3: "Helicopter",
	4: "Battleship",
	5: "Rainer",
	6: "Wrecker",
	7: "Head",
	8: "Ape",
	9: "Eye",
	10: "Worm",
	11: "Robot",
	12: "Helicopter",
	13: "Battleship",
	14: "Rainer",
	15: "Wrecker",
	16: "Head",
	17: "Ape",
	18: "Eye",
	19: "Final"
}

const SURVIVAL_WAVE_DATA = {
	0: [
		{ "length": 1500, "crafts": [{"id":"SMALLJET","qty":8},{"id":"PROPFIGHTER","qty":10}] },
		{ "length": 1500, "crafts": [{"id":"BOMBER","qty":4},{"id":"SMALLJET","qty":5}] },
		{ "length": 2000, "crafts": [{"id":"JETFIGHTER","qty":3},{"id":"BOMBER","qty":4},{"id":"PROPFIGHTER","qty":6}] }
	]
}

const UPGRADE_COSTS = [0, 500, 1500, 4000, 8000, 15000, 30000]
const UPGRADE_NAMES = {
	"cannon": "主炮",
	"speed": "射速",
	"armor": "装甲",
	"missile": "导弹",
	"laser": "激光",
	"megameter": "超级仪表",
	"megalaser": "超级激光"
}

const UPGRADE_DESCRIPTIONS = {
	"cannon": "提高主炮威力",
	"speed": "提高射击速度",
	"armor": "增加坦克装甲值",
	"missile": "解锁/升级追踪导弹",
	"laser": "解锁/升级激光武器",
	"megameter": "解锁超级仪表（核弹）",
	"megalaser": "解锁超级激光"
}
