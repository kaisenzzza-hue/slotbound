extends SceneTree
## Exercise the same seeded random stream used by play, plus explicit line fixtures.

const Team := preload("res://arena/company.gd")
const Fixture := preload("res://tests/formation_fixture.gd")
const Reel := preload("res://arena/recruitment.gd")
const EXPECTED := [
	[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6],
	[1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]
]
var failures := 0


func check(ok: bool, note: String) -> void:
	if not ok:
		failures += 1
		push_error(note)


func _initialize() -> void:
	_lines()
	_random_stream()
	_limits()
	_last_supply()
	_carry()
	print("Reel test failures = ", failures)
	quit(1 if failures else 0)


func _lines() -> void:
	for i in 8:
		var grid: Array[int] = [0, 1, 2, 3, 4, 0, 1, 2, 3]
		for cell in EXPECTED[i]:
			grid[cell] = 5
		check(Reel.matches(grid) == [i], "Only line %d" % i)
	var cross: Array[int] = [1, 2, 3, 2, 2, 2, 4, 2, 5]
	check(Reel.matches(cross) == [1, 4], "Crossing lines")
	var all: Array[int] = [2, 2, 2, 2, 2, 2, 2, 2, 2]
	check(Reel.matches(all).size() == 8, "All eight can match")


func _random_stream() -> void:
	var singles := {}
	var classes := {}
	var miss := false
	var multi := false
	for n in 700:
		var team := Team.new(n)
		var cash := team.supplies
		var start := team.units.duplicate(true)
		check(team.pull(), "Affordable pull")
		var grid := team.grid.duplicate()
		var earned := team.reserve.duplicate()
		var lines: Array[int] = []
		var units: Array[int] = []
		for symbol in grid:
			check(symbol >= 0 and symbol < 6, "Valid role")
			classes[symbol] = true
		for i in 8:
			var path: Array = EXPECTED[i]
			if grid[path[0]] == grid[path[1]] and grid[path[0]] == grid[path[2]]:
				lines.append(i)
				units.append(grid[path[0]])
		check(lines == team.lines and earned == units, "Seed %d line awards" % n)
		check(team.supplies == cash - 1, "Exactly one cost for %d matches" % lines.size())
		if lines.size() == 1:
			singles[lines[0]] = true
		elif lines.is_empty():
			miss = true
			check(team.reserve.is_empty() and team.units == start, "Miss gives no unit")
		else:
			multi = true
			check(not team.pull() and team.reserve == earned, "Protect waiting units")
		team.undo()
		check(team.supplies == cash and team.grid.is_empty() and team.reserve.is_empty(), "Undo")
		check(team.pull() and team.grid == grid and team.reserve == earned, "Replay same roll")
		if singles.size() == 8 and multi and miss and classes.size() == 6:
			print("All eight isolated lines, all classes, miss and multi by seed ", n)
			return
	check(false, "Insufficient seeded coverage")


func _limits() -> void:
	var team := Team.new(19)
	team.supplies = 0
	check(not team.pull() and team.grid.is_empty() and not team.can_undo(), "Insufficient")
	team.retire(1)
	team.retire(2)
	check(team.units.size() == 1 and team.start(), "Last active unit protected")
	check(not team.pull(), "Battle locks recruitment")
	var empty := Team.new(7)
	empty.units.clear()
	empty.supplies = 0
	check(not empty.start() and empty.units.size() == 1, "Emergency Ward")
	check(empty.start(), "Recovered team can fight")


func _last_supply() -> void:
	# This seed misses first, then rolls a Bell and a Bow together on Godot 4.8.
	var team := Team.new(1261)
	team.supplies = 1
	check(team.pull() and team.lines.is_empty() and team.supplies == 0, "Last supply miss")
	var last := team.grid.duplicate()
	var stream := team.reel.rng.state
	check(not team.pull() and team.grid == last and team.reel.rng.state == stream, "No debt")
	check(team.start(), "Can still start after missing")
	team.battle.advance(91)
	check(team.advance() and team.supplies == 2, "Starters can recover after a miss")
	check(team.pull() and team.reserve == [5, 0] and team.supplies == 1, "Resupply")
	team.undo()
	check(team.grid == last and team.supplies == 2 and team.reserve.is_empty(), "Prior grid")
	check(team.pull() and team.reserve == [5, 0], "No reroll on undo")
	check(not team.place(2, Vector2(334, 167)), "Cannot select an unearned class")
	check(not team.place(0, team.get_unit(1).pos) and team.reserve == [5, 0], "Blocked drop")
	team.units.clear()
	check(not team.start() and team.units.is_empty(), "Reserve first, no bonus Ward")
	check(team.place(5, Vector2(334, 167)) and team.start(), "Use reserve on empty field")


func _carry() -> void:
	var team := Team.new(0)
	for n in 200:
		team = Fixture.ward_and_bow(n)
		team.pull()
		if team.reserve.size() >= 2:
			break
	check(team.reserve.size() >= 2, "Multiple summons")
	if team.reserve.size() < 2:
		return
	var saved := team.reserve.duplicate()
	team.undo()
	team.reserve.assign([5, 3])
	for point in [Vector2(348, 181), Vector2(286, 168)]:
		check(team.place(team.reserve[0], point), "Prepare nearly full team")
	check(team.pull() and team.reserve == saved, "Multiple with one space")
	check(not team.place(saved[0], Vector2.ZERO) and team.reserve == saved, "Bad spot")
	var cash := team.supplies
	check(team.place(saved[0], Vector2(249, 242)), "Use last slot")
	check(team.supplies == cash and team.units.size() == 5, "Placement is free")
	check(not team.place(saved[1], Vector2(333, 246)), "Over capacity")
	team.undo()
	check(team.reserve == saved and team.units.size() == 4, "Undo restores token")
	team.place(saved[0], Vector2(249, 242))
	var waiting := team.reserve.duplicate()
	check(team.start() and not team.can_undo(), "Commit plan")
	team.battle.advance(91)
	check(team.advance() and team.reserve == waiting, "Carry overflow through wave")
	team.combine(5, 2, Team.ABSORB)
	check(team.place(waiting[0], Vector2(249, 242)), "Redeem after absorption")
	team.reserve.clear()
	var before := team.supplies
	var prior := team.grid.duplicate()
	check(not team.pull() and team.supplies == before and team.grid == prior, "No full pull")
