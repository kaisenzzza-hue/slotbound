extends SceneTree
## Read the unmodified Preview CSV as an independent record of fixed profiles.
const Team := preload("res://arena/company.gd")
const Fixture := preload("res://tests/formation_fixture.gd")
const Catalog := preload("res://arena/core_catalog.gd")
const Save := preload("res://arena/run_file.gd")
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	_records()
	_unlock()
	_nudge()
	_credit()
	_checkpoint()
	print("Core catalog 48 / progression, nudge, credit and replay failures = ", failures)
	quit(1 if failures else 0)


func _records() -> void:
	var file := FileAccess.open("res://tests/fixtures/preview_cores.csv", FileAccess.READ)
	file.get_csv_line()
	var grades := [0, 0, 0, 0]
	var families := [0, 0, 0]
	check(Catalog.CATALOG.size() == 48 and Catalog.FIELD.size() == 48, "Catalog length")
	for id in 48:
		var r := file.get_csv_line()
		var c: Dictionary = Catalog.CATALOG[id]
		var tag := "Core %02d " % (id + 1)
		check(int(r[0]) == id + 1 and c.name == r[1].to_upper(), tag + "identity")
		check(Catalog.FAMILIES[c.family] == r[2].to_upper(), tag + "family")
		check(Catalog.GRADES[c.grade] == r[3].to_upper(), tag + "rarity")
		check(c.stat == r[4].to_upper() and c.trigger == r[5].to_upper(), tag + "stat / trigger")
		check(" ".join(c.effect) == r[6].to_upper() and c.target == r[9], tag + "source rule")
		check(int(r[10]) == id % 8 * 24 and int(r[11]) == (id >> 3) * 24
			and r[12] == "24" and r[13] == "24", tag + "atlas")
		grades[c.grade] += 1
		families[c.family] += 1
		var t := Team.new(46)
		t.wave = 3
		check(t.choose_core(0, id) and t.marks == 3, tag + "free and reachable")
		check(t.start() and not t.choose_core(0, 2), tag + "commit")
		t.battle.advance(91)
		check(t.battle.outcome != 0 and t.battle.tick < 2700, tag + "wave resolves")
	check(grades == [16, 16, 11, 5] and families == [16, 16, 16], "Distributions")


func _unlock() -> void:
	var t := Team.new(42)
	check(not t.choose_core(0, 0) and not t.can_undo(), "Locked")
	t.wave = 3
	check(not t.choose_core(0, 48) and not t.choose_core(-1, 0), "Invalid")
	check(t.choose_core(0, 0) and not t.choose_core(1, 3), "First only")
	t.wave = 7
	check(not t.choose_core(1, 0) and not t.choose_core(1, 1), "Duplicate and family")
	check(t.choose_core(1, 3) and not t.choose_core(0, 7), "No early swap")
	t.wave = 11
	check(not t.choose_core(1, 2) and t.choose_core(1, 47), "Swap respects family")
	check(not t.choose_core(0, 6) and not t.choose_core(1, 3), "One swap only")
	t.undo()
	check(t.sockets == [0, 3] and not t.replaced, "Undo swap")
	check(t.choose_core(0, 20), "Can change within same socket family")
	check(t.move(1, Vector2(413, 189)), "Move freely across thresholds")
	check(Catalog.column(Vector2(329, 185)) == 0 and Catalog.column(Vector2(330, 185)) == 1,
		"No snapping across x boundary")
	check(Catalog.row(Vector2(329, 184)) == 0 and Catalog.row(Vector2(329, 185)) == 1,
		"No snapping across y boundary")


func _nudge() -> void:
	var t := Team.new(1261)
	check(not t.nudge(0) and t.pull(), "Need a pull before a nudge")
	var old := t.snapshot()
	for col in 3:
		var expected: Array = old.grid.duplicate()
		for row in 3:
			expected[3 * row + col] = old.grid[3 * ((row + 2) % 3) + col]
		check(t.nudge(col) and t.grid == expected, "Rotate column %d" % col)
		check(not t.nudge(0) and t.supplies == 3 and t.reel.rng.state == old.stream,
			"No second shift, charge or draw")
		t.undo()
		check(t.snapshot() == old, "Undo exact nudge")
	check(not t.nudge(3), "No invalid column")
	# Column 1 down creates rows AAA and BBB in the same operation.
	t.grid.assign([1, 0, 0, 2, 1, 1, 0, 2, 2])
	check(t.nudge(0) and t.reserve == [0, 1, 2], "All three new lines paid")
	check(not t.nudge(2) and not t.pull(), "Preserve all rewards")
	t.start()
	t.battle.advance(91)
	check(t.advance() and not t.can_shift and not t.nudged, "Old board cannot be re-paid")
	check(t.reserve == [0, 1, 2], "Nudge reserve persists")
	t = Team.new(1261)
	t.pull()
	t.pull()
	check(not t.nudge(1) and t.reserve == [5, 0], "Matching pulls cannot be shifted")


func _credit() -> void:
	var t := Team.new(1261)
	t.wave = 3
	t.supplies = 1
	t.choose_core(0, 47)
	t.pull()
	check(not t.discount and not t.pull(), "No six classes, no free pull")
	t.undo()
	t.undo()
	t.choose_core(0, 43)
	t.pull()
	check(t.discount and t.price() == 0 and t.supplies == 0, "Qualifying first paid miss")
	t.nudge(1)
	check(t.discount and t.pull() and t.reserve == [5, 0] and t.supplies == 0,
		"Free pull valid with zero supplies after a nudge")
	t.undo()
	check(t.discount and t.rebate_used and t.nudged, "Undo restores credit")
	t.reel.rng.seed = 1261
	check(t.pull() and t.lines.is_empty() and not t.discount and not t.pull(),
		"Free miss cannot chain")
	t.supplies = 1
	t.reel.rng.seed = 1261
	check(t.pull() and not t.discount and not t.can_shift, "Once per wave")
	t.start()
	t.battle.outcome = Team.Battle.WIN
	t.advance()
	check(not t.rebate_used and not t.discount and not t.nudged, "Reset per wave")


func _checkpoint() -> void:
	var loc := "user://cores-%d.bin" % Time.get_ticks_usec()
	var save := Save.new(loc)
	var t := Fixture.ward_and_bow(1261)
	t.wave = 11
	t.choose_core(0, 43)
	t.choose_core(1, 34)
	t.choose_core(0, 0)
	t.pull()
	t.nudge(1)
	check(save.save(t), "Save planning")
	var copy := Save.new(loc).resume_run()
	check(t.snapshot() == copy.snapshot() and copy.can_undo(), "Reload whole plan")
	copy.undo()
	check(copy.can_shift and copy.discount, "Reload undo")
	check(t.start() and not t.ring(2), "No empty group activation")
	t.battle.advance(0.7)
	check(t.ring(0) and not t.ring(0), "Manual ring once")
	t.battle.advance(1.3)
	t.battle.speed = 2
	check(save.save(t), "Save in battle")
	copy = Save.new(loc).resume_run()
	check(copy.battle.paused and copy.battle.speed == 2 and copy.battle.cores.start == 21,
		"Resume paused at exact ring")
	check(copy.battle.tick == t.battle.tick and copy.battle.cores.group == 0, "Replay tick")
	copy.battle.paused = false
	for b in [t.battle, copy.battle]:
		b.advance(90)
	check(t.battle.tick == copy.battle.tick and t.battle.outcome == copy.battle.outcome,
		"Replay same result")
	for i in t.battle.allies.size():
		check(t.battle.allies[i].damage == copy.battle.allies[i].damage, "Replay damage")
	var state := t.snapshot()
	state.sockets = [0, 1]
	check(not save._valid_plan(state), "Reject duplicate families")
	for key in ["sockets", "replaced", "nudged", "can_shift", "discount", "rebate_used"]:
		state.erase(key)
	check(save._valid_plan(state), "Old v1 accepted")
	var old := {"format": 1, "plan": state, "undo": [], "tick": -1, "speed": 1}
	check(save._commit(old), "Store old shape")
	copy = Save.new(loc).resume_run()
	check(copy.wave == 11 and copy.sockets == [-1, -1] and not copy.discount,
		"Legacy plan keeps progress")
	for suffix in ["", ".prev"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(loc + suffix))
