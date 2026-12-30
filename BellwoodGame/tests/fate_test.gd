extends SceneTree
## One positive and one unmet objective per original CSV ID, with controlled waves.
const Team := preload("res://arena/company.gd")
const FormationFixture := preload("res://tests/formation_fixture.gd")
const Fate := preload("res://arena/fate.gd")
const Save := preload("res://arena/run_file.gd")
const B := preload("res://arena/battle.gd")
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	var file := FileAccess.open("res://tests/fixtures/preview_fate.csv", FileAccess.READ)
	file.get_csv_line()
	for id in 15:
		var r := file.get_csv_line()
		var d: Dictionary = Fate.CATALOG[id]
		check(r[1].to_upper() == d.name and d.goal == int(r[8]) and d.due == int(r[7])
			and Fate.RARITIES[d.grade] == r[6].to_upper() and int(r[15]) == d.value,
			"Fate source " + str(id))
		for ok in [false, true]:
			_case(id, int(r[3]), ok)
	_edges()
	print("15 Fate Stones / 30 cases plus claims, deadlines, saves / failures = ", failures)
	quit(1 if failures else 0)


func _formation(t: Team, id: int) -> void:
	match id:
		0, 5, 7, 8:
			if id == 5:
				t.units[1].pos = Vector2(374, 245)
			t._deploy(0 if id == 7 else 4, Vector2(360, 155))
		1, 10:
			for u in t.units:
				u.rank = 2
				u.form = 1
		14:
			for role in [1, 3, 4, 5]:
				t._deploy(role, Vector2(240 + 44 * role, 155))


func _events(b: B, id: int, ok: bool) -> void:
	if id in [4, 12] and not ok:
		b.allies[1].hp = 0
	if id == 11:
		b.cores.ring(b, 0)
		b.tick = 1 if ok else 151
	var count: int = [0, 0, 2, 6, 0, 0, 3, 0, 0, 4, 0, 3, 0, 3, 0][id]
	var kind: int = [0, 0, 2, 0, 0, 0, 1, 0, 0, 4, 0, 0, 0, 6, 0][id]
	for i in count:
		b._summon(kind, Vector2(490 if ok else 329, 155 + (i % 3) * 45))
		var foe := b.enemies.back() as B.Fighter
		if ok and id == 2:
			foe.breaks[10] = 2
		if ok and id == 3:
			foe.slows[35] = 2
		b._damage(b.allies[0], foe, 500)


func _case(id: int, wave: int, ok: bool) -> void:
	var t := FormationFixture.ward_and_bow(9)
	t.wave = wave
	check(t.track(id) and t.fate.pick == id, "Track stone")
	if ok:
		_formation(t, id)
	var times := 2 if id in [0, 10, 12] else 1
	for i in times:
		t.start()
		check(not t.track(-1), "Cannot change in combat")
		_events(t.battle, id, ok)
		t.battle.outcome = B.WIN
		t.advance()
	check(t.fate.awards.has(id) == ok, "Stone %d completion %s" % [id + 1, ok])
	check(Save.new()._valid_plan(t.snapshot()), "Valid after stone %d" % (id + 1))
	if not ok:
		check(t.fate.pending.is_empty() and t.marks == 3 + 2 * times, "No unearned funds")
		return
	match id:
		0, 2, 3, 11:
			var add: int = {0: 2, 2: 4, 3: 2, 11: 3}[id]
			check(t.marks == 3 + times * 2 + add, "Exact marks")
			check(t.supplies == 4 + times * 2 + (3 if id == 11 else 0), "Supplies")
		7:
			check(t.reserve.is_empty() and t.units.size() == 5 and t.arrivals == 2,
				"Twinseed puts two allies on the field")
			for u in t.units.slice(3):
				check(u.role == 0 and u.grade == 0 and u.rank == 1 and t.room(u.pos, u.id),
					"Twinseed gives two distinct normal Bows")
		1, 8, 10, 14:
			_gift(t, id)
		_:
			_bonus(t, id)


func _gift(t: Team, id: int) -> void:
	var initial := t.snapshot()
	var option := 0 if id in [1, 8] else 9
	if id == 8:
		check(t.fate.choices(t) == [0, 6, 4], "Common offers")
	check(t.claim(option) and not t.claim(option), "Claim once")
	if id == 8:
		check(t.owner(0) == 0 and t.level(0) == 1, "Item in pouch")
	else:
		var u: Dictionary = t.units.back()
		check(u.form == {1: 0, 10: 3, 14: 4}[id] and t.room(u.pos, u.id), "Recruit and branch")
	t.undo()
	check(t.snapshot() == initial, "Undo restores pending gift")
	if id == 8:
		t.levels[0] = 1
		t.pouch.append(0)
		check(0 not in t.fate.choices(t) and t.fate.choices(t).size() == 3, "Skip owned")
		for i in range(1, 8):
			t.pouch.append(i)
			t.levels[i] = 1
		check(not t.claim(t.fate.choices(t)[0]), "Full pouch")
	else:
		while t.units.size() < t.field_limit() + Team.GUESTS:
			t._deploy(0, t._free_spot())
		check(not t.claim(option) and t.fate.pending == [id], "Full field keeps reward")


func _bonus(t: Team, id: int) -> void:
	if id in [12, 13]:
		t.wave = 12
	t.start()
	var b := t.battle
	var a := b.allies[1]
	match id:
		4:
			b._summon(8, Vector2(500, 200))
			check(b._damage(b.enemies.back(), a, 5) == 5, "Boss bypass")
			for i in 3:
				check(b._damage(b.enemies[0], a, 5) == (0 if i < 2 else 5), "Guard")
		5:
			check(t.ring(1) and b.cores.end == 210, "Long ring")
			b.outcome = B.WIN
			t.advance()
			t.start()
			check(t.ring(1) and t.battle.cores.end == 150, "One extended ring")
		6:
			check(is_equal_approx(b._haste(a), 0.2), "Haste")
			b.outcome = B.WIN
			t.advance()
			t.start()
			check(t.battle._haste(t.battle.allies[1]) == 0.0, "Haste expires")
		9:
			var moth: Dictionary = t.units.back()
			check(t.reserve.is_empty() and moth.role == 6 and moth.grade == 7 and moth.rank == 1
				and b.allies.back().id == moth.id, "Special Moth joins the next fight")
			b._summon(6, a.pos + Vector2(25, 0))
			b._summon(6, Vector2(550, 260))
			for m in b.enemies:
				if m.role == 6:
					m.age = 1
			b._step()
			check(not b.enemies[-2].hidden and b.enemies[-1].hidden, "Scout distance")
		12:
			b._summon(10, Vector2(500, 200))
			var boss := b.enemies.back() as B.Fighter
			boss.armor = 0
			check(is_equal_approx(b._damage(a, boss, 10), 13), "Final boss damage")
			b._summon(0, Vector2(500, 200))
			check(b._damage(a, b.enemies.back(), 10) == 10, "No bonus on adds")
		13:
			b._step()
			check(a.reach == Team.Rules.reach(0, 0) + 60, "Final reach")


func _edges() -> void:
	var t := FormationFixture.ward_and_bow(95)
	check(not t.track(3) and t.track(8) and t.track(-1), "Chapter lock and skip")
	t.track(8)
	t._deploy(1, Vector2(450, 200))
	t.start()
	t.battle.outcome = B.WIN
	t.advance()
	check(not t.track(0), "No late choices")
	var file := Save.new("user://fate-%d.bin" % Time.get_ticks_usec())
	check(file.save(t), "Store pending item")
	var restored := Save.new(file.path).resume_run()
	check(restored.fate.snapshot() == t.fate.snapshot(), "Restore pending item")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file.path))
	for i in 3:
		t.start()
		t.battle.outcome = B.WIN
		t.advance()
	check(t.wave == 5 and t.fate.pick == -1 and t.fate.pending == [8], "Carry once")
	t.wave = 9
	t.track(4)
	t.wave = 11
	t.start()
	t.battle.outcome = B.WIN
	t.advance()
	check(not t.fate.awards.has(4), "Expired")
