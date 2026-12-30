extends "res://arena/save_pair.gd"
## High-water records are sufficient. Replays, rollback and retries cannot multiply awards.
const Team := preload("res://arena/company.gd")
const I := Team.Kit.Id
const SLOT := "user://bellwood-lodge-v1.bin"
const FORMAT := 1
const THRESHOLDS := [1, 2, 4, 6, 8, 10, 12, 16, 20, 24, 30, 40, 50, 60, 72]
const ITEMS := [
	I.BARK_GLOVE, I.FIELD_NOTES, I.STONE_FILE, I.SIGNAL_FLAG, I.LONE_ACORN,
	I.SKIPPING_FLINT, I.SHORT_FUSE, I.CREST_PENNANT, I.DAWN_LENS, I.STAG_VISOR,
	I.OWL_TOTEM, I.KIN_CHAIN, I.BOG_SCEPTER, I.WAYSTAR, I.ELK_SADDLE
]
const TITLES := {
	0: "RECRUIT", 1: "SCOUT", 4: "RANGER", 12: "WARDEN", 20: "SENTINEL",
	30: "CAPTAIN", 40: "MARSHAL", 50: "CHAMPION", 60: "LIGHTKEEPER", 72: "EVERGREEN"
}
var classic := 0
var long_watch := 0
var chosen := -1
var recovered := false
var dirty := false
var unlocked := -1


func _init(location := SLOT) -> void:
	super(location)
	var data := _read(path)
	if data.is_empty() and not blocked:
		data = _read(path + ".prev")
		recovered = not data.is_empty()
	if data.is_empty():
		blocked = FileAccess.file_exists(path) or FileAccess.file_exists(path + ".prev")
		return
	classic = data.classic
	long_watch = data.long_watch
	chosen = data.chosen


func _read(location: String) -> Dictionary:
	var file := FileAccess.open(location, FileAccess.READ)
	if not file or file.get_length() < 8 or file.get_length() > 2048:
		return {}
	var data = file.get_var(false)
	if not data is Dictionary or data.get("format") != FORMAT:
		if data is Dictionary and data.get("format") is int and data.format > FORMAT:
			blocked = true
		return {}
	for key in ["classic", "long_watch", "chosen"]:
		if not data.get(key) is int:
			return {}
	if data.classic not in range(13) or data.long_watch not in range(61):
		return {}
	if data.chosen != -1 and not _eligible(data.chosen, data.classic + data.long_watch):
		return {}
	return data


func total() -> int:
	return classic + long_watch


func command_limit() -> int:
	return 5 + int(total() >= 4) + int(total() >= 8) + int(total() >= 12)


func title() -> String:
	var result: String = TITLES[0]
	for n in TITLES:
		if total() >= n:
			result = TITLES[n]
	return result


func count_open() -> int:
	return THRESHOLDS.filter(func(n): return total() >= n).size()


func _eligible(id: int, score: int) -> bool:
	var i := ITEMS.find(id)
	return i >= 0 and score >= THRESHOLDS[i] and Team.Kit.valid(id)


func available(id: int) -> bool:
	return not blocked and _eligible(id, total())


func level(id: int) -> int:
	if id not in ITEMS:
		return 0
	return mini(Team.Kit.maximum(id), 1 + int(total() >= 12) + int(total() >= 30))


func sync(team: Team) -> void:
	var won := team.battle != null and team.battle.outcome == Team.Battle.WIN
	record(team.last_wave(), team.wave - 1 + int(won))


func record(length: int, cleared: int) -> void:
	if blocked or length not in [12, 60] or cleared < 0 or cleared > length:
		return
	var before := total()
	var open := count_open()
	if length == 12:
		classic = maxi(classic, cleared)
	else:
		long_watch = maxi(long_watch, cleared)
	if before == total():
		return
	unlocked = ITEMS[count_open() - 1] if count_open() > open else -1
	dirty = true
	flush()


func select(id: int) -> bool:
	if blocked or (id != -1 and not available(id)):
		return false
	var prior := chosen
	chosen = id
	dirty = true
	if flush():
		return true
	chosen = prior
	return false


func flush() -> bool:
	if blocked:
		return false
	if not dirty:
		return true
	var data := {"format": FORMAT, "classic": classic, "long_watch": long_watch,
		"chosen": chosen}
	dirty = not _commit(data)
	if not dirty:
		recovered = false
	return not dirty
