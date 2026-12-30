extends RefCounted
## One dedicated stream per run. UI animation never consumes gameplay randomness.

const Roster := preload("res://game/unit_roster.gd")
const Rules := preload("res://arena/rules.gd")
const OPEN := [1, 2, 3, 4, 5, 7, 9, 3]
const COST := 1
const LINES := [
	[0, 1, 2], [3, 4, 5], [6, 7, 8],
	[0, 3, 6], [1, 4, 7], [2, 5, 8],
	[0, 4, 8], [2, 4, 6]
]
var rng := RandomNumberGenerator.new()


func _init(run_seed := -1) -> void:
	if run_seed < 0:
		rng.randomize()
	else:
		rng.seed = run_seed


func roll(grade := 0) -> Array[int]:
	# Pick three distinct classes, then sample each cell independently with replacement.
	var pool := range(Roster.MAIN_CLASSES)
	var trio: Array[int] = []
	if grade == Roster.SPECIAL:
		trio.append(Roster.column(6, grade))
		grade = 0
	while trio.size() < 3:
		var role: int = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		trio.append(Roster.column(role, grade))
	var cells: Array[int] = []
	for i in 9:
		cells.append(trio[rng.randi_range(0, 2)])
	return cells


static func matches(cells: Array[int]) -> Array[int]:
	var hits: Array[int] = []
	if cells.size() != 9:
		return hits
	for i in LINES.size():
		var path: Array = LINES[i]
		var symbol := cells[path[0]]
		if symbol == cells[path[1]] and symbol == cells[path[2]]:
			hits.append(i)
	return hits


static func recruit(family: int, id: int, point: Vector2) -> Dictionary:
	return {
		"id": id, "role": Rules.class_of(family), "grade": Rules.grade_of(family),
		"form": Roster.Form.BASE, "rank": 1, "pos": point, "seal": -1, "level": 0,
		"seals": {}, "tithe": 0, "paid": false
	}
