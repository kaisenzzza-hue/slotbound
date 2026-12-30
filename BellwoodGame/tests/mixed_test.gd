extends SceneTree
## Fixed rosters for promotion, save migration and integrated battle regressions.
const Team := preload("res://arena/company.gd")
const FormationFixture := preload("res://tests/formation_fixture.gd")
const Checkpoint := preload("res://arena/run_file.gd")
const B := preload("res://arena/battle.gd")
const R := B.Rules
const F := B.Fighter
var failures := 0
var victories := 0
var promotions := 0


func _initialize() -> void:
	_paths()
	_migration()
	_replace()
	_overlap()
	for level in 3:
		victories = 0
		_campaign(level)
		print(B.MODES[level], " victories ", victories, "/12")
	print("Masteries ", promotions, "/86, mixed-party victories ", victories,
		"/12, migration, replacement and replay / failures = ", failures)
	quit(1 if failures else 0)


func check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)


func _paths() -> void:
	var csv := FileAccess.open("res://tests/fixtures/preview_roster.csv", FileAccess.READ)
	csv.get_csv_line()
	for family in 43:
		var forms := []
		for i in 5:
			forms.append(csv.get_csv_line())
			_profile(family, i, forms[i])
		for branch in [1, 3]:
			var t := FormationFixture.ward_and_bow(100)
			t.units.clear()
			for i in 4:
				t._deploy(family, Vector2(270 + 60 * i, 180))
			var keep := t.get_unit(3)
			keep.seal = 0
			keep.level = 3
			keep.seals = {0: 3}
			var origin: Vector2 = keep.pos
			check(R.card(keep).name == forms[0][3].to_upper(), "Base family %s" % family)
			check(t.combine(4, 3, branch), "Promote first")
			check(R.card(keep).name == forms[branch][3].to_upper(), "Correct branch")
			check(t.combine(6, 5, 4 - branch), "Promote opposite")
			check(not t.combine(5, 3, 5 - branch), "Donor cannot switch recipient path")
			check(t.combine(5, 3, branch + 1), "Master receiver")
			check(t.units.size() == 1 and keep.pos == origin and keep.seals == {0: 3},
				"Receiver keeps position and seal")
			var end: PackedStringArray = forms[branch + 1]
			var actor := B.new(4, t.units).allies[0]
			if actor.name == end[3].to_upper() and actor.skill_name == end[17].to_upper() and (
					actor.hit == end[13].to_int() and actor.seals == {0: 3}):
				promotions += 1
			else:
				check(false, "Combat profile differs from " + end[3])
			t.undo()
			check(t.units.size() == 2 and t.get_unit(3).form == branch, "Undo mastery")
	check(promotions == 86, "Both masteries of every family")


func _profile(family: int, form: int, row: PackedStringArray) -> void:
	var team := Team.new(107)
	team._deploy(family, Vector2(350, 208))
	var u: Dictionary = team.units.back()
	u.form = form
	u.rank = [1, 2, 3, 2, 3][form]
	var actor := F.new(u.id, u.role, u.pos, u)
	var data := R.card(u)
	var label := "%s / %s " % [row[1], row[3]]
	check(int(row[0]) == family + 1 and R.Roster.GRADES[u.grade] == row[1].to_upper() and (
		R.NAMES[u.role] == row[2].to_upper()), label + "family")
	check(actor.name == row[3].to_upper() and u.rank == int(row[4]), label + "name and rank")
	check(int(row[9]) == family * 32 and int(row[10]) == form * 32 and (
		int(row[11]) == 32 and int(row[12]) == 32), label + "sprite")
	near(actor.hit, float(row[13]), label + "attack")
	near(actor.interval, float(row[14]), label + "interval")
	var tiles := int(row[15])
	var reach := tiles * 24
	if u.role in [1, 2]:
		reach = (43 if u.role == 1 else 29) + (tiles - 3) * 24
	check(data.reach == tiles and actor.reach == reach, label + "reach")
	check(absf(actor.hit / actor.interval - float(row[16])) < 0.051, label + "DPS")
	check(actor.skill_name == row[17].to_upper() and actor.cooldown_ticks == int(row[18]) * 30,
		label + "skill")
	check(" ".join(data.effect).strip_edges() == row[19].to_upper(), label + "effect")
	check(R.source(u) == (family if family <= 30 else 24 + u.role), label + "source")
	check(R.capacity(u) == [1, 2, 3, 4, 5, 5, 5, 3][u.grade], label + "slot count")
	var text := R.effect(u.role, u.form, u.grade)
	check("GATE" not in text and "POST" not in text and "ROAD" not in text, label + "arena")


func near(current: float, expected: float, label: String) -> void:
	check(is_equal_approx(current, expected), label)


func _migration() -> void:
	var team := FormationFixture.ward_and_bow(101)
	var old := team.snapshot()
	for unit in old.units:
		for key in ["grade", "seals", "tithe", "paid"]:
			unit.erase(key)
	old.units[0].seal = 3
	old.units[0].level = 4
	var file := Checkpoint.new("user://unused-mixed.bin")
	check(file._valid_plan(old), "Accept old single seal")
	team.restore(old)
	check(team.units[0].seals == {3: 4} and team.units[0].grade == 0, "Convert old seal")
	check(team.units[1].seals.is_empty(), "Empty stays empty")
	for pair in [["role", 6], ["grade", 7], ["rank", 2], ["level", 5], ["seal", 31],
			["id", 2], ["pos", Vector2(INF, 0)], ["seals", {3: 4, 4: 1}], ["seals", {3: 6}]]:
		var invalid := team.snapshot()
		invalid.units[0][pair[0]] = pair[1]
		check(not file._valid_plan(invalid), "Reject invalid " + pair[0])


func _replace() -> void:
	var team := FormationFixture.ward_and_bow(102)
	team.units.clear()
	team._deploy(6, Vector2(350, 196))
	for i in 3:
		team._deploy(i, Vector2(270, 160 + 40 * i))
	check(not team.combine(4, 3, 1), "Different grades do not promote")
	check(team.combine(4, 3, Team.ABSORB), "Absorb first")
	check(team.combine(5, 3, Team.ABSORB), "Absorb second")
	check(not team.combine(6, 3, Team.ABSORB), "Cannot silently drop either seal")
	check(not team.combine(6, 3, Team.ABSORB, 9), "Unknown replacement refused")
	check(team.combine(6, 3, Team.ABSORB, 0), "Replace only chosen slot")
	check(team.units[0].seals == {1: 1, 2: 1}, "Other slot preserved")
	team.undo()
	check(team.units[0].seals == {0: 1, 1: 1} and team.units.size() == 2, "Undo replacement")


func _overlap() -> void:
	var b := B.new(1, FormationFixture.ward_and_bow(103).units)
	var enemy := b.enemies[0]
	F.extend(enemy.slows, 15, 4)
	F.extend(enemy.slows, 15, 1)
	B.Skills.status(enemy.slows, 30, 2)
	check(F.strongest(enemy.slows) == 30, "Stronger slow wins")
	enemy.advance(2)
	check(F.strongest(enemy.slows) == 15, "Weaker slow still present")
	enemy.advance(2)
	check(F.strongest(enemy.slows) == 0, "Both slows expired")
	var hp := enemy.hp
	B.Skills.ignite(b.allies[0], enemy, 2, 3, 1)
	B.Skills.ignite(b.allies[1], enemy, 5, 1, 2)
	for damage in [5, 7, 9]:
		for i in 30:
			B.Skills.fire_damage(b, enemy)
		check(is_equal_approx(enemy.hp, hp - damage), "Strongest remaining burn")
	check(not enemy.burning(), "Burns expire")


func _party() -> Team:
	var team := FormationFixture.ward_and_bow(104)
	team.units.clear()
	var positions := [Vector2(425, 205), Vector2(320, 165), Vector2(325, 238),
		Vector2(370, 204), Vector2(410, 255)]
	for i in 5:
		team._deploy([39, 37, 30, 36, 27][i], positions[i])
		var u: Dictionary = team.units.back()
		u.form = [2, 4, 4, 2, 2][i]
		u.rank = 3
		u.seals = [{2: 2, 8: 1}, {0: 4, 11: 5, 21: 1, 26: 2, 29: 3}, {7: 1, 15: 1, 30: 3},
			{6: 1, 23: 1}, {9: 3, 12: 1}][i]
		u.seal = u.seals.keys().back()
		u.level = u.seals[u.seal]
	return team


func _campaign(level: int) -> void:
	var team := _party()
	team.difficulty = level
	for wave in range(1, 13):
		check(team.wave == wave and team.start(), "Start wave %d" % wave)
		var battle := team.battle
		if not battle:
			return
		battle.advance(1)
		check(team.ring(battle.allies[1].group), "Ring with living allies")
		battle.advance(2)
		if wave in [1, 4, 8, 12]:
			_replay(team)
		battle.advance(90)
		check(battle.outcome == B.WIN and battle.pending() == 0, "Clear wave %d" % wave)
		if battle.outcome != B.WIN:
			return
		victories += 1
		if wave < 12:
			check(team.advance(), "Advance to next wave")
			if wave % 4 == 0:
				check(team.units[1].tithe == 0 and not team.units[1].paid, "New chapter")
	check(not team.advance(), "Final wave ends campaign")


func _replay(team: Team) -> void:
	var file := Checkpoint.new("user://mixed-%d.bin" % Time.get_ticks_usec())
	check(file.save(team, true), "Write active battle")
	var copy := file.resume_run()
	if not copy.battle:
		check(false, "Resume active battle")
		return
	check(copy.units == team.units and copy.battle.paused, "Restore every seal and form paused")
	copy.battle.paused = false
	for b in [team.battle, copy.battle]:
		b.advance(4)
	check(team.battle.tick == copy.battle.tick and team.battle.defeated == copy.battle.defeated,
		"Fixed step replay")
	for i in team.battle.allies.size():
		var a := team.battle.allies[i]
		var other := copy.battle.allies[i]
		check(a.hp == other.hp and a.pos == other.pos and a.casts == other.casts and (
			a.tithe == other.tithe and a.singers == other.singers), "Same ally after resuming")
