extends "res://arena/long_file.gd"
## No camp rewind, shared campaign score or starting heirloom in this mode.
const Endless := preload("res://arena/endless_watch.gd")
const ENDLESS_SLOT := "user://bellwood-endless-v1.bin"


func _init(location := ENDLESS_SLOT) -> void:
	super(location)


func _fresh(difficulty := 1) -> Team:
	var team := Endless.new()
	team.difficulty = difficulty
	return team


func new_run(_lodge: Lodge = null, difficulty := 1) -> Team:
	var fresh := _fresh(difficulty) as Endless
	var data := _checkpoint()
	if not data.is_empty():
		fresh.records.assign(data.plan.records)
	elif FileAccess.file_exists(path) or FileAccess.file_exists(path + ".prev"):
		blocked = true
	return fresh


func _summary(plan: Dictionary) -> Dictionary:
	return {"records": plan.records.duplicate()}


func _valid_plan(plan: Dictionary) -> bool:
	var records = plan.get("records")
	if not records is Array or records.size() != 3:
		return false
	for value in records:
		if not value is int or value < 0:
			return false
	return not plan.has("camp") and _valid_state(plan) and (
		records[plan.get("difficulty", 1)] >= plan.wave - 1)


func _valid_route(p: Dictionary) -> bool:
	return p.get("endless") == 1 and not p.has("long_watch") and (
		p.region == Endless.Trail.region(p.wave))


func _valid_party(p: Dictionary) -> bool:
	var seats := {}
	for u in p.units:
		var seat = u.get("seat")
		if not seat is int or seat < 0 or seat >= mini(p.wave + 2, 7) or seats.has(seat):
			return false
		if not u.has("grade") or Team.Rules.family_of(u) != Endless.Trail.FAMILIES[seat]:
			return false
		seats[seat] = true
	return true
