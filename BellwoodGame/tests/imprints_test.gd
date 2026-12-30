extends SceneTree
## Use the independent Preview table for each of the 155 imprint powers.
const Team := preload("res://arena/company.gd")
const FormationFixture := preload("res://tests/formation_fixture.gd")
const B := preload("res://arena/battle.gd")
const F := B.Fighter
const Marks := preload("res://game/imprint_catalog.gd")
var team: Team
var b: B
var a: F
var helper: F
var t: F
var other: F
var id := 0
var level := 1
var value := 0.0
var failures := 0


func check(condition: bool, tag: String) -> void:
	if not condition:
		failures += 1
		push_error("Imprint %02d lv %d / %s" % [id + 1, level, tag])


func near(observed: float, wanted: float, tag: String) -> void:
	check(absf(observed - wanted) < 0.0001, "%s %.4f wanted %.4f" % [tag, observed, wanted])


func _initialize() -> void:
	var csv := FileAccess.open("res://tests/fixtures/preview_imprints.csv", FileAccess.READ)
	csv.get_csv_line()
	var count := 0
	for i in 31:
		id = i
		var r := csv.get_csv_line()
		var m: Dictionary = Marks.CATALOG[i]
		check(m.name == r[1].to_upper() and m.source == r[3].to_upper(), "Identity")
		check(m.trigger == r[4].to_upper() and m.stat == r[5].to_upper(), "Trigger")
		var text := Team.Rules.seal_trigger(id) + " " + Team.Rules.seal_info(id, 1)
		check("GATE" not in text and "POST" not in text and "ROAD" not in text, "Arena wording")
		check(Team.Rules.Roster.GRADES[m.grade] == r[2].to_upper(), "Grade")
		check(int(r[13]) == (id % 6) * 24 and int(r[14]) == floori(id / 6.0) * 24, "Atlas")
		for lv in range(1, 6):
			level = lv
			value = float(r[6 + lv])
			_fixture()
			_exercise()
			count += 1
	_boundaries()
	print("Imprint levels ", count, "/155 / failures = ", failures)
	quit(1 if failures else 0)


func _fixture() -> void:
	team = FormationFixture.ward_and_bow(128)
	team.wave = 10
	team.get_unit(1).role = 0
	team.get_unit(1).pos = Vector2(280, 160)
	team.get_unit(2).pos = Vector2(360, 233)
	for j in level:
		team._deploy(id, Vector2(455, 255))
		check(team.combine(team.units.back().id, 1, -1), "Absorb")
	if level == 5:
		team._deploy(id, Vector2(455, 255))
		check(not team.combine(team.units.back().id, 1, -1), "Reject sixth")
		team.retire(team.units.back().id)
	team.start()
	b = team.battle
	b._cursor = b.arrivals.size()
	b.enemies.clear()
	a = b.allies[0]
	helper = b.allies[1]
	near(a.value(id), value, "Level power")
	t = _foe(400, 160)
	other = _foe(426, 160)


func _foe(x: int, y: int) -> F:
	b._summon(0, Vector2(x, y))
	var foe := b.enemies.back() as F
	foe.hp = 1000
	foe.max_hp = 1000
	return foe


func _shot(number: int) -> float:
	a.shots = number - 1
	var hp := t.hp
	a.begin_attack(t, 0)
	b._attack(a, t)
	return hp - t.hp


func _at(when: int) -> void:
	b.tick = when
	a.reach = a.base_reach
	b.imprints.tick(b)


func _exercise() -> void:
	var damage := 8.0 * value / 100
	match id:
		0:
			near(_shot(2), 8, "No early echo")
			near(_shot(3), 8 + damage, "Double Nock")
		1, 3:
			if id == 3:
				t.armor = 50
				other.armor = 80
			_shot(1)
			near(1000 - other.hp, damage if id == 1 else damage / 2, "Secondary armor")
		2:
			near(_shot(1), 8, "No early hit")
			near(_shot(2), 8 + damage, "Knot")
		4:
			b._damage(a, other, 1000)
			near(_shot(1), 8 + damage, "Brook")
			near(_shot(2), 8, "One charge")
		5:
			for i in range(1, 7):
				a.cooldown = 0
				_shot(i)
				near(a.cooldown, a.interval / (1.0 + mini(i, 4) * value * 0.01), "Stacks")
		6:
			_shot(3)
			var hp := t.hp
			b.restore(other, t, 5)
			near(t.hp - hp, 5 * (1 - value / 100), "Suppression")
			near(t.penalties[int(value)], 3, "Refresh")
		7:
			_shot(4)
			near(t.pos.x, 400 + value * 30, "Displace")
		8:
			_shot(5)
			near(t.root, value, "Stop")
		9:
			t.armor = 80
			_shot(3)
			var before := t.hp
			for i in 90:
				B.Skills.fire_damage(b, t)
			near(before - t.hp, value * 3, "Armor-free burn")
		10:
			team.ring(0)
			b.tick = int(30 * value)
			near(b._damage(t, helper, 4), 0, "Last shield tick")
			near(b._damage(t, helper, 4), 4, "Once")
		11:
			a.hp -= 20
			for i in int(value) - 1:
				b._damage(a, _foe(500, 160), 1000)
			near(a.hp, a.max_hp - 20, "Before threshold")
			b._damage(a, other, 1000)
			near(a.hp, a.max_hp - 10, "Tithe")
			check(a.paid, "Claim once")
		12:
			var last := _foe(475, 160)
			_shot(4)
			near(1000 - last.hp, damage, "Two hops")
			near(1000 - other.hp, damage, "First hop")
		13:
			_shot(1)
			near(t.flee, value, "Retreat")
			b._act(t)
			check(t.pos.x > 400, "Movement")
			t.flee = 0
			_shot(2)
			near(t.flee, 0, "First only")
		14:
			b._damage(a, t, 1000)
			near(1000 - other.hp, damage, "Death blast")
		15:
			_shot(3)
			near(other.slows.get(int(value), 0), 2, "Nearby slow")
			near(t.slows.get(int(value), 0), 2, "Target slow")
		16:
			_at(1)
			near(a.reach, a.base_reach + 48, "Range")
			near(_shot(1), 8 + damage, "Water")
			_at(121)
			near(_shot(2), 8, "Water ends")
		17:
			t.hp = 8 + value * 10
			_shot(1)
			check(t.hp == 0, "Execute threshold")
		18:
			_shot(6)
			near(t.root, 1, "Hold")
			_at(29)
			near(other.hp, 1000, "Before release")
			_at(30)
			near(1000 - other.hp, damage, "At release")
		19:
			t.armor = 50
			_shot(1)
			var before := t.hp
			helper.begin_attack(t, 0)
			b._attack(helper, t)
			near(before - t.hp, 4 + damage / 2, "Mirror once after armor")
		20:
			var south := _foe(400, 250)
			team.ring(0)
			near(1000 - t.hp, damage, "Upper")
			near(1000 - south.hp, damage, "Lower")
			near(t.root, 0.5, "Brief root")
			near(other.hp, 1000, "Leaders only")
		21:
			var fourth := _foe(460, 160)
			_foe(430, 160)
			_foe(440, 160)
			_shot(5)
			near(1000 - other.hp, damage, "Shower")
			near(fourth.hp, 1000, "Maximum three")
		22:
			b._damage(t, helper, 15)
			near(helper.hp, helper.max_hp - 5, "Restore")
			near(b._haste(a), value * 0.01, "Spring")
			b.tick = 120
			near(b._haste(a), 0, "Spring expires")
		23:
			near(_shot(1), 8, "Before ring")
			team.ring(0)
			near(_shot(2), 8 + damage, "Mirror Chime")
		24:
			var lower := _foe(300, 248)
			_shot(8)
			near(lower.root, value, "Across rows")
			near(other.root, 0, "Too far")
		25:
			team.ring(0)
			for i in range(1, 6):
				_at(150 + 30 * i)
			near(1000 - t.hp, 4 * damage, "After ring")
		26:
			_at(1)
			near(t.breaks.get(int(value), 0), 179.0 / 30.0, "Break on new arrival")
			t.breaks.clear()
			_at(180)
			check(t.breaks.is_empty(), "Break window ends")
		27:
			other.pos.x = 468
			team.ring(0)
			near(1000 - other.hp, damage, "Giant east")
			near(1000 - t.hp, damage, "Giant center")
		28:
			var away := _foe(345, 244)
			_at(29)
			near(t.hp, 1000, "No early rain")
			_at(30)
			near(1000 - t.hp, damage, "Salt")
			near(away.hp, 1000, "Different row")
		29:
			for i in 3:
				b._damage(a, _foe(500, 160), 1000)
			for i in range(1, 7):
				_at(i * 30)
			near(1000 - t.hp, 10 * damage, "Exactly two singers for five hits")
		30:
			_shot(3)
			near(t.shrink, 3, "Shrink")
			near(t.slows.get(int(value), 0), 3, "Slow")
			near(t.penalties.get(100, 0), 1, "No healing")


func _boundaries() -> void:
	for i in [7, 8, 13, 17, 18, 24]:
		id = i
		value = Team.Rules.seal_value(i, 5)
		_fixture()
		t.boss = true
		t.hp = 20
		t.stage = 2
		a.reach = 500
		_shot(120)
		check(t.root == 0 and t.flee == 0 and t.pos.x == 400 and t.hp > 0, "Boss immune")
	id = 11
	value = 6
	_fixture()
	b._damage(a, t, 1000)
	b.outcome = B.WIN
	team.advance()
	team.start()
	check(team.battle.allies[0].tithe == 1, "Tithe progress across waves")
	id = 10
	value = 6
	_fixture()
	team.ring(1)
	near(b._damage(t, a, 4), 4, "Non-ringing group ineligible")
