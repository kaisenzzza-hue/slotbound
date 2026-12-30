extends SceneTree
## Compare against the checked-in independent roster export and explicit level tables.
const Team := preload("res://arena/company.gd")
const Run := preload("res://arena/long_watch.gd")
const File := preload("res://arena/run_file.gd")
const LongFile := preload("res://arena/long_file.gd")
const B := Team.Battle
const F := B.Fighter
const HP := [52, 96, 140, 54, 61, 62, 52]
const PACE := [40, 58, 39, 38, 39, 38, 44]
const HEALTH := [100, 105, 105, 105, 105, 110, 110, 110, 110, 110]
const POWER := [100, 100, 105, 105, 105, 105, 110, 110, 110, 110]
const HASTE := [100, 100, 100, 105, 105, 105, 105, 110, 110, 110]
var failures := 0
var cases := 0
var awakened := 0


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_profiles()
	_protection()
	_late_mastery()
	_victory()
	_replay()
	_long_watch()
	print("Growth profiles ", cases, "/2150 / awake ", awakened,
		"/86 / lock, XP, promotion, undo, retry, replay, both saves / failures = ", failures)
	quit(1 if failures else 0)


func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		if failures < 15:
			push_error(why)


func _profiles() -> void:
	var csv := FileAccess.open("res://tests/fixtures/preview_roster.csv", FileAccess.READ)
	csv.get_csv_line()
	var team := Team.new(703)
	for family in 43:
		team.units.clear()
		team._deploy(family, Vector2(320, 200))
		var unit := team.units[0]
		for form in 5:
			var line := csv.get_csv_line()
			unit.rank = int(line[4])
			unit.form = form
			for xp in 10:
				unit.xp = xp
				var a := F.new(unit.id, unit.role, unit.pos, unit)
				_stats(a, line, xp)
				cases += 1
				awakened += int(a.awake)
	check(cases == 2150 and awakened == 86, "Every form at each level")


func _stats(a: F, line: PackedStringArray, xp: int) -> void:
	var tag := "%s XP %d " % [line[3], xp]
	var role := ["BOW", "PIKE", "WARD", "SPARK", "TIDE", "BELL", "MOTH"].find(
		line[2].to_upper())
	var rank := int(line[4])
	var base := roundi(HP[role] * [1.0, 1.55, 2.4][rank - 1])
	var hp := roundi(base * HEALTH[xp] / 100.0)
	var tiles := int(line[15])
	var reach := tiles * 24
	if role in [1, 2]:
		reach = (43 if role == 1 else 29) + (tiles - 3) * 24
	if xp >= 8 and role in [0, 4, 6]:
		reach += 12
	var cooldown := int(line[18]) * (27 if xp >= 4 else 30)
	var pierce := (5 if xp >= 4 and cooldown == 0 else 0) + (10 if xp >= 8 and role == 3 else 0)
	check(a.role == role and a.name == line[3].to_upper() and a.xp == xp, tag + "identity")
	check(a.hp == hp and a.max_hp == hp, tag + "HP")
	check(is_equal_approx(a.hit, float(line[13]) * POWER[xp] / 100.0), tag + "hit")
	check(is_equal_approx(a.interval, float(line[14]) * 100 / HASTE[xp]), tag + "cadence")
	check(a.cooldown_ticks == cooldown and a.training_pierce == pierce, tag + "skill")
	check(a.base_reach == reach and a.reach == reach, tag + "range")
	check(a.speed == PACE[role] + (10 if xp >= 8 and role == 1 else 0), tag + "movement")
	check(a.armor == (30 if xp >= 8 else 25) * int(role == 2), tag + "armor")
	check(a.heal_bonus == (3 if role == 5 and xp >= 8 else 0), tag + "heal")
	check(a.awake == (xp == 9 and rank == 3), tag + "awakening threshold")


func _protection() -> void:
	var t := Team.new(8)
	var file := File.new("user://protection.bin")
	var old := t.snapshot()
	check(file._valid_plan(old) and F.Growth.level(old.units[0]) == 1, "Old unit defaults")
	for pair in [["xp", -1], ["xp", 10], ["xp", 1.5], ["xp", true], ["locked", 1]]:
		var bad := old.duplicate(true)
		bad.units[0][pair[0]] = pair[1]
		check(not file._valid_plan(bad), "Invalid growth field " + str(pair))
	t._deploy(2, Vector2(350, 180))
	t._deploy(0, Vector2(300, 230))
	t.get_unit(1).xp = 6
	t.get_unit(2).xp = 9
	t.get_unit(3).xp = 4
	check(not t.toggle_lock(777) and t.toggle_lock(1), "Protect one")
	var before := t.snapshot()
	t.retire(1)
	check(t.choices(1, 2).is_empty() and not t.combine(1, 2, 1), "Protected promotion donor")
	check(not t.combine(1, 3, -1) and t.snapshot() == before, "No donor or retirement bypass")
	check(t.move(1, Vector2(472, 210)), "Move favorite")
	check(t.combine(3, 1, -1) and t.get_unit(1).level == 1 and t.get_unit(1).xp == 6,
		"Imprint and XP independent")
	check(t.combine(2, 1, 3) and t.get_unit(1).rank == 2 and t.get_unit(1).xp == 6 and (
		t.get_unit(1).locked), "Recipient keeps XP and lock, no donor XP")
	check(file.save(t, true), "Store undo")
	check(file._read(file.path).get("combat_version") == 3, "Growth plan revision")
	t = file.resume_run()
	t.undo()
	t.undo()
	t.undo()
	check(t.snapshot() == before, "Undo restores XP, imprints, donors, lock")
	check(t.toggle_lock(1), "Unlock")
	t.retire(1)
	check(t.get_unit(1).is_empty(), "Unlocked retirement")


func _late_mastery() -> void:
	# Earn the last level before the second promotion, in either branch.
	for branch in [1, 3]:
		var t := Team.new(65)
		t._deploy(2, Vector2(400, 245))
		t._deploy(2, Vector2(350, 220))
		t._deploy(2, Vector2(310, 174))
		t.get_unit(1).xp = 8
		t.toggle_lock(1)
		check(t.combine(2, 1, branch) and t.combine(4, 3, 4 - branch), "Two rank twos")
		t.start()
		t.battle.advance(91)
		check(t.advance() and t.get_unit(1).xp == 9, "Level ten before mastery")
		check(not F.Growth.awake(t.get_unit(1)), "Rank two waits at max level")
		check(t.combine(3, 1, branch + 1) and F.Growth.awake(t.get_unit(1)), "Late awakening")
		t.undo()
		check(t.get_unit(1).locked and not F.Growth.awake(t.get_unit(1)), "Undo activation")
		check(t.combine(3, 1, branch + 1) and t.start() and t.battle.allies[0].barrier == 20,
			"Promotion triggers the correct gift on the next deployment")


func _victory() -> void:
	var team := Team.new(7)
	team._deploy(0, Vector2(300, 201))
	team.get_unit(1).xp = 8
	check(team.start() and not team.toggle_lock(1), "No lock changes in combat")
	team.battle.allies[1].hp = 0
	team.battle.advance(91)
	check(team.battle.outcome == B.WIN and team.battle.result_xp(team.battle.allies[1]) == 1,
		"Fallen participant credited")
	check(team.advance() and not team.advance(), "Settle once")
	check(team.get_unit(1).xp == 9 and team.get_unit(2).xp == 1, "Every participant")
	check(team.start(), "Loss setup")
	for a in team.battle.allies:
		a.hp = 0
	team.battle.advance(1)
	check(team.recover() and team.get_unit(2).xp == 1, "No XP for loss")
	team.wave = 12
	team.start()
	team.battle.outcome = B.WIN
	check(team.battle.result_xp(team.battle.allies[1]) == 2 and not team.advance(),
		"Final report includes earned XP without creating wave 13")


func _replay() -> void:
	var file := File.new("user://growth-replay.bin")
	var t := Team.new(558)
	t.units[0].xp = 9
	t.units[0].form = 2
	t.units[0].rank = 3
	t._deploy(0, Vector2(430, 209))
	t.get_unit(2).xp = 3
	t.toggle_lock(1)
	t.start()
	t.battle.advance(2)
	check(file.save(t, true), "Combat checkpoint")
	check(file._read(file.path).get("combat_version") == 3, "Combat replay revision")
	var mid := file.resume_run()
	check(mid.battle.paused and mid.battle.tick == t.battle.tick and (
		mid.battle.allies[0].gift_tick == 0 and mid.get_unit(1).locked), "Resume awakening")
	for i in 2:
		check(t.battle.allies[i].barrier == mid.battle.allies[i].barrier, "Barrier replay")
	mid.battle.paused = false
	mid.battle.advance(91)
	t.battle.advance(91)
	check(mid.battle.tick == t.battle.tick and t.battle.outcome == B.WIN, "Same clear")
	check(file.save(mid, true), "Save on report")
	var done := file.resume_run()
	check(done.battle.outcome == B.WIN and done.get_unit(2).xp == 3, "Pre-fight snapshot")
	check(done.advance() and done.get_unit(2).xp == 4 and done.get_unit(1).xp == 9,
		"No duplication on report restore")
	check(file.save(done, true) and file.resume_run().get_unit(2).xp == 4, "Planning save")


func _long_watch() -> void:
	var t := Run.new(73)
	var file := LongFile.new("user://growth-long.bin")
	for i in 2:
		t.start()
		t.battle.advance(91)
		check(t.advance(), "Story win")
		check(F.Growth.level(t.units.back()) == 1, "Newcomer starts at 1")
	check(t.toggle_lock(1) and t.train(1, 1, 13, 0) and t.get_unit(1).xp == 2, "Train locked")
	check(t.study(1, 2) and t.get_unit(1).xp == 2 and t.get_unit(1).level == 1, "Study")
	check(file.save(t, true), "Long Watch camp")
	check(file._read(file.path).get("combat_version") == 3, "Camp growth revision")
	t = file.resume_run() as Run
	check(t.get_unit(1).locked and t.get_unit(2).xp == 1, "Long Watch restore")
	t.start()
	for a in t.battle.allies:
		a.hp = 0
	t.battle.advance(1)
	check(t.retry(true) and t.get_unit(1).xp == 2 and t.get_unit(1).rank == 1, "Regroup")
	check(t.combine(2, 1, -1), "Make room")
	t.start()
	t.battle.outcome = B.WIN
	t.advance()
	check(t.get_unit(1).xp == 3 and F.Growth.level(t.get_unit(4)) == 1, "Replacement starts new")
