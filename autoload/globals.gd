extends Node

var selected_character: int = 0
var high_score: int = 0

var character_data := [
	{"name": "Warrior",  "hp": 150.0, "speed": 180.0, "damage": 25.0, "fire_rate": 0.40, "color": Color(0.27, 0.51, 0.71, 1.0)},
	{"name": "Ranger",   "hp": 100.0, "speed": 250.0, "damage": 30.0, "fire_rate": 0.25, "color": Color(0.24, 0.70, 0.44, 1.0)},
	{"name": "Tank",     "hp": 250.0, "speed": 120.0, "damage": 20.0, "fire_rate": 0.50, "color": Color(0.47, 0.53, 0.60, 1.0)},
	{"name": "Assassin", "hp": 80.0,  "speed": 320.0, "damage": 28.0, "fire_rate": 0.18, "color": Color(0.68, 0.15, 0.78, 1.0)},
	{"name": "Mage",     "hp": 100.0, "speed": 200.0, "damage": 45.0, "fire_rate": 0.35, "color": Color(0.50, 0.20, 0.90, 1.0)},
]
