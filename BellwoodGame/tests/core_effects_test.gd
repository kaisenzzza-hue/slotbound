extends SceneTree
## Independent one-based Preview IDs. No production eligibility or stat helper sets an expectation.
const Team := preload("res://arena/company.gd")
const Fight := preload("res://arena/battle.gd")
const F := Fight.Fighter
const WEST := Vector2(260, 160)
const MID := Vector2(370, 160)
const EAST := Vector2(470, 160)
const LOWER := Vector2(260, 245)
const CENTER := Vector2(370, 206)
const W2 := Vector2(260, 206)
# Values are damage factors before armor, independent of the unit's base attack.
const HITS := {2: 1.25, 4: 1.30, 6: 1.10, 7: 1.15, 9: 1.15, 17: 1.18, 20: 1.32,
	21: 1.40, 23: 1.45, 26: 1.16, 37: 1.08, 41: 1.85, 42: 1.24, 44: 1.45, 45: 1.28,
	46: 1.20, 48: 1.30}
const SPEED := {3: 0.15, 8: 0.25, 14: 0.22, 24: 0.12, 27: 0.26, 35: 0.50,
	36: 0.14, 40: 0.18}
const PIERCE := {13: 12, 21: 40, 35: 20, 38: 10, 44: 15, 48: 10}
var b: Fight
var a: F
var t: F
var failures := 0
var case_id := 0
var positive := true
var checked := {}


func _initialize() -> void:
	for id in range(1, 49):
		case_id = id
		for ok in [true, false]:
			positive = ok
			_encounter(id, ok)
			if id in HITS or id in SPEED or id in PIERCE:
				_standard(id, ok)
			else:
				_special(id, ok)
	check(checked.size() == 96, "All trigger and control cases")
	_stack()
	_timing()
	print("Core combat / ", checked.size(), " paired cases, stack and boundaries / failures = ",
		failures)
	quit(1 if failures else 0)


func check(condition: bool, reason: String) -> void:
	checked[Vector2i(case_id, int(positive))] = true
	if not condition:
		failures += 1
		push_error("Core %02d active=%s / %s" % [case_id, positive, reason])


func near(actual: float, expected: float, reason: String) -> void:
	check(absf(actual - expected) < 0.0001, "%s got %.5f wanted %.5f" % [reason, actual, expected])


func _unit(role: int, point: Vector2, rank := 1) -> Dictionary:
	return {"id": 1, "role": role, "pos": point, "rank": rank, "form": rank - 1,
		"level": 0, "seal": -1, "gear": []}


func _build(units: Array[Dictionary], slots: Array, kind := 0) -> void:
	for i in units.size():
		units[i].id = i + 1
	b = Fight.new(1, units, [], {}, slots)
	a = b.allies[0]
	b.enemies.clear()
	b._cursor = b.arrivals.size()
	t = _foe(450, 160, kind)


func _foe(x: int, y: int, role := 0) -> F:
	b._summon(role, Vector2(x, y))
	var f := b.enemies.back() as F
	f.max_hp = 1000
	f.hp = 1000
	f.armor = 0
	return f


func _encounter(id: int, ok: bool) -> void:
	var units: Array[Dictionary] = [_unit(0, WEST)]
	match id:
		1:
			units[0].pos = WEST if ok else MID
		2, 12:
			units[0].pos = EAST
		3, 13:
			if ok == (id == 3):
				units.append(_unit(2, MID))
		5, 24:
			units.append(_unit(2, EAST))
		7, 29, 47:
			units.append(_unit(1, W2))
			if ok or id != 29:
				units.append(_unit(2 if ok else 1, LOWER))
		8:
			units.append(_unit(2, LOWER, 3 if ok else 2))
		10, 21:
			units.append(_unit(1, MID))
			units.append(_unit(2, EAST))
		11:
			units[0].pos = MID
		14, 20:
			units.append(_unit(2, EAST if ok or id == 20 else MID))
			if id == 20 and not ok:
				units.append(_unit(2, MID))
		15:
			units[0].pos = MID
			units.append(_unit(2, WEST))
			if ok:
				units.append(_unit(1, EAST))
		19:
			units[0].pos = CENTER
		22:
			units.append(_unit(1, MID))
		26:
			if ok:
				units.append(_unit(1, LOWER))
		36:
			units.append(_unit(0 if ok else 1, MID))
		37, 39:
			units[0] = _unit(0, WEST, 1 if ok == (id == 37) else 3)
		38:
			units.append(_unit(2 if ok else 3, MID))
		40:
			units.append(_unit(4, LOWER))
		43:
			units[0] = _unit(3, WEST)
		45:
			units.append(_unit(1, MID if ok else CENTER))
		46:
			units.append(_unit(5 if ok else 2, LOWER))
		48:
			units.append_array([_unit(1, MID), _unit(2, EAST), _unit(3, LOWER),
				_unit(4, CENTER), _unit(5 if ok else 4, Vector2(470, 245))])
	var kind := 1 if id in [12, 18] and ok else 6 if id in [11, 31] else 0
	_build(units, [id - 1], kind)
	if id in [4, 23, 25, 26, 27, 28, 29, 30, 32, 33, 34, 35]:
		b.cores.ring(b, 0)
	elif id in [5, 24]:
		b.cores.ring(b, 2 if id == 5 or ok else 0)
	elif (id == 6 and not ok) or (id == 31 and ok):
		b.cores.ring(b, 0)


func _at(tick: int) -> void:
	b.tick = tick
	for ally in b.allies:
		ally.reach = ally.base_reach
	b.cores.tick(b)


func _shoot() -> float:
	a.cooldown = 0
	a.reach = 600
	var before := t.hp
	b._act(a)
	return before - t.hp


func _standard(id: int, ok: bool) -> void:
	if id in PIERCE or (id == 42 and ok):
		t.armor = 40
	match id:
		2: t.pos.x = 461 if ok else 460
		4: _at(91 if ok else 90)
		9, 40:
			if ok:
				t.slows[20] = 1.0
		17: t.hp = 499 if ok else 500
		21: a.shots = 4 if ok else 3
		23: _at(1 if ok else 151)
		27: _at(151 if ok else 271)
		35: _at(120 if ok else 121)
		41: a.shots = 5 if ok else 4
		44: a.shots = 0 if ok else 1
	var factor: float = HITS.get(id, 1.0) if ok else 1.0
	var ignore: int = PIERCE.get(id, 0) if ok else 0
	var haste: float = SPEED.get(id, 0.0) if ok else 0.0
	if id == 46 and ok:
		# The supporting Bell is 85 px away, within its ordinary 86 px aura.
		haste += 0.10
	var expected := a.hit * factor * (1 - 0.01 * maxi(0, t.armor - ignore))
	near(_shoot(), expected, "Primary and repeats")
	near(a.cooldown, a.interval / (1.0 + haste), "Attack speed")
	if id == 23 and ok:
		near(_shoot(), a.hit, "No second repeat")


func _special(id: int, ok: bool) -> void:
	match id:
		1, 15, 39:
			b._step()
			near(a.reach, a.base_reach + (30 if ok else 0), "Passive reach")
			b._step()
			near(a.reach, a.base_reach + (30 if ok else 0), "No accumulation")
		5, 19, 34:
			var first := 151 if id == 5 else 270 if id == 19 else 211
			var length := 60 if id == 5 else 120 if id == 19 else 90
			_at(first if ok else first - 1)
			check(a.coverage == ok, "Vertical coverage")
			near(a.reach, a.base_reach + (60 if ok and id == 19 else 0), "Sweep reach")
			_at(first + length)
			check(not a.coverage and a.reach == a.base_reach, "Coverage expired")
		10, 33, 47:
			_splash(id, ok)
		11, 31:
			if id == 11:
				t.pos.y = 160 if ok else 235
			t.age = 1.0
			t.speed = 0
			b._step()
			check(t.hidden != ok, "Reveal")
			if ok:
				near(t.revealed_until, t.age + (3.0 if id == 11 else 149.0 / 30), "Reveal time")
		12, 18:
			_shoot()
			if id == 12:
				near(t.slows.get(30, 0.0), 2 if ok else 0, "Runner slow")
				t.slows.clear()
				_shoot()
				check(t.slows.is_empty(), "Once per runner")
			else:
				near(t.root, 1.5 if ok else 0, "Runner root")
				t.root = 0
				_at(149)
				_shoot()
				near(t.root, 0, "Cooldown")
				_at(150)
				_shoot()
				near(t.root, 1.5 if ok else 0, "Rearmed")
		16:
			_timber(ok)
		22:
			_march(ok)
		25, 28, 30, 32:
			_ring_debuff(id, ok)
		29:
			check(b.cores.end == (195 if ok else 150), "Ring duration")
			_at(151)
			check(a.coverage == ok, "Extension actually covers")
		43:
			var other := _foe(490, 160)
			var across := _foe(450, 192)
			t.burn_owner = a.id
			t.burn_ticks = 3 if ok else 0
			b._damage(a, t, 2000)
			near(1000 - other.hp, 3.6 if ok else 0, "Transfer remaining burn")
			near(across.hp, 1000, "No transfer across rows")
		_:
			check(false, "Missing effect check")


func _splash(id: int, ok: bool) -> void:
	var radius := 30 if id == 10 else 60
	var other := _foe(450 + radius, 160)
	var outside := _foe(451 + radius, 160)
	var factor := 0.35 if id == 10 else 0.70 if id == 33 else 0.90
	if id == 10:
		a.shots = 3 if ok else 2
	elif id == 33:
		t.burn_ticks = 1 if ok else 0
		t.burn_owner = 1
	else:
		a.kills = 2 if ok else 1
		t.hp = 1
	_shoot()
	near(1000 - other.hp, a.hit * factor if ok else 0, "Splash at radius")
	near(outside.hp, 1000, "Outside splash")


func _timber(ok: bool) -> void:
	var first := _foe(475, 160)
	var second := _foe(500, 160)
	var third := _foe(525, 160)
	if ok:
		b._damage(a, _foe(350, 200), 1000)
	_shoot()
	_shoot()
	for other in [first, second]:
		near(1000 - other.hp, a.hit * 0.65 if ok else 0, "Next hit only")
	near(third.hp, 1000, "Stops after two")


func _march(ok: bool) -> void:
	_foe(490, 160)
	_foe(530, 160)
	_foe(560, 160 if ok else 210)
	_at(1)
	_at(2)
	var expected: float = (a.hit + b.allies[1].hit) * 1.20 if ok else 0
	for foe in b.enemies:
		near(1000 - foe.hp, expected, "Once per wave burst")


func _ring_debuff(id: int, ok: bool) -> void:
	_at(1 if ok else 151)
	_shoot()
	if id == 28:
		var hp := t.hp
		for i in range(1, 5):
			_at(1 + i * 30 if ok else 151 + i * 30)
			near(hp - t.hp, 5 * mini(i, 3) if ok else 0, "Torch burn ticks")
		_shoot()
		check(t.torch_left == 0, "No repeat ignition")
	elif id == 32:
		near(t.breaks.get(35, 0), 4 if ok else 0, "Armor break")
		t.breaks.clear()
		_shoot()
		near(t.breaks.get(35, 0), 4 if ok else 0, "Refresh break")
	else:
		var debuffs := t.slows if id == 25 else t.marks
		var key := 35 if id == 25 else 20
		var seconds := 2 if id == 25 else 4
		near(debuffs.get(key, 0), seconds if ok else 0, "First hit debuff")
		debuffs.clear()
		_shoot()
		check(debuffs.is_empty(), "Debuff not repeated")


func _stack() -> void:
	_build([_unit(0, WEST), _unit(2, MID)], [2, 34])
	check(b.cores.ring(b, 0), "Two families")
	_shoot()
	near(a.cooldown, a.interval / 1.65, "Speed sums across families")
	_build([_unit(0, EAST)], [1, 43])
	t.pos.x = 470
	a.hit += 2
	near(_shoot(), a.hit * 1.70, "Damage bonuses sum after equipment")
	_build([_unit(0, WEST)], [22, 40])
	b.cores.ring(b, 0)
	a.hit += 3
	a.shots = 5
	near(_shoot(), a.hit + a.form_hit * 1.30, "Both repeats use unmodified form hit")


func _timing() -> void:
	_build([_unit(2, WEST), _unit(0, EAST)], [33])
	t.pos = LOWER
	check(not a.reaches(t), "Outside normal melee reach")
	b.cores.ring(b, 0)
	b._step()
	check(a.shots == 1 and not b.allies[1].coverage, "Ring reaches vertically, west only")
	_at(150)
	check(a.coverage, "Last normal ring tick")
	_at(151)
	check(not a.coverage, "Pause begins")
	_at(210)
	check(not a.coverage, "Full pause")
	_at(300)
	check(a.coverage, "Last reprise tick")
	_at(301)
	check(not a.coverage, "Reprise expires")
