extends "res://arena/run_file.gd"
## Separate save namespace. Never read or migrate the original twelve-wave slot.
const Campaign := preload("res://arena/long_watch.gd")
const SLOT := "user://bellwood-long-watch-v1.bin"


func _init(location := SLOT) -> void:
	super(location)


func _fresh(difficulty := 1) -> Team:
	var team := Campaign.new()
	team.difficulty = difficulty
	team.opening_plan.difficulty = difficulty
	return team


func _valid_plan(plan: Dictionary) -> bool:
	var camp = plan.get("camp")
	return camp is Dictionary and _valid_state(plan) and _valid_state(camp) and (
		camp.wave == plan.wave and not camp.has("camp") and
		camp.get("difficulty", 1) == plan.get("difficulty", 1))


func _valid_route(p: Dictionary) -> bool:
	return p.get("long_watch") == 1 and p.wave <= Campaign.Route.LAST and (
		p.region == Campaign.Route.region(p.wave))


func _valid_state(p: Dictionary) -> bool:
	if not _valid_level(p):
		return false
	for key in ["next", "marks", "wave", "region", "lessons"]:
		if not p.get(key) is int or p[key] < 0:
			return false
	if p.wave < 1 or p.lessons >= p.wave or not _valid_route(p):
		return false
	if not p.get("units") is Array or p.units.size() not in range(1, 8) or not (
			p.get("pouch") is Array and p.pouch.size() <= Kit.POUCH and p.get("levels") is Dictionary):
		return false
	return _valid_market(p.get("market")) and _valid_slots(p.get("sockets"), p.wave) and (
		p.get("replaced") is bool and Team.Traits.valid_bank(p.get("trait_bank"))
		and _valid_items(p) and _valid_party(p))


func _valid_party(p: Dictionary) -> bool:
	var seats := {}
	for u in p.units:
		var seat = u.get("seat")
		if not seat is int or seat not in range(7) or seats.has(seat):
			return false
		if Campaign.JOINS[seat] > p.wave or Campaign.ROLES[seat] != u.role or u.get("grade") != 0:
			return false
		seats[seat] = true
	return true
