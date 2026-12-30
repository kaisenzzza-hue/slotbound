extends SceneTree
## Fixed formations isolate chapter gifts and story arrivals from the rest of planning.
const Team := preload("res://arena/company.gd")
const Long := preload("res://arena/long_watch.gd")
const Save := preload("res://arena/run_file.gd")
const STONE := Team.Fate.Stone
var failures := 0
var checks := 0


func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_story()
	for command in range(5, 9):
		for count in range(command - 1, command + 3):
			_twins(command, count)
	_chapter()
	_moth()
	_choice()
	print("Field arrivals / ", checks, " checks / failures = ", failures)
	quit(1 if failures else 0)


func _story() -> void:
	for start in [Team.START_POSITION, Vector2(295, 228)]:
		var run := Long.new(82)
		check(run.units.size() == 1 and run.units[0].role == 2, "Single story Ward")
		if start != Team.START_POSITION:
			check(run.move(1, start), "Occupy the usual Bow position")
		run.start()
		run.battle.outcome = Team.Battle.WIN
		check(run.advance() and run.arrivals == 1 and run.units.size() == 2, "Story Bow")
		check(run.units[0].pos == start and run.room(run.units[1].pos, 2), "Keep Ward position")
		check(run.combine(2, 1, Team.ABSORB), "Absorb Bow")
		run.start()
		run.battle.outcome = Team.Battle.WIN
		check(run.advance() and run.arrivals == 2 and run.units[0].pos == start,
			"Returning Bow and new Bell keep the surviving formation")
		for u in run.units:
			check(run.room(u.pos, u.id), "Story spacing")


func _formation(count: int) -> Team:
	var team := Team.new(13)
	check(team.units.size() == 1 and team.units[0].role == 2, "Single Classic Ward")
	# Occupy the first candidate and put two Wards in different parts of the field.
	team._deploy(2, Vector2(255, 148))
	while team.units.size() < count:
		team._deploy(1, team._free_spot())
	return team


func _twins(command: int, count: int) -> void:
	var team := _formation(count)
	var base := "user://twins-%d-%d-%d" % [command, count, Time.get_ticks_usec()]
	var lodge := Save.Lodge.new(base + ".hall")
	lodge.record(12, (command - 5) * 4)
	team.command = lodge.command_limit()
	team.reserve.assign([3, 1])
	var prior := team.units.duplicate(true)
	check(team.track(STONE.TWINSEED) and team.start(), "Start objective")
	team.battle.outcome = Team.Battle.WIN
	var added := mini(2, command + 2 - count)
	check(team.advance() and not team.advance(), "Only one settlement")
	check(team.arrivals == added and team.units.size() == count + added, "Field count")
	for veteran in prior:
		veteran.xp = 1
	check(team.units.slice(0, count) == prior, "Only XP changes on the existing allies")
	for newcomer in team.units.slice(count):
		check(newcomer.get("xp", 0) == 0, "New arrival did not fight the previous wave")
	check(team.reserve == [3, 1] + [0, 0].slice(added), "Preserve earlier reserves and excess")
	for u in team.units:
		check(team.room(u.pos, u.id), "Legal space for U%d" % u.id)
	var arrived := team.snapshot()
	check(not team.can_undo(), "New wave is a checkpoint")
	check(team.combine(2, 1, Team.ABSORB), "Absorb above command")
	var file := Save.new(base)
	check(file.save(team, true), "Store combined formation")
	team = file.resume_run(lodge)
	team.undo()
	check(team.snapshot() == arrived and team.field_limit() == command, "Reload and undo")
	check(team.start() and team.battle.allies.size() == count + added, "Every guest fights")
	team.battle.outcome = Team.Battle.WIN
	check(team.advance() and team.units.size() == count + added and team.reserve == arrived.reserve
		and team.arrivals == 0, "Earned once")


func _chapter() -> void:
	var team := _formation(6)
	team.track(STONE.TWINSEED)
	team.wave = 4
	team.start()
	team.battle.outcome = Team.Battle.WIN
	check(team.advance() and team.field_limit() == 6 and team.units.size() == 8
		and team.reserve.is_empty() and team.fate.pick == -1, "Use wave five command")


func _moth() -> void:
	var team := _formation(8)
	team.wave = 5
	team.track(STONE.MOONSTONE)
	team.start()
	team.battle.early_fragments = 4
	team.battle.outcome = Team.Battle.WIN
	check(team.advance() and team.units.size() == 8 and team.reserve == [30], "Moth waits")
	check(team.start() and team.battle.bonus.moth, "Scouting stays active")


func _choice() -> void:
	var team := _formation(6)
	team.wave = 3
	team.fate.awards = {STONE.AMBER: 2}
	team.fate.pending.assign([STONE.AMBER])
	var before := team.snapshot()
	check(team.claim(2) and team.arrivals == 1 and team.fate_spaces() == 0, "Last guest space")
	team.undo()
	check(team.snapshot() == before and team.arrivals == 0, "Undo returns the gift")
