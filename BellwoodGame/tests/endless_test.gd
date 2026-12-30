extends "res://tests/long_watch_test.gd"
## A continuous play strategy plus boundary fixtures independent of the player's skill.
const Endless := preload("res://arena/endless_watch.gd")
const Slot := preload("res://arena/endless_file.gd")
const Trail := preload("res://arena/endless_route.gd")


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_itinerary()
	_boundaries()
	_records()
	for difficulty in 3:
		_play(difficulty)
	print("Endless / failures = ", failures)
	quit(1 if failures else 0)


func _itinerary() -> void:
	var bosses := []
	var seen := {}
	var elites := 0
	for n in range(1, 91):
		var r := Endless.new(42)
		r.wave = n
		r.region = ((n - 1) / 5) % 6
		r.difficulty = n % 3
		var orders := r.orders(r.region)
		check(Trail.lap(n) == (n - 1) / 30 + 1 and Trail.region(n) == r.region, "Map")
		check(r.boss_in() == (5 - n % 5) % 5, "Countdown")
		check(r.start(), "Enter wave")
		var b := r.battle
		check(b.arrivals == orders and not orders.is_empty(), "Scout matches actual pack")
		var count := 0
		for entry in orders:
			var p := B.Book.profile(entry.kind)
			check(p.region == r.region, "Wrong region for wave %d" % n)
			seen[entry.kind] = true
			elites += int(entry.get("elite", false))
			if p.boss:
				bosses.append(entry.kind + 1)
				count += 1
				check(Trail.boss(n) == entry.kind and b.scheduled_boss() == entry.kind, "Boss ID")
		check(count == int(n % 5 == 0) and b.boss_wave() == (count == 1), "Every fifth wave")
		b._summon(4, Vector2(560, 200))
		for foe in b.enemies:
			var base := B.Balance.profile(foe.role, r.region, n, true, foe.elite, n % 3)
			var stage := (n - 1) / 5
			check(foe.max_hp == ceili(base.hp * (100 + stage * 6) / 100.0), "HP %d" % n)
			check(is_equal_approx(foe.hit, base.hit * (100 + stage * 3) / 100.0), "Hit %d" % n)
	bosses.sort()
	check(bosses == CHIEFS and elites == 24 and seen.size() == 76, "Full route and elites")
	check(Trail.schedule(1) == Trail.schedule(91), "Next rotation")
	print("Endless / 90 waves checked / ", bosses.size(), " bosses / ", elites, " elites")


func _boundaries() -> void:
	var file := Slot.new("user://boundary-%d" % Time.get_ticks_usec())
	for n in [5, 10, 11, 30, 60, 90, 99, 100, 1000, 10000]:
		var r := Endless.new(123)
		r.wave = n
		r.region = Trail.region(n)
		r._bring_party()
		r.replaced = true
		check(r.start(), "Start boundary wave")
		r.battle.outcome = B.WIN
		check(r.cleared() == n and r.advance() and not r.advance(), "Advance once")
		check(r.wave == n + 1 and r.region == Trail.region(n + 1), "No endpoint")
		check(r.replaced == (n % 5 != 0), "Core swap refresh")
		check(file.save(r, true), "Save crossing")
		var resumed := file.resume_run() as Endless
		check(resumed.snapshot() == r.snapshot() and resumed.best() == n, "Restore crossing")
		check(resumed.start() and resumed.battle.arrivals == Trail.schedule(n + 1), "Open next")
	var base := Endless.new()
	check(base.units.size() == 3 and not base.has_wave(0) and not base.choose_region(1), "Opening")
	check(base.combine(2, 1, -1) and base.units.size() == 2, "Absorb ally")
	check(base.start(), "Start short")
	base.battle.outcome = B.WIN
	check(base.advance() and base.units.size() == 4, "Restore seat and add Spark")
	check(base.units.back().role == 3 and base.units[2].rank == 1, "Fresh allies")


func _records() -> void:
	var slot := Slot.new("user://records-%d" % Time.get_ticks_usec())
	check(slot.preview().is_empty(), "Empty slot")
	var records := [0, 0, 0]
	for d in [1, 0, 2, 1]:
		var r := slot.new_run(null, d) as Endless
		check(r.wave == 1 and r.records == records and r.levels.is_empty(), "Only records kept")
		check(slot.save(r, true), "Save new attempt")
		# Returning to a difficulty retains the previous high score, even early in a run.
		for n in range(1, 4):
			check(r.start(), "Enter")
			r.battle.advance(91)
			check(r.battle.outcome == B.WIN and r.cleared() == n, "Cleared count")
			records[d] = maxi(n, records[d])
			check(slot.save(r, true) and slot.preview().records == records, "Record at report")
			check(r.advance(), "Next wave")
		var before := r.snapshot()
		check(r.train(1, 3, 24, 0) and r.study(2, 1), "Promotion and imprint")
		check(r.trade("buy", r.market.offers[0]), "Shop")
		check(slot.save(r, true), "Store plan")
		var loaded := slot.resume_run() as Endless
		check(loaded.snapshot() == r.snapshot(), "Restore upgraded party")
		for i in 3:
			loaded.undo()
		check(loaded.snapshot() == before, "Undo retains records")
		check(loaded.start(), "Commit before defeat")
		for actor in loaded.battle.allies:
			actor.hp = 0
		loaded.battle.advance(0.1)
		check(loaded.battle.outcome == B.LOSS and loaded.cleared() == 3, "Loss scores clears")
		check(not loaded.retry() and not loaded.retry(true) and not loaded.advance(), "No retry")
		check(not loaded.can_recover() and not loaded.can_undo(), "No rewind")
	var fresh := slot.new_run() as Endless
	check(slot.save(fresh, true) and slot.preview().records == [3, 3, 3], "Keep higher record")
	for key in ["camp", "region", "long_watch", "endless", "wave", "records"]:
		var plan := fresh.snapshot()
		plan[key] = 0 if key in ["wave", "endless"] else -1
		check(not slot._valid_plan(plan), "Invalid " + key)
	var invalid := fresh.snapshot()
	invalid.units[0].seat = 1
	check(not slot._valid_plan(invalid), "Bad seat")
	invalid = fresh.snapshot()
	invalid.units[0].erase("grade")
	check(not slot._valid_plan(invalid), "Missing grade")
	check(not File.new()._valid_plan(fresh.snapshot()), "Reject Endless as Long Watch")
	check(not slot._valid_plan(Run.new().snapshot()), "Reject Long Watch as Endless")
	FileAccess.open(slot.path, FileAccess.WRITE).store_8(0)
	check(slot.preview().records == [3, 3, 3], "Recover previous generation")
	FileAccess.open(slot.path, FileAccess.WRITE).store_var({"format": 999})
	check(slot.preview().get("newer", false) and not slot.save(fresh, true), "Protect newer file")


func _play(difficulty: int) -> void:
	var r := Endless.new(42)
	r.difficulty = difficulty
	var slot := Slot.new("user://sweep-%d" % Time.get_ticks_usec())
	var all_seen := {}
	for n in range(1, 401):
		check(r.wave == n and r.units.size() == mini(n + 2, 7), "Full party")
		_prepare(r)
		var marks := r.marks
		var lessons := r.lessons
		check(r.start(), "Start wave")
		var b := r.battle
		b.advance(0.5)
		r.ring(b.allies[0].group)
		b.advance(0.5)
		if n in [1, 5, 11, 30, 31, 60, 61, 90, 91, 100]:
			check(slot.save(r, true), "In-fight save")
			var copy := slot.resume_run() as Endless
			check(copy.snapshot() == r.snapshot() and copy.battle.paused, "Paused replay")
			copy.battle.paused = false
			b.advance(91)
			copy.battle.advance(91)
			check(copy.battle.tick == b.tick and copy.battle.outcome == b.outcome and (
				copy.battle.defeated == b.defeated), "Deterministic outcome")
			r = copy
			b = r.battle
		else:
			b.advance(91)
		all_seen.merge(b.entered)
		if b.outcome == B.LOSS:
			print(B.MODES[difficulty], " / cleared ", n - 1, " / foes ", all_seen.size(),
				" / defeat wave ", n, " at ", b.tick, " ticks")
			check(n > 5 and not r.advance() and not r.retry(), "Terminal defeat")
			check(slot.save(r, true), "Store final loss")
			var final := slot.resume_run() as Endless
			check(final.battle.outcome == B.LOSS and final.best() == n - 1, "Restore loss")
			return
		check(r.advance() and not r.advance(), "Single settlement")
		check(r.marks == marks + (5 if n % 5 == 0 else 2) and r.lessons == lessons + 1, "Rewards")
		check(r.best() == n and slot._valid_plan(r.snapshot()), "Next checkpoint")
	check(false, "Expected eventual defeat in stress test")
