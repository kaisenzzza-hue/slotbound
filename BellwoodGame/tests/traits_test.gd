extends SceneTree
## Expectations come from Preview's CSV and independent attack scenarios.
const Team := preload("res://arena/company.gd")
const T := Team.Traits
const B := Team.Battle
const F := B.Fighter
var failures := 0
var cases := 0
var current := 0
var b: B
var a: F
var t: F
var team: Team


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("T%02d %s" % [current, message])


func near(actual: float, expected: float, message := "value") -> void:
	check(absf(actual - expected) < 0.001,
		"%s expected %.4f got %.4f" % [message, expected, actual])


func _initialize() -> void:
	var file := FileAccess.open("res://tests/fixtures/preview_traits.csv", FileAccess.READ)
	file.get_csv_line()
	for id in range(1, 32):
		current = id
		var row := file.get_csv_line()
		_metadata(row)
		for index in int(row[7]):
			var n := float(row[8 + index].trim_prefix("+").get_slice(" ", 0).trim_suffix(
				"%").trim_suffix("s"))
			near(T.number(id, index), n, "numeric conversion")
			if id in [7, 8, 9]:
				_consumed(id, index, int(n))
			else:
				_make(id, index)
				_case(id, n)
			cases += 1
	check(cases == 119, "Expected 119 effects")
	_boundaries()
	print("Preview 31 profiles / ", cases, " trait values / failures = ", failures)
	quit(1 if failures else 0)


func _metadata(row: PackedStringArray) -> void:
	var card: Dictionary = T.CATALOG[current - 1]
	check(current == int(row[0]) and card.name == row[1].to_upper(), "name")
	check(T.RARITIES[card.grade] == row[2].to_upper(), "rarity")
	check(card.source == row[3].to_upper() and card.limited == (row[4] != "All"), "eligibility")
	check(row[5].to_upper() == card.trigger and row[6].to_upper() == card.stat, "trigger and stat")
	check(card.values.size() == int(row[7]), "value count")
	for i in card.values.size():
		check(card.values[i] == row[8 + i].to_upper(), "display value")
		check("@" not in T.effect(current, i), "template substitution")
	check((current - 1) % 8 * 24 == int(row[15]) and floori((current - 1) / 8.0) * 24 == (
		int(row[16])) and row[17] == "24" and row[18] == "24", "art cell")
	for grade in 8:
		for slot in 3:
			var stage := "Recruit" if slot == 0 else "Promotion"
			var allowed := row[3] in ["Either", stage] and (grade < 3 or row[4] == "All")
			var why := T.reason({"grade": grade, "rank": 3}, slot, current, 0)
			check(allowed == why.is_empty(), "grade %d / slot %d" % [grade, slot])


func _make(id: int, index: int, wave := 1, extra := 0) -> void:
	team = Team.new(44)
	team.wave = 4 if id == 30 else wave
	var u := team.units[0]
	u.pos = Vector2(300, 180)
	u.role = 0
	u.form = 3
	u.rank = 2
	var promotion := id in [19, 20, 21, 24, 25, 26, 27, 28, 31]
	check(team.learn(1, int(promotion), id, index), "learn badge")
	for i in extra:
		team._deploy(0, Vector2(368 + i * 40, 180))
	_start()


func _start() -> void:
	check(team.start(), "start")
	b = team.battle
	a = b.allies[0]
	b.enemies.clear()
	b.arrivals.clear()
	b._cursor = 0
	t = _foe(360, 180)
	a.hit = 100
	a.interval = 1


func _foe(x: int, y: int, hp := 1000.0) -> F:
	b._summon(0, Vector2(x, y))
	var f: F = b.enemies.back()
	f.max_hp = hp
	f.hp = hp
	return f


func _shot(target: F = null) -> float:
	var foe := target if target else t
	a.cooldown = 0
	var before := foe.hp
	a.begin_attack(foe, b._haste(a))
	b._attack(a, foe)
	return before - foe.hp


func _kills(count: int) -> void:
	for i in count:
		_shot(_foe(365, 180, 1))


func _case(id: int, v: float) -> void:
	match id:
		1: near(_shot(), 100 + v)
		2:
			b.tick = int(30 * v) - 1
			near(b._damage(t, a, 5), 0)
			near(b._damage(t, a, 5), 5)
			a.badges.oak_ready = true
			b.tick += 1
			near(b._damage(t, a, 5), 5, "expired")
		3:
			_shot()
			near(a.cooldown, 1.0 / (1 + v / 100.0))
		4:
			near(_shot(), 100 + v)
			near(_shot(), 100)
		5:
			b.arrivals.append({"kind": 0, "second": 5})
			near(_shot(), 100)
			b.arrivals.clear()
			near(_shot(), 100 + v)
			_foe(400, 180)
			near(_shot(), 100)
		6:
			b._damage(t, a, 999)
			near(a.hp, 1)
			b.tick = 29
			b.traits.finish_tick(b)
			near(a.hp, 1)
			b.tick = 30
			b.traits.finish_tick(b)
			near(a.hp, 0)
		10:
			_kills(5)
			near(_shot(), 100)
			_kills(1)
			near(_shot(), 102)
			_kills(31)
			near(_shot(), 110)
		11:
			near(_shot(), 100)
			t.root = 1
			t.slows[40] = 2
			t.marks[0] = 1
			near(_shot(), 100 + v)
		12:
			_kills(int(v) - 1)
			check(b.traits.reward(b) == 0, "below threshold")
			_kills(1)
			check(b.traits.reward(b) == 1, "earned mark")
			_kills(int(v) * 2)
			check(b.traits.reward(b) == 2, "chapter cap")
		13:
			_kills(2)
			near(b._haste(a), v * 0.01)
			b.tick = 119
			_kills(1)
			b.tick = 238
			near(b._haste(a), v * 0.01)
			b.tick = 239
			near(b._haste(a), 0)
		14:
			near(a.reach, 96)
			near(_shot(), 100 + v)
		15:
			a.hp = a.max_hp * 0.30
			near(_shot(), 100 + v)
			b.restore(a, a, 2)
			near(_shot(), 100)
		16:
			b.tick = 89
			near(_shot(), 100)
			b.tick = 90
			near(_shot(), 100 + v)
			b.tick = 750
			near(_shot(), 100 + 5 * v)
		17: near(_shot(), 100 + v * 2)
		18:
			a.hp = 20
			_kills(int(v) - 1)
			near(a.hp, 20)
			_kills(int(v) + 1)
			near(a.hp, 20 + a.max_hp * 0.1)
		_: _advanced(id, v)


func _advanced(id: int, v: float) -> void:
	match id:
		19:
			near(a.reach, 144)
			near(_shot(), 100 + v)
		20:
			var edge := _foe(280, 180)
			_foe(299, 180)
			check(b._target(a) == edge, "prefer far west")
			near(_shot(edge), 100 + v)
			near(_shot(), 100)
		21:
			a.shots = 3
			_shot()
			near(a.cooldown, 1)
			_shot()
			near(a.cooldown, 1.0 - v * 0.01)
			_active_cast(21, v)
		22:
			check(team.ring(a.group), "ring")
			b.tick = 149
			b.traits.finish_tick(b)
			near(_shot(), 100)
			b.tick = 150
			b.traits.finish_tick(b)
			b.traits.finish_tick(b)
			near(_shot(), 103)
		23:
			_foe(315, 180, 20)
			var weak := _foe(390, 180, 3)
			check(b._target(a) == weak, "lowest current HP")
			weak.hidden = true
			check(b._target(a) != weak, "hidden")
		24:
			near(_shot(), 80)
			near(a.cooldown, 1 / 1.35)
		25:
			near(a.reach, 168)
			near(_shot(), 112)
			team.ring(a.group)
			b.advance(B.STEP)
			check(not a.coverage, "no bell extension")
		26:
			_kills(1)
			near(a.cooldown, 1.0 - v * 0.01)
			_active_cast(26, v)
		27:
			t.armor = 40
			near(_shot(), 132 * 0.75)
		28:
			near(_shot(), 120)
			a.hp = a.max_hp * 0.5
			b.advance(B.STEP)
			near(a.reach, 168)
			near(b._haste(a), 0.25)
			near(_shot(), 100)
			b.restore(a, a, 5)
			b.advance(B.STEP)
			near(a.reach, 120)
			near(_shot(), 120)
		29:
			_foe(370, 180)
			_foe(390, 180)
			near(_shot(), 100)
			_foe(410, 180)
			near(_shot(), 100 + v)
		30:
			near(_shot(), 100 + v)
			b.wave = 5
			near(_shot(), 100)
		31: _books()
		_: check(false, "uncovered trait")


func _active_cast(id: int, v: float) -> void:
	team = Team.new(4)
	var u := team.units[0]
	u.role = 3
	u.grade = 1
	u.form = 1
	u.rank = 2
	check(team.learn(1, 1, id, T.CATALOG[id - 1].values.find("%d%%" % int(v))), "cast learn")
	_start()
	t.hp = 1
	_foe(366, 180, 1)
	_foe(361, 185, 1)
	_shot()
	check(a.casts == 1 and a.kills == 3, "one cast three defeats")
	var ticks := roundi(120 * v * 0.01)
	check(a.next_skill == 120 - ticks, "single refund or cooldown reduction")


func _consumed(id: int, index: int, v: int) -> void:
	team = Team.new(91)
	team._deploy(0, Vector2(300, 170))
	check(team.learn(2, 0, id, index), "learn consumption")
	check(team.combine(2, 1, -1), "absorb")
	_start()
	if id == 7:
		# Absorbing the Bow also adds a distinct 30% echo every third shot.
		for i in range(1, v + 2):
			near(_shot(), (125 if i <= v else 100) + (30 if i % 3 == 0 else 0))
	elif id == 8:
		check(b.traits.reward(b) == v, "banked marks")
	else:
		check(b.traits.bank.seed == v and b.traits.reward(b) == int(v == 100), "banked percent")
	var before := team.marks
	b.outcome = B.WIN
	check(team.advance(), "advance")
	near(team.marks - before, 2 + (v if id == 8 else int(id == 9 and v == 100)))
	check(team.trait_bank.get("seed", 0) == (v % 100 if id == 9 else 0), "fraction")
	check(not team.units[0].has("ration"), "expired ration")


func _books() -> void:
	team = Team.new(91)
	team.units[0].rank = 2
	team.units[0].form = 1
	team.units[0].role = 1
	check(team.learn(1, 1, 31, 0), "Many Crafts")
	for id in range(47, 55):
		team.units[0].role = 0 if id == 49 else 1
		team.pouch.append(id)
		team.levels[id] = 3 if id < 53 else 1
		check(team.trade("equip", id, 1) == (id < 53), "training %d" % id)
		if id < 53:
			team._deploy(0, Vector2(410, 240))
			team.start()
			b = team.battle
			a = b.allies[0]
			t = _foe(480, 254)
			match id:
				47:
					b.FX.on_hit(b, a, t)
					near(b.FX.ignore_armor(a, t), 10)
				48: near(b._haste(a), 0.14)
				49:
					t.role = 1
					near(b.FX.primary(b, a, t), 14 * 1.16)
				50: near(a.hit, 17.5 * 1.12)
				51:
					t.role = 1
					a.apply_skill(t, true)
					near(t.slows.get(28, 0), 1.8)
				52: near(b._haste(b.allies[1]), 0.11)
			team.battle = null
			team.units.pop_back()
			check(team.trade("remove", id), "remove")
		team.pouch.clear()
		team.levels.clear()


func _boundaries() -> void:
	for id in [17, 19, 27]:
		current = id
		_make(id, 0, 1, 2)
		near(_shot(), 100, "full row / duplicate class")
		near(a.reach, 120)
	_make(6, 0)
	b._damage(t, a, 999)
	_kills(1)
	b.tick = 31
	b.traits.finish_tick(b)
	near(a.hp, 1)
	b._damage(t, a, 999)
	near(a.hp, 0)
	_make(2, 1)
	t.boss = true
	near(b._damage(t, a, 5), 5)
	_make(22, 0, 1, 1)
	team.ring(a.group)
	b._damage(t, b.allies[1], 9999)
	b.tick = 150
	b.traits.finish_tick(b)
	near(_shot(), 100)
	_make(10, 0)
	for i in 6:
		b._damage(a, _foe(340, 180, 1), 99, true)
		b._damage(a, _foe(340, 180, 1), 99, false, true)
	near(_shot(), 100)
