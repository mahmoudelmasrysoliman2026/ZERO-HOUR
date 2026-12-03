extends Node
class_name ZeroHourProgression

const SAVE_PATH := "user://zero_hour_progress.cfg"
const VALID_GENDERS := ["male", "female"]

var level: int = 1
var experience: int = 0
var gender: String = "male"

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
	if level >= 20:
		return "Legendary"
	if level >= 12:
		return "Epic"
	if level >= 7:
		return "Rare"
	if level >= 3:
		return "Uncommon"
	return "Starter"

func set_gender(value: String) -> void:
	if VALID_GENDERS.has(value):
		gender = value
		save_progress()

func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "level", level)
	config.set_value("player", "experience", experience)
	config.set_value("player", "gender", gender)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("ZERO HOUR: could not save player progression (error %d)." % error)

func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	level = maxi(1, int(config.get_value("player", "level", 1)))
	experience = maxi(0, int(config.get_value("player", "experience", 0)))
	gender = str(config.get_value("player", "gender", "male"))
	if not VALID_GENDERS.has(gender):
		gender = "male"
	while experience >= xp_to_next_level():
		experience -= xp_to_next_level()
		level += 1
