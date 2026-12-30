extends SceneTree
## Fixed teams and direct battle outcomes isolate the deployment and recovery contracts.
const Run := preload("res://arena/run_file.gd")
const Team := preload("res://arena/company.gd")
const Long := preload("res://arena/long_watch.gd")
const Duo := preload("res://tests/formation_fixture.gd")
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	var base := "user://watch-%d" % Time.get_ticks_usec()
	var hall := Run.Lodge.new(base + ".hall")
	var file := Run.new(base)
	for score in 73:
		hall.record(12, mini(12, score))
		hall.record(60, maxi(0, score - 12))
		var cap := mini(8, 5 + floori(score / 4.0))
		check(file.new_run(hall).field_limit() == cap, "Permanent command %d" % score)
	_manual(Run.Lodge.new(hall.path))
	_guests(file, Run.Lodge.new(hall.path))
	_recover(file)
	_legacy(file)
	_pearl()
	var party := Long.new(58)
	party.command = 8
	party.start()
	party.battle.outcome = Team.Battle.LOSS
	check(party.field_limit() == 1 and not party.recover() and party.retry(), "Long Watch")
	print("Command / overflow / recovery / legacy / Pearl / failures = ", failures)
	quit(1 if failures else 0)


func _manual(hall: Run.Lodge) -> void:
	var team := Run.new().new_run(hall)
	while team.units.size() < 5:
		team._deploy(1, team._free_spot())
	team.reserve.assign([0, 2, 4, 5])
	for role in [0, 2, 4]:
		check(team.place(role, team._free_spot()), "Place waiting ally in unlocked space")
	check(team.units.size() == 8 and not team.place(5, team._free_spot()), "Command boundary")
	check(team.reserve == [5], "Waiting ally preserved")
	team.undo()
	check(team.field_limit() == 8 and team.units.size() == 7, "Command survives undo")


func _guests(file: Run, hall: Run.Lodge) -> void:
	var team := file.new_run(hall)
	team.wave = 10
	team.fate.awards = {1: 1, 10: 6, 14: 9}
	team.fate.pending.assign([1, 10, 14])
	while team.units.size() < 8:
		team._deploy(2, team._free_spot())
	for count in [9, 10]:
		check(team.claim(team.fate.choices(team)[0]), "Accept Fate guest")
		check(team.units.size() == count, "Guest joins")
	check(not team.claim(team.fate.choices(team)[0]) and team.fate.pending == [14], "Hold extra")
	check(file.save(team, true), "Save oversize party")
	team = file.resume_run(hall)
	check(team.units.size() == 10 and team.field_limit() == 8, "Resume all ten")
	team.start()
	check(team.battle.allies.size() == 10, "All ten fight")
	team.battle.allies[1].hp = 0
	team.battle.outcome = Team.Battle.WIN
	check(team.advance() and team.start(), "Victory to next battle")
	check(team.battle.allies.all(func(a): return a.hp == a.max_hp), "Full health on return")


func _recover(file: Run) -> void:
	var t := Duo.ward_and_bow(38)
	t._deploy(0, t._free_spot())
	check(t.combine(3, 2, 1) and t.combine(1, 2, Team.ABSORB), "Promotion and absorption")
	t.levels[0] = 1
	t.units[0].gear.append(0)
	var saved := t.snapshot()
	for lives in range(5, 1, -1):
		check(t.start(), "Enter battle")
		t.battle.allies[0].hp = 0
		t.battle.outcome = Team.Battle.LOSS
		check(not t.advance() and t.recover() and not t.recover(), "One charge per defeat")
		saved.hearts = lives - 1
		check(saved == t.snapshot() and not t.can_undo(), "Retry without rewards or lost gear")
		check(file.save(t, true), "Save recovery")
		t = file.resume_run()
		check(t.snapshot() == saved, "Retry persists and donor stays gone")
	for wave in [1, 4, 8, 12]:
		t.wave = wave
		t.hearts = 1 if wave == 1 else 5
		t.start()
		t.battle.outcome = Team.Battle.LOSS
		check(not t.recover() and not t.advance(), "Terminal wave %d" % wave)
		t.battle = null


func _legacy(file: Run) -> void:
	var plan := Team.new(1).snapshot()
	plan.erase("hearts")
	var corrupt := plan.duplicate(true)
	corrupt.hearts = 2
	check(file._commit({"format": 1, "plan": plan, "undo": [corrupt], "speed": 1, "tick": -1}),
		"Legacy load")
	var t := file.resume_run()
	check(t.hearts == 5 and not t.can_undo(), "Missing hearts default / undo cannot alter them")
	for bad in [0, 6, "1", false]:
		plan.hearts = bad
		check(not file._valid_plan(plan), "Invalid hearts")


func _pearl() -> void:
	for lives in [1, 4, 5]:
		var t := Team.new(5)
		t.wave = 5
		t.hearts = lives
		t.track(Team.Fate.Stone.PEARL)
		t.start()
		t.battle.slow_kills = 6
		t.battle.outcome = Team.Battle.WIN
		t.advance()
		check(t.hearts == mini(5, lives + 2) and t.marks == (7 if lives == 5 else 5), "Pearl")
