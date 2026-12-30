extends RefCounted
## One run. Positions 0..8 are row-major, 9..11 are the bench.
## Mutations validate first. Only accepted edits change the undo history.

signal formation_confirmed(deployment: Dictionary)

enum Result { OK, LOCKED, INVALID, OCCUPIED, NO_SUPPLIES, EMPTY, NO_HISTORY }

const Roster := preload("res://game/unit_roster.gd")
const Wave := preload("res://game/wave.gd")
const Book := preload("res://game/wave_book.gd")
const ROADS := ["NORTH", "MIDDLE", "SOUTH"]
const POSTS := ["WEST", "CENTER", "EAST"]
const POST_TILES := [3, 6, 9]
const GATE := Book.GATE_TILE
const FIELD_SIZE := 9
const SIZE := 12
const START_SUPPLIES := 6
const START_MARKS := 3
const START_HEARTS := 10
const COST := 2

var supplies := START_SUPPLIES
var marks := START_MARKS
var wave_number := 1
var wave: Wave
var hearts: int:
	get:
		return wave.hearts if wave != null else _hearts
var locked := false
var _hearts := START_HEARTS
var _next_id := 1
var _slots: Array[Dictionary] = []
var _history: Array[Dictionary] = []


func _init() -> void:
	reset()


func reset() -> void:
	_slots.clear()
	for i in SIZE:
		_slots.append({})
	_history.clear()
	supplies = START_SUPPLIES
	marks = START_MARKS
	_hearts = START_HEARTS
	wave_number = 1
	wave = null
	_next_id = 1
	locked = false


static func profile(role: int, form := 0) -> Dictionary:
	return Roster.family(role, 0)[form]


static func location(index: int) -> String:
	if index >= FIELD_SIZE:
		return "BENCH %d" % (index - FIELD_SIZE + 1)
	return "%s / %s" % [ROADS[floori(index / 3.0)], POSTS[index % 3]]


static func reach_tiles(role: int, index: int, form := 0) -> Vector2i:
	if index < 0 or index >= FIELD_SIZE or role < 0 or role >= Roster.MAIN_CLASSES:
		return Vector2i(-1, -1)
	var tile: int = POST_TILES[index % 3]
	var reach: int = profile(role, form).reach
	return Vector2i(maxi(0, tile - reach), mini(GATE, tile + reach))


func unit_at(index: int) -> Dictionary:
	if index < 0 or index >= SIZE:
		return {}
	return _slots[index].duplicate()


func road_count(road: int) -> int:
	var count := 0
	for col in 3:
		if not _slots[road * 3 + col].is_empty():
			count += 1
	return count


func bench_count() -> int:
	var count := 0
	for i in range(FIELD_SIZE, SIZE):
		if not _slots[i].is_empty():
			count += 1
	return count


func open_roads() -> PackedStringArray:
	var exposed := PackedStringArray()
	for road in ROADS.size():
		if road_count(road) == 0:
			exposed.append(ROADS[road])
	return exposed


func _remember() -> void:
	# Unit records are replaced or moved, never mutated in place.
	_history.append({"slots": _slots.duplicate(), "supplies": supplies, "next_id": _next_id})


func recruit(role: int, dest: int) -> Result:
	if locked:
		return Result.LOCKED
	if role < 0 or role >= Roster.MAIN_CLASSES or dest < 0 or dest >= SIZE:
		return Result.INVALID
	if not _slots[dest].is_empty():
		return Result.OCCUPIED
	if supplies < COST:
		return Result.NO_SUPPLIES
	_remember()
	_slots[dest] = {
		"id": _next_id, "role": role, "grade": 0, "rank": 1, "form": Roster.Form.BASE, "paid": COST,
	}
	_next_id += 1
	supplies -= COST
	return Result.OK


## A direct purchase uses origin -1 and specifies the class on the recruit card.
## It needs no spare post, and the purchase and promotion share one undo step.
func can_merge(origin: int, dest: int, hire := -1) -> bool:
	if locked or dest < 0 or dest >= SIZE or origin == dest:
		return false
	var kept := _slots[dest]
	if kept.is_empty() or kept.rank >= 3:
		return false
	if origin == -1:
		return hire == kept.role and kept.grade == 0 and kept.rank == 1 and supplies >= COST
	if hire != -1 or origin < 0 or origin >= SIZE:
		return false
	var donor := _slots[origin]
	return not donor.is_empty() and donor.role == kept.role and donor.grade == kept.grade \
		and donor.rank == kept.rank


func merge(origin: int, dest: int, form: int, hire := -1) -> Result:
	if locked:
		return Result.LOCKED
	if not can_merge(origin, dest, hire):
		return Result.INVALID
	var kept := unit_at(dest)
	if kept.rank == 1:
		if form not in [Roster.Form.A2, Roster.Form.B2]:
			return Result.INVALID
	elif form != kept.form + 1:
		return Result.INVALID
	_remember()
	kept.rank += 1
	kept.form = form
	if origin == -1:
		supplies -= COST
		kept.paid += COST
	else:
		kept.paid += _slots[origin].paid
		_slots[origin] = {}
	_slots[dest] = kept
	return Result.OK


func relocate(origin: int, dest: int) -> Result:
	if locked:
		return Result.LOCKED
	if origin < 0 or dest < 0 or origin >= SIZE or dest >= SIZE or origin == dest:
		return Result.INVALID
	if _slots[origin].is_empty():
		return Result.EMPTY
	_remember()
	var held := _slots[origin]
	_slots[origin] = _slots[dest]
	_slots[dest] = held
	return Result.OK


func retire(index: int) -> Result:
	if locked:
		return Result.LOCKED
	if index < 0 or index >= SIZE:
		return Result.INVALID
	if _slots[index].is_empty():
		return Result.EMPTY
	_remember()
	supplies += int(_slots[index].paid)
	_slots[index] = {}
	return Result.OK


func can_undo() -> bool:
	return not locked and not _history.is_empty()


func undo() -> Result:
	if locked:
		return Result.LOCKED
	if _history.is_empty():
		return Result.NO_HISTORY
	var prior: Dictionary = _history.pop_back()
	_slots.assign(prior.slots)
	supplies = prior.supplies
	_next_id = prior.next_id
	return Result.OK


func deployment() -> Dictionary:
	# No mutable references to the planner survive the handoff.
	var active: Array[Dictionary] = []
	var bench: Array[Dictionary] = []
	for i in SIZE:
		var unit := unit_at(i)
		if unit.is_empty():
			continue
		unit["slot"] = i
		if i < FIELD_SIZE:
			unit["road"] = floori(i / 3.0)
			unit["tile"] = POST_TILES[i % 3]
			active.append(unit)
		else:
			bench.append(unit)
	return {
		"wave": wave_number, "hearts": hearts, "marks": marks, "supplies": supplies,
		"active": active, "bench": bench, "open_roads": open_roads(),
	}


func confirm() -> Result:
	if locked:
		return Result.LOCKED
	locked = true
	formation_confirmed.emit(deployment())
	return Result.OK


func reopen() -> void:
	if wave == null:
		locked = false


func start_wave() -> bool:
	if not locked or wave != null or hearts <= 0:
		return false
	wave = Wave.new(deployment())
	_history.clear()
	return true


func next_wave() -> bool:
	if wave == null or wave.state != Wave.State.CLEARED or wave_number >= Book.LAST:
		return false
	var payout := Book.reward(wave_number)
	_hearts = wave.hearts
	supplies += payout.x
	marks += payout.y
	wave_number += 1
	wave = null
	locked = false
	return true
