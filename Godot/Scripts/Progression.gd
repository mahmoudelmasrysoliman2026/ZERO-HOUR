extends Node
class_name ZeroHourProgression

const SAVE_PATH := "user://zero_hour_progress.cfg"
var level := 1
var experience := 0
var gender := "male"

func _ready() -> void:
	load_progress()

func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	experience += amount
	while experience >= xp_to_next_level():
		experience -= xp_to_next_level()
		level += 1
	save_progress()

func xp_to_next_level() -> int:
	return 100 + (level - 1) * 50

func tier_for_level() -> String:
	if level >= 20: return "Legendary"
	if level >= 12: return "Epic"
	if level >= 7: return "Rare"
	if level >= 3: return "Uncommon"
	return "Starter"

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "level", level)
	cfg.set_value("player", "experience", experience)
	cfg.set_value("player", "gender", gender)
	cfg.save(SAVE_PATH)

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		level = max(1, int(cfg.get_value("player", "level", 1)))
		experience = max(0, int(cfg.get_value("player", "experience", 0)))
		gender = str(cfg.get_value("player", "gender", "male"))
