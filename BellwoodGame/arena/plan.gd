extends "res://arena/inventory.gd"
## Run state owns the roster, resources and planning history. Combat gets a snapshot.

const Recruitment := preload("res://arena/recruitment.gd")
const Book := preload("res://game/wave_book.gd")
const FORM := Rules.FORM
const ABSORB := -1
# A lone Ward can clear the first wave from the lower flank.
const START_POSITION := Vector2(488, 254)
const Cores := preload("res://arena/core_catalog.gd")
const Fate := preload("res://arena/fate.gd")
const Traits := preload("res://arena/traits.gd")

const MAX_HEARTS := 5
const GUESTS := 2

var trait_bank := {}
var fate := Fate.new()
var sockets: Array[int] = [-1, -1]
var replaced := false
var nudged := false
var can_shift := false
var discount := false
var rebate_used := false

var hearts := MAX_HEARTS
# Command is derived from the Lodge, outside the undoable run snapshot.
var command := 5
var difficulty := 1
var wave := 1
var region := 0
var reel_grade := 0
var supplies := 4
var reel: Recruitment
var grid: Array[int] = []
var lines: Array[int] = []
var reserve: Array[int] = []
var revision := 0
var notice := ""
# Number of fresh companions at the end of the roster. Presentation only.
var arrivals := 0
var _next := 1
var _history: Array[Dictionary] = []


func _init(run_seed := -1) -> void:
	reel = Recruitment.new(run_seed)
	market = Market.new(run_seed)
	_deploy(Rules.Role.WARD, START_POSITION)
	notice = "WARD READY / DRAG TO MOVE"


func _deploy(role: int, point: Vector2) -> void:
	var unit := Recruitment.recruit(role, _next, point)
	unit.gear = []
	units.append(unit)
	_next += 1


func capacity() -> int:
	return 5 + floori((wave - 1) / 4.0)


func field_limit() -> int:
	return maxi(command, capacity()) if last_wave() == Book.LAST else capacity()


func fate_spaces() -> int:
	return maxi(0, field_limit() + GUESTS - units.size()) if last_wave() == Book.LAST else 0


func can_recover() -> bool:
	return last_wave() == Book.LAST and battle != null and battle.outcome == Battle.LOSS and (
		hearts > 1 and boss_in() != 0)


func recover() -> bool:
	if not can_recover():
		return false
	# Combat is a temporary copy. Discard it without settling any rewards or charges.
	hearts -= 1
	revision += 1
	battle = null
	notice = "TEAM RESTORED / %d HEART%s / RETRY WAVE %02d" % [
		hearts, "" if hearts == 1 else "S", wave]
	return true


func boss_in(number := 0) -> int:
	return posmod(-(number if number else wave), 4)


func has_wave(number: int) -> bool:
	# A zero limit denotes the open-ended watch.
	return number > 0 and (last_wave() == 0 or number <= last_wave())


func last_wave() -> int:
	return Book.LAST


func orders(zone: int) -> Array[Dictionary]:
	return Battle.Map.schedule(zone, wave, legacy_fight())


func legacy_fight() -> bool:
	return battle != null and battle.edition == Battle.Balance.LEGACY


func toggle_lock(id: int) -> bool:
	var unit := get_unit(id)
	if battle or unit.is_empty():
		return false
	_remember()
	unit.locked = not unit.get("locked", false)
	notice = "UNIT PROTECTED" if unit.locked else "UNIT UNLOCKED"
	return true


func learn(id: int, slot: int, badge: int, index: int) -> bool:
	var unit := get_unit(id)
	if battle or Traits.reason(unit, slot, badge, index) != "":
		return false
	_remember()
	Traits.bind(unit, slot, badge, index)
	notice = "LEARNED " + Traits.CATALOG[badge - 1].name
	return true


func choose_region(index: int) -> bool:
	if battle or index not in range(6) or index == region:
		return false
	_remember()
	region = index
	notice = Battle.Map.NAMES[region] + " / WAVE %d" % wave
	return true


func select_grade(grade: int) -> bool:
	if battle or grade not in range(8) or wave < Recruitment.OPEN[grade] or grade == reel_grade:
		return false
	_remember()
	reel_grade = grade
	notice = "NEXT PULL / " + Rules.Roster.GRADES[grade]
	return true


func at(point: Vector2, except := -1) -> int:
	var best := -1
	var distance := 19.0
	for unit in units:
		var d := point.distance_to(unit.pos)
		if unit.id != except and d < distance:
			distance = d
			best = unit.id
	return best


func room(point: Vector2, except := -1) -> bool:
	if not Rules.DEPLOY.grow(0.1).has_point(point):
		return false
	for unit in units:
		if unit.id != except and point.distance_to(unit.pos) < Rules.SPACING:
			return false
	return true


func snapshot() -> Dictionary:
	return {
		"hearts": hearts, "difficulty": difficulty, "trait_bank": trait_bank.duplicate(),
		"region": region,
		"reel_grade": reel_grade,
		"fate": fate.snapshot(),
		"sockets": sockets.duplicate(), "replaced": replaced, "nudged": nudged,
		"can_shift": can_shift, "discount": discount, "rebate_used": rebate_used,
		"wave": wave, "market": market.snapshot(), "levels": levels.duplicate(),
		"units": units.duplicate(true), "supplies": supplies, "next": _next,
		"grid": grid.duplicate(), "lines": lines.duplicate(), "reserve": reserve.duplicate(),
		"stream": reel.rng.state, "marks": marks, "pouch": pouch.duplicate()
	}


func _remember() -> void:
	arrivals = 0
	revision += 1
	_history.append(snapshot())


func can_undo() -> bool:
	return battle == null and not _history.is_empty()


func undo() -> void:
	if not can_undo():
		return
	restore(_history.pop_back())
	notice = "LAST CHANGE UNDONE"


func restore(state: Dictionary) -> void:
	arrivals = 0
	revision += 1
	hearts = state.get("hearts", MAX_HEARTS)
	difficulty = state.get("difficulty", 1)
	trait_bank = state.get("trait_bank", {}).duplicate()
	region = state.get("region", -1)
	fate.restore(state.get("fate", {}))
	sockets.assign(state.get("sockets", [-1, -1]))
	replaced = state.get("replaced", false)
	nudged = state.get("nudged", false)
	can_shift = state.get("can_shift", false)
	discount = state.get("discount", false)
	rebate_used = state.get("rebate_used", false)
	wave = state.wave
	reel_grade = state.get("reel_grade", 0)
	levels.assign(state.levels)
	market.restore(state.market)
	units.assign(state.units)
	for unit in units:
		unit.grade = unit.get("grade", 0)
		unit.seals = Rules.inherited(unit)
		unit.tithe = unit.get("tithe", 0)
		unit.paid = unit.get("paid", false)
	_next = state.next
	supplies = state.supplies
	marks = state.marks
	pouch.assign(state.pouch)
	grid.assign(state.grid)
	lines.assign(state.lines)
	reserve.assign(state.reserve)
	reel.rng.state = state.stream
