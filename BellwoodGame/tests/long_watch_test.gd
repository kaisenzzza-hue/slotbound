extends SceneTree
## Sweep a continuous campaign through the same training and wave commands as the UI.
const Run := preload("res://arena/long_watch.gd")
const File := preload("res://arena/long_file.gd")
const B := Run.Battle
const ROUTE := Run.Route
const CHIEFS := [9,10,11,25,26,27,36,37,38,49,50,51,62,63,64,75,76,77]
var failures := 0


func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_orders()
	_actions()
	_recover()
	for difficulty in 3:
		_campaign(difficulty)
	print("Long Watch / failures = ", failures)
	quit(1 if failures else 0)


func _orders() -> void:
	var seen := {}
	var bosses := []
	var packs := {}
	for n in range(1, 61):
		var orders := ROUTE.schedule(n)
		var last := 0
		var ids := []
		var count := 0
		for entry in orders:
			var p := B.Book.profile(entry.kind)
			check(p.region == floori((n - 1) / 10.0), "Wrong region %d" % n)
			check(entry.second >= last and entry.second < 60, "Spawn time")
			last = entry.second
			seen[entry.kind + 1] = true
			ids.append(entry.kind + 1)
			if p.boss:
				count += 1
				bosses.append(entry.kind + 1)
		packs[str(ids)] = true
		check(count == int(n % 10 in [0,4,8]), "Boss count %d" % n)
		check(ROUTE.until_boss(n) == 0 if count else ROUTE.until_boss(n) > 0, "HUD countdown")
	check(bosses == CHIEFS, "18 bosses in order")
	check(packs.size() == 60, "Distinct scheduled groups")
	check(seen.size() == 76 and 5 not in seen and 4 in seen, "Piplet is a summon")
	check(ROUTE.schedule(0).is_empty() and ROUTE.schedule(61).is_empty(), "Bounds")


func _actions() -> void:
	var r := Run.new(99)
	check(r.wave == 1 and r.units.size() == 1 and r.units[0].role == 2, "Solo Ward")
	check(not r.train(1, 1, 19, 0) and not r.advance(), "No free or premature progress")
	check(not r.choose_region(5), "No skipping")
	check(r.start() and not r.start(), "Start once")
	r.battle.allies[0].hp = 0
	r.battle.advance(0.1)
	var prior := r.snapshot()
	check(r.battle.outcome == B.LOSS and not r.advance(), "Loss")
	check(r.retry() and not r.retry() and r.snapshot() == prior, "Retry without farming")
	var file := File.new("user://long-validation-%d.bin" % Time.get_ticks_usec())
	check(file._valid_plan(prior), "Valid start")
	for key in ["wave", "lessons", "region", "units"]:
		var broken := prior.duplicate(true)
		broken[key] = [] if key == "units" else 61
		check(not file._valid_plan(broken), "Invalid " + key)


func _recover() -> void:
	var r := Run.new(555)
	var slot := File.new("user://long-regroup-%d.bin" % Time.get_ticks_usec())
	for n in 2:
		check(r.start(), "Open wave")
		r.battle.advance(91)
		check(r.advance(), "Reach training")
	var before := r.snapshot()
	check(r.train(1, 3, 24, 0), "Other branch")
	check(not r.train(1, 2, 30, 4), "Reject wrong mastery")
	check(not r.train(1, 4, 30, 4), "Mastery waits for wave nine")
	check(r.study(2, 1) and not r.study(3, 1), "Spend last lesson")
	check(slot.save(r, true), "Save trained party")
	r = slot.resume_run() as Run
	r.undo()
	r.undo()
	check(r.snapshot() == before, "Undo after reload")
	check(r.learn(2, 0, 7, 1), "Trail Ration")
	check(r.combine(2, 1, -1), "Absorb Bow")
	check(r.get_unit(1).ration == 2, "Bonus before death")
	check(slot.save(r, true), "Save depleted plan")
	r = slot.resume_run() as Run
	check(r.units.size() == 2 and r.start(), "Fight with depleted party")
	for unit in r.battle.allies:
		unit.hp = 0
	r.battle.advance(0.1)
	check(r.retry(true) and r.snapshot() == before, "Restore full wave start without bonus")
	check(r.combine(2, 1, -1), "Confirm a second time")
	check(r.start(), "Start after regroup")
	r.battle.outcome = B.WIN
	check(r.advance() and r.units.size() == 4, "New ally and returned donor")
	var seats := {}
	for u in r.units:
		seats[u.seat] = true
		if u.seat == 1:
			check(u.level == 0 and u.rank == 1 and not u.has("traits"), "Fresh return")
	check(seats.size() == 4, "Unique seats")
	check(slot._valid_plan(r.snapshot()), "Validate reformed party")
	var old := r.snapshot()
	var owned: int = r.market.offers[0]
	r.marks = 30
	check(r.trade("buy", owned) and r.trade("equip", owned, 1) == (
		Run.Kit.allowed(owned, r.get_unit(1).role)), "Shop purchase and class rule")
	check(slot.save(r, true), "Save inventory")
	var backup := slot.resume_run() as Run
	check(r.snapshot() == backup.snapshot(), "Restore inventory")
	r.restore(old)
	check(slot.save(r, true), "Rotate backup")
	var damaged := FileAccess.open(slot.path, FileAccess.WRITE)
	damaged.store_8(0)
	damaged.close()
	check(slot.resume_run().snapshot() == backup.snapshot(), "Fallback generation")


func _prepare(run: Run) -> void:
	if run.wave == 3:
		check(run.choose_core(0, 0), "Long Bridge")
	if run.wave == 7:
		check(run.choose_core(1, 47), "Wild Concord")
	for u in run.units:
		if u.get("traits", {}).is_empty():
			check(run.learn(u.id, 0, 1, 2), "Choose Edgewise")
	for rank in [1, 2]:
		for u in run.units:
			if u.rank == rank and run.lessons and run.wave >= (3 if rank == 1 else 9):
				var branch := 1 if rank == 1 else 2
				var badge := 13 if rank == 1 else 30
				check(run.train(u.id, branch, badge, 2), "Train %d" % u.id)
	for u in run.units:
		if run.lessons and run.wave >= 16 and u.level < 5:
			check(run.study(u.id, 0), "Study Double Nock")


func _campaign(difficulty: int) -> void:
	var run := Run.new(42)
	run.difficulty = difficulty
	run.opening_plan.difficulty = difficulty
	print("Difficulty ", B.MODES[difficulty])
	var checkpoint := File.new("user://long-sweep-%d.bin" % Time.get_ticks_usec())
	var defeated := {}
	var wins := 0
	for n in range(1, 61):
		check(run.wave == n and run.units.size() == run.capacity(), "Roster %d" % n)
		_prepare(run)
		if difficulty == 2 and n == 60:
			_kit(run)
		var mark := run.marks
		var remaining := run.lessons
		var before := run.snapshot()
		check(run.start() and not run.retry(), "Commit")
		var b := run.battle
		check(b.arrivals == ROUTE.schedule(n), "Preview vs combat")
		check(b.boss_wave() == (n % 10 in [4,8,0]), "Crown Hunter")
		b.advance(0.5)
		run.ring(b.allies[0].group)
		b.advance(0.5)
		if n in [1, 10, 13, 21, 34, 48, 59, 60]:
			check(checkpoint.save(run, true), "Save active")
			var loaded := checkpoint.resume_run() as Run
			check(loaded and loaded.snapshot() == before and loaded.battle != null, "Resume")
			if not loaded or not loaded.battle:
				return
			check(loaded.battle.paused, "Restored fight pauses")
			loaded.battle.paused = false
			b.advance(91)
			loaded.battle.advance(91)
			check(loaded.battle.tick == b.tick and loaded.battle.defeated == b.defeated,
				"Replay %d" % n)
			run = loaded
			b = run.battle
		else:
			b.advance(91)
		print("Wave %02d  %4.1fs  %d standing  %d down" % [
			n, b.tick / 30.0, b.alive(b.allies), b.defeated])
		if b.outcome != B.WIN:
			check(false, "Defeat in campaign %d" % n)
			return
		defeated.merge((b as Run.Fight).entered)
		wins += 1
		if n < 60:
			check(run.advance() and not run.advance(), "Single clear %d" % n)
			check(run.marks == mark + (5 if n % 10 in [0,4,8] else 2), "Marks")
			check(run.lessons == remaining + 1, "One lesson")
			check(checkpoint._valid_plan(run.snapshot()), "Valid next wave")
		else:
			check(not run.advance() and not run.retry(), "Final lock")
			check(checkpoint.save(run, true), "Save final")
			var done := checkpoint.resume_run()
			check(done.wave == 60 and done.battle.outcome == B.WIN, "Restore final")
	check(defeated.size() == 77, "Full bestiary including summons")
	print("Continuous victories ", wins, "/60, types ", defeated.size(), "/77")


func _kit(run: Run) -> void:
	# Spend the company's real savings against the shuffled shop for the last Veteran boss.
	const I := Run.Kit.Id
	for order in [[I.FIELD_NOTES, 1], [I.BARK_GLOVE, 2], [I.SHORT_FUSE, 2],
			[I.SIGNAL_FLAG, 4], [I.OWL_TOTEM, 4], [I.KIN_CHAIN, 2]]:
		var id: int = order[0]
		while id not in run.market.offers and run.marks > 0:
			if not run.refresh():
				break
		check(run.trade("buy", id) and run.trade("equip", id, order[1]), "Veteran equipment")
		while run.trade("upgrade", id):
			pass
	print("Veteran purchases / marks remaining ", run.marks)
