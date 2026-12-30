extends SceneTree
## Independent expected rates plus checks on live actors and save replay.
const Team := preload("res://arena/company.gd")
const Long := preload("res://arena/long_watch.gd")
const Save := preload("res://arena/run_file.gd")
const Sweep := preload("res://tests/balance_sweep.gd")
const B := Team.Battle
const R := Team.Rules
const CLASSIC_HP := [12, 12, 10, 8, 5, 0]
const BOSSES := {
	9: [120, 105], 10: [115, 105], 25: [115, 105],
	50: [94, 95], 63: [85, 90], 75: [78, 90], 77: [86, 90]
}
var failures := 0
var arrivals := 0
var parties := 0


func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		if failures <= 8:
			push_error(message)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	for level in 3:
		_opening(level)
		for region in 6:
			for n in range(1, 13):
				_wave(false, n, level, region)
		for n in range(1, 61):
			_wave(true, n, level, floori((n - 1) / 10.0))
	_allies()
	_healing()
	_replay()
	check(parties == 396, "All 132 waves on each difficulty")
	print("Balance / ", parties, " formations / ", arrivals,
		" enemy profiles / 215 allies / support, timing, replay / failures = ", failures)
	quit(1 if failures else 0)


func _rates(long_mode: bool, w: int, z: int, id: int, elite: bool) -> Array:
	var boss: bool = B.Book.profile(id).boss
	if long_mode:
		if boss:
			return [[120,155,165,170,180,190][z], [110,125,120,115,125,130][z]]
		return [[100,175,205,215,215,215][z], [100,135,140,145,145,145][z]]
	if boss:
		return BOSSES.get(id + 1, [100, 100])
	var stage := 2 if w >= 9 else 1 if w >= 5 else 0
	var hp: int = CLASSIC_HP[z] * stage
	var hit: int = [8,8,7,6,4,0][z] * stage
	return [100, 100] if w in [4,8,12] or elite else [100 + hp, 100 + hit]


func _wave(long_mode: bool, w: int, level: int, z: int) -> void:
	var t: Team = Long.new(885) if long_mode else Team.new(885)
	t.wave = w
	t.difficulty = level
	t.region = z
	t.start()
	var b := t.battle
	check(b.arrivals == t.orders(z), "Forecast orders")
	var local := (w - 1) % 10 + 1 if long_mode else w
	var boss_at := [4, 8, 10 if long_mode else 12].find(local)
	var expected := -1
	if boss_at >= 0:
		expected = [9, 25, 36, 49, 62, 75][z] + boss_at - 1
	check(b.scheduled_boss() == expected, "Boss identity %d / %d" % [z, w])
	parties += 1
	var mult: int = [80, 100, [105,110,115,120][mini(3, w - 1)]][level]
	for entry in b.arrivals:
		var id: int = entry.kind
		var elite: bool = entry.get("elite", false)
		var stats := _rates(long_mode, w, z, id, elite)
		var base := B.Book.profile(id)
		var hp := ceili(base.hp * stats[0] * (135 if elite else 100) / 10000.0)
		var hit: float = B.Map.ATTACK[id][0] * stats[1] * (120 if elite else 100) * mult / 1e6
		b._summon(id, Vector2(550, 210), elite)
		var foe := b.enemies.back() as B.Fighter
		check(foe.hp == ceili(hp * mult / 100.0) and foe.hp == foe.max_hp and (
			is_equal_approx(foe.hit, hit) and foe.elite == elite), "Spawn %d wave %d" % [id, w])
		if elite:
			var normal := B.Balance.profile(id, z, w, long_mode, false, level)
			check(foe.max_hp > normal.hp and foe.hit > normal.hit, "Elite beats regular")
		arrivals += 1
	if w == 4:
		b._summon(b.arrivals[0].kind, Vector2(535, 164), true)
		check(not b.enemies.back().elite, "No elite stacking on bosses")


func _opening(level: int) -> void:
	for point in [Team.START_POSITION, Vector2(396,205), Vector2(470,165)]:
		var t := Team.new(50)
		t.difficulty = level
		t.units[0].pos = point
		t.start()
		var b := t.battle
		b.advance(209 * B.STEP)
		check(b.spawned == 3 and b.pending() == 3, "Second group waits")
		b.advance(B.STEP)
		check(b.spawned == 6 and b.pending() == 0, "At seven seconds")
		b.advance(91)
		check(b.outcome == B.WIN and b.allies[0].hp >= 20, "Opening is survivable")
	var strong := Sweep.company("branch_a", 12)
	strong.wave = 1
	strong.start()
	var fight := strong.battle
	fight.advance(5)
	check(fight.outcome == B.PLAYING and fight.until_arrival() == 60, "Wait countdown")
	fight.paused = true
	fight.advance(10)
	check(fight.until_arrival() == 60, "Wait pauses")
	fight.paused = false
	fight.advance(2)
	check(fight.until_arrival() == 0 and fight.spawned == 6, "Reinforcements")


func _allies() -> void:
	for family in 43:
		var t := Team.new(921)
		t._deploy(family, Vector2(327, 205))
		var u: Dictionary = t.units[1]
		for i in 5:
			u.form = i
			u.rank = [1, 2, 3, 2, 3][i]
			var f := B.new(1, t.units).allies[1]
			var expected: int = [52,96,140,54,61,62,52][u.role]
			check(f.max_hp == roundi(expected * [1.0,1.55,2.4][u.rank - 1]) and (
				f.speed == [40,58,39,38,39,38,44][u.role]), "Ally balance " + f.name)
			check(f.hit == R.card(u).hit and f.interval == R.card(u).interval, "Preview retained")


func _healing() -> void:
	var t := Sweep.company("base", 3)
	var b := B.new(3, t.units)
	var bell := b.allies[2]
	var guard := b.allies[0]
	bell.age = 12.0
	b._heal(bell)
	guard.hp -= 36
	bell.pos = guard.pos - Vector2(87, 0)
	b._heal(bell)
	check(bell.healing == 0, "No heal outside aura")
	bell.pos.x += 1
	bell.lock_until = 13
	b._heal(bell)
	check(bell.healing == 0, "Form lock holds heal")
	bell.age = 13.0
	b._heal(bell)
	b._heal(bell)
	check(bell.healing == 8 and bell.next_heal == 15, "One charge, no bank")
	bell.age += 59 / 30.0
	b._heal(bell)
	check(bell.healing == 8, "Full cooldown")
	bell.age += 1 / 30.0
	b._heal(bell)
	check(bell.healing == 16, "Recharge on the sixtieth tick")
	guard.hp = 0
	bell.age += 2
	b._heal(bell)
	check(guard.hp == 0 and bell.healing == 16, "No revival during battle")


func _replay() -> void:
	var file := Save.new("user://balance-%d.bin" % Time.get_ticks_usec())
	for old in [true, false]:
		var team := Sweep.company("branch_a", 11)
		team.start(1 if old else 2)
		team.battle.advance(1.0)
		team.ring(team.battle.allies[0].group)
		team.battle.advance(1.0)
		check(file.save(team, true), "Save battle")
		var raw := file._read(file.path)
		if old:
			raw.erase("combat_version")
			check(file._commit(raw), "Pre-update record")
		var copy := file.resume_run()
		check(copy.legacy_fight() == old and copy.battle.paused, "Version resumes")
		check(copy.battle.allies[5].speed == (67 if old else 58), "Pike version")
		check(file.save(copy, true), "Pause re-save")
		copy = file.resume_run()
		copy.battle.paused = false
		copy.battle.advance(91)
		team.battle.advance(91)
		check(copy.battle.outcome == team.battle.outcome and copy.battle.tick == team.battle.tick,
			"Replayed result")
		check(copy.advance() and copy.start() and not copy.legacy_fight(), "Next fight updates")
		raw.combat_version = 99
		check(not file._valid_ring(raw), "Unknown rules rejected")
