extends Node

const SAVE_PATH: String = "user://save_progress.json"

const FIGHTERS: Array[Dictionary] = [
	{"id": "p1", "name": "AZURE",   "title": "Storm Striker",   "rig_base": 1, "accent": Color(0.22, 0.86, 1.0, 1.0),  "super_name": "STORM BREAKER",  "atk_stat": 80, "spd_stat": 85, "hp_stat": 80},
	{"id": "p2", "name": "CRIMSON", "title": "Flame Brawler",   "rig_base": 2, "accent": Color(1.0, 0.36, 0.16, 1.0),  "super_name": "INFERNO SLAM",   "atk_stat": 86, "spd_stat": 75, "hp_stat": 84},
	{"id": "p3", "name": "VERDANT", "title": "Gale Assassin",   "rig_base": 1, "accent": Color(0.24, 0.96, 0.56, 1.0), "super_name": "JADE CYCLONE",   "atk_stat": 78, "spd_stat": 96, "hp_stat": 76},
	{"id": "p4", "name": "VOLT",    "title": "Thunder Monk",    "rig_base": 1, "accent": Color(1.0, 0.88, 0.20, 1.0),  "super_name": "THUNDER SPEAR",  "atk_stat": 88, "spd_stat": 90, "hp_stat": 80},
	{"id": "p5", "name": "VIOLET",  "title": "Shadow Phantom",  "rig_base": 2, "accent": Color(0.88, 0.32, 1.0, 1.0),  "super_name": "VOID SHATTER",   "atk_stat": 84, "spd_stat": 95, "hp_stat": 78},
	{"id": "p6", "name": "GLACIER", "title": "Frost Sovereign", "rig_base": 1, "accent": Color(0.62, 0.92, 1.0, 1.0),  "super_name": "ZERO TEMPEST",   "atk_stat": 86, "spd_stat": 82, "hp_stat": 92},
	{"id": "p7", "name": "TITAN",   "title": "Iron Berserker",  "rig_base": 2, "accent": Color(1.0, 0.62, 0.20, 1.0),  "super_name": "METEOR BOMB",    "atk_stat": 98, "spd_stat": 70, "hp_stat": 98},
	{"id": "p8", "name": "SOLARIS", "title": "Sun Champion",    "rig_base": 1, "accent": Color(1.0, 0.92, 0.50, 1.0),  "super_name": "SOLAR NOVA",     "atk_stat": 94, "spd_stat": 92, "hp_stat": 90},
	{"id": "p9", "name": "ECLIPSE", "title": "Void Emperor",    "rig_base": 2, "accent": Color(1.0, 0.22, 0.42, 1.0),  "super_name": "FINAL ECLIPSE",  "atk_stat": 100, "spd_stat": 96, "hp_stat": 100},
]

# 8 challenging yet FAIR levels across 6 distinct auto-switching arenas (capped Super dmg prevents one-shots!)
const LEVELS: Array[Dictionary] = [
	{
		"level": 1, "enemy_id": "p2", "stage_key": "courtyard", "stage_name": "Sunset Courtyard", "stars": 1,
		"enemy_hp": 135, "enemy_dmg_mult": 0.90, "enemy_speed": 365.0,
		"cd_min": 0.78, "cd_max": 1.18, "max_combo": 3, "retreat": 0.30, "jump_ch": 0.28, "block_ch": 0.14,
		"can_super": true, "super_chance": 0.32, "charge_mult": 0.85, "enemy_super_dmg": 18,
		"weather": "embers", "ember_color": Color(1.0, 0.85, 0.42, 0.72),
	},
	{
		"level": 2, "enemy_id": "p3", "stage_key": "jade", "stage_name": "Jade Bamboo Temple", "stars": 2,
		"enemy_hp": 165, "enemy_dmg_mult": 1.00, "enemy_speed": 410.0,
		"cd_min": 0.62, "cd_max": 0.96, "max_combo": 3, "retreat": 0.34, "jump_ch": 0.36, "block_ch": 0.22,
		"can_super": true, "super_chance": 0.42, "charge_mult": 0.95, "enemy_super_dmg": 21,
		"weather": "leaves", "ember_color": Color(0.42, 1.0, 0.68, 0.78),
	},
	{
		"level": 3, "enemy_id": "p4", "stage_key": "neon", "stage_name": "Violet Neon Storm", "stars": 3,
		"enemy_hp": 195, "enemy_dmg_mult": 1.08, "enemy_speed": 432.0,
		"cd_min": 0.50, "cd_max": 0.82, "max_combo": 4, "retreat": 0.28, "jump_ch": 0.40, "block_ch": 0.26,
		"can_super": true, "super_chance": 0.52, "charge_mult": 1.05, "enemy_super_dmg": 24,
		"weather": "rain", "ember_color": Color(0.85, 0.48, 1.0, 0.80),
	},
	{
		"level": 4, "enemy_id": "p5", "stage_key": "neon", "stage_name": "Neon Shadow Arena", "stars": 3,
		"enemy_hp": 225, "enemy_dmg_mult": 1.16, "enemy_speed": 448.0,
		"cd_min": 0.42, "cd_max": 0.70, "max_combo": 4, "retreat": 0.36, "jump_ch": 0.44, "block_ch": 0.30,
		"can_super": true, "super_chance": 0.60, "charge_mult": 1.12, "enemy_super_dmg": 27,
		"weather": "rain", "ember_color": Color(1.0, 0.36, 0.92, 0.82),
	},
	{
		"level": 5, "enemy_id": "p6", "stage_key": "glacier", "stage_name": "Glacier Zenith", "stars": 4,
		"enemy_hp": 255, "enemy_dmg_mult": 1.24, "enemy_speed": 440.0,
		"cd_min": 0.34, "cd_max": 0.58, "max_combo": 4, "retreat": 0.26, "jump_ch": 0.36, "block_ch": 0.35,
		"can_super": true, "super_chance": 0.68, "charge_mult": 1.20, "enemy_super_dmg": 30,
		"weather": "snow", "ember_color": Color(0.75, 0.96, 1.0, 0.88),
	},
	{
		"level": 6, "enemy_id": "p7", "stage_key": "volcano", "stage_name": "Molten Caldera", "stars": 4,
		"enemy_hp": 285, "enemy_dmg_mult": 1.32, "enemy_speed": 438.0,
		"cd_min": 0.28, "cd_max": 0.50, "max_combo": 4, "retreat": 0.18, "jump_ch": 0.30, "block_ch": 0.40,
		"can_super": true, "super_chance": 0.74, "charge_mult": 1.26, "enemy_super_dmg": 33,
		"weather": "ash", "ember_color": Color(1.0, 0.52, 0.14, 0.88),
	},
	{
		"level": 7, "enemy_id": "p8", "stage_key": "courtyard", "stage_name": "Solar Throne", "stars": 5,
		"enemy_hp": 310, "enemy_dmg_mult": 1.40, "enemy_speed": 468.0,
		"cd_min": 0.23, "cd_max": 0.42, "max_combo": 4, "retreat": 0.22, "jump_ch": 0.42, "block_ch": 0.44,
		"can_super": true, "super_chance": 0.80, "charge_mult": 1.32, "enemy_super_dmg": 36,
		"weather": "embers", "ember_color": Color(1.0, 0.94, 0.45, 0.90),
	},
	{
		"level": 8, "enemy_id": "p9", "stage_key": "eclipse", "stage_name": "Eclipse Boss Throne", "stars": 5,
		"enemy_hp": 345, "enemy_dmg_mult": 1.50, "enemy_speed": 485.0,
		"cd_min": 0.20, "cd_max": 0.35, "max_combo": 4, "retreat": 0.16, "jump_ch": 0.45, "block_ch": 0.48,
		"can_super": true, "super_chance": 0.84, "charge_mult": 1.38, "enemy_super_dmg": 40,
		"weather": "void", "ember_color": Color(1.0, 0.22, 0.42, 0.92),
	},
]

const POWER_UPS: Array[Dictionary] = [
	{"id": "atk",       "name": "STRIKE SURGE",  "badge": "+25% DMG",    "desc": "Boosts punches, kicks & WWE slams",   "color": Color(1.0, 0.46, 0.16, 1.0)},
	{"id": "hp",        "name": "VITAL CORE",    "badge": "+35 MAX HP",  "desc": "Raises max HP & restores full life",  "color": Color(0.26, 0.96, 0.56, 1.0)},
	{"id": "super",     "name": "OVERDRIVE",     "badge": "+32% PWR",    "desc": "Stronger Super & faster recharge",    "color": Color(1.0, 0.86, 0.22, 1.0)},
	{"id": "speed",     "name": "FLASH STEP",    "badge": "+16% SPD",    "desc": "Faster dashes, jumps & footwork",     "color": Color(0.28, 0.90, 1.0, 1.0)},
	{"id": "lifesteal", "name": "SOUL SIPHON",   "badge": "18% HEAL",    "desc": "Heals HP from every landed strike",   "color": Color(0.90, 0.36, 1.0, 1.0)},
	{"id": "crit",      "name": "THUNDER EDGE",  "badge": "+22% CRIT",   "desc": "Chance for massive 2x gold hits",     "color": Color(1.0, 0.94, 0.42, 1.0)},
]

var current_level: int = 1
var unlocked_level: int = 1
var selected_hero_id: String = "p1"
var hero_atk_mult: float = 1.0
var hero_bonus_hp: int = 0
var hero_super_mult: float = 1.0
var hero_charge_mult: float = 1.0
var hero_speed_mult: float = 1.0
var hero_lifesteal: float = 0.0
var hero_crit_chance: float = 0.0
var power_count: int = 0


func _ready() -> void:
	load_progress()


func get_fighter(fighter_id: String) -> Dictionary:
	for f in FIGHTERS:
		if str(f["id"]) == fighter_id:
			return f
	return FIGHTERS[0]


func get_level(lvl: int) -> Dictionary:
	var idx: int = clampi(lvl - 1, 0, LEVELS.size() - 1)
	return LEVELS[idx]


func apply_power_up(power_id: String) -> void:
	match power_id:
		"atk":
			hero_atk_mult += 0.25
		"hp":
			hero_bonus_hp += 35
		"super":
			hero_super_mult += 0.32
			hero_charge_mult += 0.32
		"speed":
			hero_speed_mult += 0.16
		"lifesteal":
			hero_lifesteal = minf(hero_lifesteal + 0.18, 0.54)
		"crit":
			hero_crit_chance = minf(hero_crit_chance + 0.22, 0.66)
	power_count += 1
	save_progress()


func unlock_next_level(cleared_level: int) -> void:
	if cleared_level >= unlocked_level and unlocked_level < LEVELS.size():
		unlocked_level = cleared_level + 1
	save_progress()


func reset_hero_powers() -> void:
	hero_atk_mult = 1.0
	hero_bonus_hp = 0
	hero_super_mult = 1.0
	hero_charge_mult = 1.0
	hero_speed_mult = 1.0
	hero_lifesteal = 0.0
	hero_crit_chance = 0.0
	power_count = 0
	save_progress()


func pick_three_power_ups() -> Array[Dictionary]:
	var pool: Array[Dictionary] = POWER_UPS.duplicate()
	pool.shuffle()
	var out: Array[Dictionary] = []
	for i in range(3):
		out.append(pool[i])
	return out


func get_power_summary() -> String:
	var atk_pct: int = int(round((hero_atk_mult - 1.0) * 100.0))
	var sup_pct: int = int(round((hero_super_mult - 1.0) * 100.0))
	var spd_pct: int = int(round((hero_speed_mult - 1.0) * 100.0))
	var ls_pct: int = int(round(hero_lifesteal * 100.0))
	var cr_pct: int = int(round(hero_crit_chance * 100.0))
	var parts: Array[String] = []
	if atk_pct > 0: parts.append("+%d%% ATK" % atk_pct)
	if hero_bonus_hp > 0: parts.append("+%d HP" % hero_bonus_hp)
	if sup_pct > 0: parts.append("+%d%% PWR" % sup_pct)
	if spd_pct > 0: parts.append("+%d%% SPD" % spd_pct)
	if ls_pct > 0: parts.append("%d%% SIPHON" % ls_pct)
	if cr_pct > 0: parts.append("%d%% CRIT" % cr_pct)
	if parts.is_empty():
		return "BASE HERO  •  Win matches to unlock upgrades!"
	return "  •  ".join(parts)


func save_progress() -> void:
	var data: Dictionary = {
		"unlocked_level": unlocked_level,
		"selected_hero_id": selected_hero_id,
		"hero_atk_mult": hero_atk_mult,
		"hero_bonus_hp": hero_bonus_hp,
		"hero_super_mult": hero_super_mult,
		"hero_charge_mult": hero_charge_mult,
		"hero_speed_mult": hero_speed_mult,
		"hero_lifesteal": hero_lifesteal,
		"hero_crit_chance": hero_crit_chance,
		"power_count": power_count,
	}
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not parsed is Dictionary:
		return
	var d: Dictionary = parsed as Dictionary
	unlocked_level = clampi(int(d.get("unlocked_level", 1)), 1, LEVELS.size())
	selected_hero_id = str(d.get("selected_hero_id", "p1"))
	hero_atk_mult = float(d.get("hero_atk_mult", 1.0))
	hero_bonus_hp = int(d.get("hero_bonus_hp", 0))
	hero_super_mult = float(d.get("hero_super_mult", 1.0))
	hero_charge_mult = float(d.get("hero_charge_mult", 1.0))
	hero_speed_mult = float(d.get("hero_speed_mult", 1.0))
	hero_lifesteal = float(d.get("hero_lifesteal", 0.0))
	hero_crit_chance = float(d.get("hero_crit_chance", 0.0))
	power_count = int(d.get("power_count", 0))
