extends "res://arena/save_pair.gd"
## A shared discovery file. Never store actors, award resources or modify a run.
enum { FORMS, FOES, ITEMS, CORES, STONES, IMPRINTS, TRAITS, HONORS }
const Team := preload("res://arena/company.gd")
const Lodge := preload("res://arena/lodge.gd")
const Honors := preload("res://arena/honors.gd")
const SLOT := "user://bellwood-journal-v1.bin"
const FORMAT := 1
const LIMITS := [215, 77, 63, 48, 15, 31, 31]
const KEYS := ["forms", "foes", "items", "cores", "stones", "imprints", "traits"]
var seen := [{}, {}, {}, {}, {}, {}, {}]
var largest := 0
var dirty := false
var recovered := false
var _retry := 0
var _last_team := 0
var _revision := -1
var _entered := -1


func _init(location := SLOT) -> void:
	super(location)
	var data := _read(path)
	if data.is_empty() and not blocked:
		data = _read(path + ".prev")
		recovered = not data.is_empty()
	if data.is_empty():
		blocked = FileAccess.file_exists(path) or FileAccess.file_exists(path + ".prev")
	else:
		seen = data.seen
		largest = data.largest


func _read(location: String) -> Dictionary:
	var f := FileAccess.open(location, FileAccess.READ)
	if not f or f.get_length() < 8 or f.get_length() > 65536:
		return {}
	var data = f.get_var(false)
	if not data is Dictionary or not data.get("format") is int:
		return {}
	if data.format > FORMAT:
		blocked = true
	if data.format != FORMAT or not data.get("seen") is Array or data.seen.size() != LIMITS.size():
		return {}
	if not data.get("largest") is int or data.largest not in range(11):
		return {}
	for kind in LIMITS.size():
		if not _valid_page(kind, data.seen[kind]):
			return {}
	return data


func _valid_page(kind: int, page: Variant) -> bool:
	if not page is Dictionary:
		return false
	for id in page:
		if not id is int or id < 0 or id >= LIMITS[kind] or not page[id] is int:
			return false
		var limit := 1
		if kind == ITEMS:
			limit = Team.Kit.maximum(id)
		elif kind == IMPRINTS:
			limit = 5
		elif kind == TRAITS:
			limit = Team.Traits.CATALOG[id].values.size()
		if page[id] < 1 or page[id] > limit:
			return false
	return true


func _note(kind: int, id: int, level := 1) -> void:
	if id >= 0 and level > seen[kind].get(id, 0):
		seen[kind][id] = level
		dirty = true


func observe(team: Team, force := false) -> void:
	if blocked:
		return
	var fight := team.battle
	var species := fight.entered.size() if fight else 0
	if force or team.get_instance_id() != _last_team or team.revision != _revision:
		_last_team = team.get_instance_id()
		_revision = team.revision
		_entered = -1
		_roster(team)
	if fight and species != _entered:
		_entered = species
		for kind in fight.entered:
			_note(FOES, kind)
		if fight.allies.size() > largest:
			largest = fight.allies.size()
			dirty = true
	if dirty and (force or Time.get_ticks_msec() >= _retry):
		dirty = not _commit({"format": FORMAT, "seen": seen, "largest": largest})
		if dirty:
			_retry = Time.get_ticks_msec() + 5000
		else:
			recovered = false


func _roster(team: Team) -> void:
	for unit in team.units:
		_note(FORMS, Team.Rules.family_of(unit) * 5 + unit.form)
		var seals := Team.Rules.inherited(unit)
		for id in seals:
			_note(IMPRINTS, id, seals[id])
		for pair in unit.get("traits", {}).values():
			_note(TRAITS, pair[0] - 1, pair[1] + 1)
	for id in team.levels:
		_note(ITEMS, id, team.levels[id])
	for id in team.sockets:
		_note(CORES, id)
	for id in team.fate.awards:
		_note(STONES, id)


func count() -> int:
	var total := 0
	for page in seen:
		total += page.size()
	return total


func honors(hall: Lodge) -> Array[Dictionary]:
	var scores := {"classic": hall.classic, "long": hall.long_watch, "party": largest,
		"bosses": 0, "masters": 0}
	for i in KEYS.size():
		scores[KEYS[i]] = seen[i].size()
	var regions := {}
	for id in seen[FOES]:
		var foe := Team.Book.profile(id)
		regions[foe.region] = true
		scores.bosses += int(foe.boss)
	scores.regions = regions.size()
	for id in seen[FORMS]:
		scores.masters += int(id % 5 in [2, 4])
	return Honors.records(scores)
