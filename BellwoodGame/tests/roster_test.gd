extends SceneTree
## Public family numbers are one-based. Column 31 is Moth.
const Team := preload("res://arena/company.gd")
const Fixture := preload("res://tests/formation_fixture.gd")
const Roster := preload("res://game/unit_roster.gd")
const File := preload("res://arena/run_file.gd")
const Marks := preload("res://game/imprint_catalog.gd")
const F := Team.Battle.Fighter
const CLASSES := ["BOW", "PIKE", "WARD", "SPARK", "TIDE", "BELL", "MOTH"]
var failures := 0
var seen := {}
var timed := 0


func check(ok: bool, tag: String) -> void:
	if not ok:
		failures += 1
		push_error(tag)


func _initialize() -> void:
	var csv := FileAccess.open("res://tests/fixtures/preview_roster.csv", FileAccess.READ)
	csv.get_csv_line()
	for column in 43:
		for form in 5:
			_record(column, form, csv.get_csv_line())
		_promote(column, 1)
		_promote(column, 3)
	check(timed == 120, "Timed count")
	for grade in 8:
		_roll(grade)
	check(seen.size() == 43, "Every family was awarded by the reel")
	_seals()
	_save()
	print("215 forms, ", timed, " timed / 86 mastery paths / ", seen.size(),
		" families rolled / failures = ", failures)
	quit(1 if failures else 0)


func _record(column: int, form: int, r: PackedStringArray) -> void:
	var t := Team.new(1)
	t._deploy(column, Vector2(260, 160))
	var u: Dictionary = t.units.back()
	u.form = form
	u.rank = int(r[4])
	var info := Team.Rules.card(u)
	var tag := "Family %d form %d / " % [column + 1, form]
	check(int(r[0]) == column + 1 and Roster.GRADES[u.grade] == r[1].to_upper(), tag + "grade")
	check(CLASSES[u.role] == r[2].to_upper() and info.name == r[3].to_upper(), tag + "class")
	check(int(r[9]) == column * 32 and int(r[10]) == form * 32, tag + "atlas")
	check(u.rank == [1, 2, 3, 2, 3][form], tag + "rank")
	var f := F.new(3, u.role, u.pos, u)
	check(f.hit == float(r[13]) and is_equal_approx(f.interval, float(r[14])), tag + "stats")
	var tiles := int(r[15])
	var px := tiles * 24
	if u.role in [1, 2]:
		px = (43 if u.role == 1 else 29) + (tiles - 3) * 24
	check(info.reach == tiles and f.reach == px, tag + "reach")
	check(absf(f.hit / f.interval - float(r[16])) <= 0.051, tag + "DPS")
	check(f.skill_name == r[17].to_upper() and f.cooldown_ticks == int(r[18]) * 30, tag + "skill")
	check(" ".join(info.effect).strip_edges() == r[19].to_upper(), tag + "text")
	if f.cooldown_ticks > 0:
		timed += 1
	var source: int = column if column < 31 else 24 + u.role
	check(Team.Rules.source(u) == source, tag + "donation")
	check(Team.Rules.capacity(u) == [1, 2, 3, 4, 5, 5, 5, 3][u.grade], tag + "capacity")
	var family: Array = Roster.FAMILIES[column]
	for i in 2:
		if not r[7 + i].is_empty():
			check(r[7 + i].to_upper() == family[u.rank + i * 2].name, tag + "next form")


func _promote(column: int, branch: int) -> void:
	var t := Fixture.ward_and_bow(15)
	t.wave = 9
	for i in 4:
		t.reserve.append(column)
		check(t.place(column, Vector2(250 + 45 * i, 155)), "Place")
	var dest := t.get_unit(3)
	dest.seal = 0
	dest.level = 3
	dest.gear.append(4)
	t.levels[4] = 1
	check(t.combine(4, 3, branch) and t.combine(6, 5, 4 - branch), "Opposite branches")
	check(t.choices(5, 3).has(branch + 1), "Receiver branch")
	check(t.combine(5, 3, branch + 1), "Mastery")
	check(dest.rank == 3 and dest.form == branch + 1 and Team.Rules.family_of(dest) == column,
		"Grade fixed through promotion")
	check(dest.seal == 0 and dest.level == 3 and t.owner(4) == 3, "Inherit receiver loadout")
	check(t.start() and t.battle.allies.back().skill_id == column * 5 + branch + 1, "Deployed")


func _roll(grade: int) -> void:
	var wave: int = [1, 2, 3, 4, 5, 7, 9, 3][grade]
	for seed_id in 120:
		var t := Team.new(seed_id)
		if grade:
			t.wave = wave - 1
			check(not t.select_grade(grade), "Early lock")
			t.wave = wave
			check(t.select_grade(grade), "Unlocked")
		check(t.pull() and t.supplies == 3, "Exactly one charge")
		var result := t.snapshot()
		for family in t.grid:
			if grade == 7:
				check(family == 30 or family in range(6), "Special pool")
			else:
				var offset: int = [0, 6, 12, 18, 24, 31, 37][grade]
				check(family in range(offset, offset + 6), "Grade pool")
		for family in t.reserve:
			seen[family] = true
		t.undo()
		check(t.pull() and t.snapshot() == result, "Reproducible reel")
		if t.can_shift:
			check(t.nudge(2) and File.new()._valid_plan(t.snapshot()), "Nudged grade")


func _seals() -> void:
	var t := Fixture.ward_and_bow(1)
	t.wave = 10
	t._deploy(37, Vector2(260, 155))
	for family in [1, 6, 12, 18, 24]:
		t._deploy(family, Vector2(320, 155))
		check(t.combine(t.units.back().id, 3, -1), "Fill sockets")
	var receiver := t.get_unit(3)
	check(receiver.seals.size() == 5 and receiver.seals.has(24), "Five independent seals")
	t._deploy(31, Vector2(320, 155))
	check(t.combine(t.units.back().id, 3, -1) and receiver.seals[24] == 2, "Mythic shared seal")
	t._deploy(30, Vector2(320, 155))
	var donor: int = t.units.back().id
	var before := t.snapshot()
	check(not t.combine(donor, 3, -1) and before == t.snapshot(), "Explicit replacement")
	check(t.combine(donor, 3, -1, 6) and receiver.seals.has(30) and not receiver.seals.has(6),
		"Replace selected slot only")
	t.undo()
	check(t.snapshot() == before, "Full undo")
	check(t.choices(2, 3) == [-1], "No mixed-grade promotion")
	check(t.start() and t.battle.allies[2].seals.size() == 5, "Deploy full imprint set")
	check(not t.select_grade(2), "Lock reel in combat")


func _save() -> void:
	var t := Fixture.ward_and_bow(1261)
	t.wave = 9
	t.select_grade(6)
	t.pull()
	t._deploy(42, Vector2(260, 155))
	t._deploy(30, Vector2(320, 155))
	t.combine(4, 3, -1)
	t._deploy(6, Vector2(320, 155))
	t.combine(5, 3, -1)
	t.get_unit(3).form = 4
	t.get_unit(3).rank = 3
	var f := File.new("user://family-%d.bin" % Time.get_ticks_usec())
	check(f.save(t), "Write")
	var copy := File.new(f.path).resume_run()
	check(copy.snapshot() == t.snapshot() and copy.can_undo(), "Roster restore")
	t.start()
	t.battle.advance(1.5)
	t.ring(0)
	t.battle.advance(1.0)
	check(f.save(t), "Battle checkpoint")
	copy = File.new(f.path).resume_run()
	check(copy.battle.paused and copy.battle.allies[2].casts == t.battle.allies[2].casts,
		"Recreate timers")
	copy.battle.paused = false
	copy.battle.advance(91)
	t.battle.advance(91)
	check(copy.battle.tick == t.battle.tick and copy.battle.allies[2].damage ==
		t.battle.allies[2].damage, "Same combat outcome")
	var old := Fixture.ward_and_bow(4).snapshot()
	old.erase("reel_grade")
	for u in old.units:
		for key in ["seals", "grade", "tithe", "paid"]:
			u.erase(key)
	old.units[1].seal = 3
	old.units[1].level = 5
	check(f._valid_plan(old), "Former single imprint layout accepted")
	copy = Team.new()
	copy.restore(old)
	check(copy.units[1].seals == {3: 5} and copy.reel_grade == 0, "Old seal migrated")
	for suffix in ["", ".prev"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f.path + suffix))
