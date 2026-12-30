extends SceneTree
## Independent thresholds and atlas IDs. Uses disposable files, both checkpoint types and combat.
const Lodge := preload("res://arena/lodge.gd")
const File := preload("res://arena/run_file.gd")
const LongFile := preload("res://arena/long_file.gd")
const Preview := preload("res://tests/preview_data.gd")
const Battle := preload("res://arena/battle.gd")
const Team := preload("res://arena/company.gd")
const STEPS := [1,2,4,6,8,10,12,16,20,24,30,40,50,60,72]
const PICKS := [15,4,6,9,26,34,8,36,14,42,28,44,60,62,46]
var failures := 0
var cases := 0
var prefix := "user://test-lodge-%d-" % Time.get_ticks_usec()


func check(ok: bool, why: String) -> void:
	if not ok:
		push_error(why)
		failures += 1


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_ladder()
	_shelf()
	_recovery()
	for long_mode in [false, true]:
		_resume(long_mode)
		_results(long_mode)
		_trades(long_mode)
	print("Lodge / 73 scores / 15 heirlooms / ", cases, " openings / failures = ", failures)
	quit(1 if failures else 0)


func _ladder() -> void:
	var book := Lodge.new(prefix + "ladder")
	var csv := Preview.new()
	check(book.total() == 0 and book.chosen == -1 and not book.blocked, "New profile")
	check(not book.select(15) and not book.select(99), "Locked and unknown")
	for score in 73:
		book.record(60, mini(score, 60))
		book.record(12, maxi(0, score - 60))
		check(book.total() == score and not book.dirty, "Record %d" % score)
		if score in [0, 12, 30, 72]:
			check(book.title() == {0:"RECRUIT", 12:"WARDEN", 30:"CAPTAIN", 72:"EVERGREEN"}[score],
				"Rank at %d" % score)
		var unlocked := 0
		for j in PICKS.size():
			var id: int = PICKS[j]
			var open: bool = STEPS[j] <= score
			check(book.available(id) == open, "Boundary %d at %d" % [id, score])
			if not open:
				continue
			unlocked += 1
			var lv := mini(csv.count(id), 1 + int(score >= 12) + int(score >= 30))
			check(book.level(id) == lv, "Correct tier %d at %d" % [id, score])
			if score not in [STEPS[j], 12, 30, 72]:
				continue
			check(book.select(id) and Lodge.new(book.path).chosen == id, "Persist %d" % id)
			_opening(File.new(prefix + "fresh"), book, id, lv)
			_opening(LongFile.new(prefix + "other"), book, id, lv)
		check(book.count_open() == unlocked, "Unlock count %d" % score)
		book.record(60, 0)
		check(book.total() == score, "Monotonic records")
	check(book.select(-1) and Lodge.new(book.path).chosen == -1, "Remove selection")
	check(not book.select(999) and not book.select(-2), "Reject unknown even at maximum")
	check(File.new(prefix + "blank").new_run(book).levels.is_empty(), "Opt out")


func _shelf() -> void:
	var team := Team.new(771)
	var offers := team.market.offers.duplicate()
	var index := offers.find(15)
	check(index >= 0, "Known opening stock includes glove")
	offers[index] = team.market.bag.back()
	check(team.equip_heirloom(15, 2) and offers == team.market.offers, "Replace only owned card")
	check(team.market.bag.size() == 57 and 15 not in team.market.bag, "Next card consumed once")
	check(not team.equip_heirloom(4, 1), "Cannot equip two free items")
	check(team.trade("sell", 15) and team.marks == 4, "Ordinary sale proceeds")
	team.undo()
	check(team.owner(15) == 1 and team.level(15) == 2, "Undo restores starter tier")


func _opening(slot: File, book: Lodge, id: int, lv: int) -> void:
	var team := slot.new_run(book)
	check(team.owner(id) == 1 and team.level(id) == lv, "Grant starter %d" % id)
	check(team.units.size() == 1 and team.marks == 3 and not team.can_undo(), "Original Ward")
	check(id not in team.market.offers and team.market.offers.size() == 5, "Five other offers")
	check(slot._valid_plan(team.snapshot()), "Valid checkpoint after issuance")
	check(team.start(), "Start with %d" % id)
	var b := team.battle
	var a := b.allies[0]
	check(a.wears(id) and a.amount(id) == Preview.new().magnitude(id, lv), "Live gear %d" % id)
	b.advance(0.1)
	if id == 15:
		var t := b.enemies[0]
		var factor: float = [1.07, 1.10, 1.13][lv - 1]
		check(is_equal_approx(Battle.FX.primary(b, a, t), a.primary_damage(t) * factor),
			"Glove damage tier %d" % lv)
	b.advance(91)
	check(b.outcome == Battle.WIN, "Complete opening with %d" % id)
	cases += 1


func _slot(long_mode: bool, tag: String) -> File:
	var path := prefix + tag + str(long_mode)
	return LongFile.new(path) if long_mode else File.new(path)


func _resume(long_mode: bool) -> void:
	var slot := _slot(long_mode, "older")
	var old := slot.resume_run()
	check(old.start(), "Old fight starts")
	old.battle.advance(3.0)
	check(slot.save(old, true), "Pre-profile checkpoint")
	var book := Lodge.new(prefix + "upgrade" + str(long_mode))
	book.record(12, 4)
	book.select(15)
	var resumed := slot.resume_run(book)
	check(resumed.snapshot() == old.snapshot() and resumed.battle.tick == old.battle.tick,
		"No retroactive gear or altered clock")
	check(resumed.battle.paused and resumed.levels.is_empty(), "Resume frozen")
	var current := slot.new_run(book)
	check(current.level(15) == 1 and current.start(), "New start")
	current.battle.advance(2)
	check(slot.save(current, true), "Save equipped combat")
	book.record(60, 60)
	book.select(62)
	var copy := slot.resume_run(book)
	check(copy.battle.allies[0].wears(15) and copy.level(15) == 1 and copy.owner(62) < 0,
		"No retroactive selection or level")
	check(slot.new_run(book).owner(62) == 1, "Changes apply on next start")


func _results(long_mode: bool) -> void:
	var slot := _slot(long_mode, "results")
	var book := Lodge.new(prefix + "resultbook" + str(long_mode))
	var run := slot.resume_run(book)
	book.sync(run)
	check(book.total() == 0 and run.start(), "No preparation credit")
	book.sync(run)
	check(book.total() == 0, "No active battle credit")
	run.battle.advance(91)
	book.sync(run)
	book.sync(run)
	check(book.total() == 1 and run.advance(), "First victory once")
	check(slot.save(run, true), "Save wave 2")
	var partial := Lodge.new(prefix + "prior" + str(long_mode))
	partial.sync(slot.resume_run())
	check(partial.total() == 1, "Infer progress before installation")
	run.start()
	for a in run.battle.allies:
		a.hp = 0
	run.battle.advance(0.2)
	book.sync(run)
	check(book.total() == 1 and run.battle.outcome == Battle.LOSS, "Loss grants nothing")
	var last := slot.new_run(book)
	last.wave = last.last_wave()
	last.start()
	last.battle.outcome = Battle.WIN
	book.sync(last)
	book.sync(slot.new_run(book))
	check(Lodge.new(book.path).total() == last.wave, "Final clear without advancing")


func _trades(long_mode: bool) -> void:
	var slot := _slot(long_mode, "trade")
	var book := Lodge.new(prefix + "sales" + str(long_mode))
	book.record(60, 1)
	book.select(15)
	var team := slot.resume_run(book)
	var start := team.snapshot()
	check(team.trade("upgrade", 15) and team.level(15) == 2, "Can upgrade starter")
	team.undo()
	check(team.snapshot() == start, "Undo keeps heirloom")
	check(team.trade("remove", 15) and team.trade("sell", 15), "Bank and sell")
	check(slot.save(team, true) and slot.resume_run(book).owner(15) < 0, "No grant on reload")
	check(not team.equip_heirloom(15, 1), "No mid-run grants")
	if long_mode:
		team.start()
		team.battle.allies[0].hp = 0
		team.battle.advance(1)
		check(team.retry(true) and team.snapshot() == start, "Regroup restores starter")
	check(slot.new_run(book).owner(15) == 1, "Sale cannot remove permanent choice")


func _write(path: String, value: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_var(value)
	f.close()


func _recovery() -> void:
	var name := prefix + "recovery"
	var book := Lodge.new(name)
	book.record(12, 13)
	book.record(60, -1)
	book.record(9, 9)
	check(book.total() == 0, "Bad records ignored")
	book.record(12, 2)
	book.select(15)
	book.select(4)
	_write(name + ".tmp", {})
	check(Lodge.new(name).chosen == 4, "Incomplete write ignored")
	_write(name, {"format": 2})
	check(Lodge.new(name).blocked, "Do not downgrade newer files")
	_write(name, {"format": 1, "classic": 2, "long_watch": 0, "chosen": 62})
	var recovered := Lodge.new(name)
	check(recovered.chosen == 15 and recovered.recovered, "Invalid choice falls back")
	check(recovered.select(4) and Lodge.new(name).chosen == 4, "Repair on next write")
	_write(name, {"format": 1, "classic": 12, "long_watch": 61, "chosen": -1})
	_write(name + ".prev", {"format": 1, "classic": 1, "long_watch": 1, "chosen": 999})
	var broken := Lodge.new(name)
	broken.record(60, 5)
	check(broken.blocked and not broken.select(-1), "Preserve unreadable profile")
	check(FileAccess.open(name, FileAccess.READ).get_var().long_watch == 61, "Untouched")
	var rotated := prefix + "rotate"
	var previous := {"format": 1, "classic": 4, "long_watch": 8, "chosen": 15}
	_write(rotated + ".prev", previous)
	_write(rotated + ".tmp", {"format": 1, "classic": 4, "long_watch": 9, "chosen": 4})
	check(Lodge.new(rotated).chosen == 15, "Rotation interrupted before promotion")
	var denied := Lodge.new(prefix + "absent/profile")
	denied.record(12, 1)
	check(denied.dirty and not denied.select(15) and denied.chosen == -1, "Unsaved warning")
	denied.path = prefix + "repaired"
	check(denied.flush() and Lodge.new(denied.path).total() == 1, "Retry failed write")
