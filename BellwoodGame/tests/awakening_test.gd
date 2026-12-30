extends SceneTree
## Fixed positions isolate each role. Use the actual combat hooks and damage pipeline.
const Team := preload("res://arena/company.gd")
const B := Team.Battle
const F := B.Fighter
const R := B.ROLE
var failures := 0
var checks := 0


func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)


func _initialize() -> void:
	_level_perks()
	_bow()
	_pike()
	_ward()
	_spark()
	_tide()
	_bell()
	_moth()
	_thresholds()
	_all_masteries()
	print("Seven awakenings / ", checks, " checks / failures = ", failures)
	quit(1 if failures else 0)


func _fight(family: int, xp := 9, form := 4, party := false) -> B:
	var t := Team.new(44)
	t.units.clear()
	t._deploy(family, Vector2(300, 200))
	t.units[0].xp = xp
	t.units[0].form = form
	t.units[0].rank = [1, 2, 3, 2, 3][form]
	if party:
		t._deploy(0, Vector2(300, 248))
		t._deploy(1, Vector2(400, 250))
	var b := B.new(1, t.units)
	b.enemies.clear()
	b.tick = 1
	return b


func _foe(b: B, x: int, y := 200, kind := 0) -> F:
	b._summon(kind, Vector2(x, y))
	var f := b.enemies.back() as F
	f.hp = 1000
	f.max_hp = 1000
	f.armor = 0
	return f


func _level_perks() -> void:
	for xp in [3, 4, 7, 8]:
		var b := _fight(3, xp, 0)
		var a := b.allies[0]
		var f := _foe(b, 340)
		f.armor = 50
		b._act(a)
		var multiplier := 0.65 if xp >= 8 else 0.55 if xp >= 4 else 0.5
		check(is_equal_approx(1000 - f.hp, a.hit * multiplier), "Skill pierce XP %d" % xp)
		check(is_equal_approx(a.cooldown, a.interval), "Attack timer XP %d" % xp)
		b = _fight(6, xp, 1)
		a = b.allies[0]
		_foe(b, 340)
		_foe(b, 375)
		b._act(a)
		check(a.next_skill == b.tick + (108 if xp >= 4 else 120), "Timed cooldown")
		b = _fight(5, xp, 0, true)
		a = b.allies[0]
		b.allies[1].hp = 1
		a.age = 2
		b._heal(a)
		check(b.allies[1].hp == (12 if xp == 8 else 9), "Bell class healing")
		b = _fight(2, xp, 0)
		a = b.allies[0]
		var hit := b._damage(_foe(b, 325), a, 20)
		check(is_equal_approx(hit, 14.0 if xp == 8 else 15.0), "Armor perk")
		b = _fight(1, xp, 0)
		a = b.allies[0]
		_foe(b, 500)
		b._act(a)
		check(is_equal_approx(a.pos.x, 300 + (68 if xp == 8 else 58) * B.STEP), "Move perk")
		for family in [0, 4, 30]:
			b = _fight(family, xp, 0)
			a = b.allies[0]
			var base := Team.Rules.reach(a.role, a.form, a.grade)
			check(a.reaches(_foe(b, 310 + base)) == (xp == 8), "Class reach %d" % family)


func _bow() -> void:
	var b := _fight(R.BOW)
	var a := b.allies[0]
	var front := _foe(b, 340)
	var hidden := _foe(b, 350)
	hidden.hidden = true
	var wide := _foe(b, 370, 242)
	var tail := []
	for x in [380, 420, 460, 500]:
		tail.append(_foe(b, x))
	b._act(a)
	check(front.hp < 1000 and hidden.hp == 1000 and wide.hp == 1000, "Bow trajectory")
	for i in 4:
		check(is_equal_approx(1000 - tail[i].hp, a.hit * (0.75 if i < 3 else 0)), "Bow cap")
	a.cooldown = 0
	b._act(a)
	check(is_equal_approx(1000 - tail[0].hp, a.hit * 0.75), "Bow fires once")


func _pike() -> void:
	var b := _fight(R.PIKE)
	var a := b.allies[0]
	var target := _foe(b, 342)
	var near := _foe(b, 350, 232)
	var rear := _foe(b, 280, 156)
	var remote := _foe(b, 375)
	b._act(a)
	check(is_equal_approx(a.pos.x, 316), "Pike stops 26 px short")
	check(is_equal_approx(1000 - near.hp, 0.75 * a.hit) and (
		is_equal_approx(1000 - target.hp, 1.75 * a.hit)), "Pike arc and primary")
	check(rear.hp == 1000 and remote.hp == 1000, "No rear or distant damage")
	b = _fight(R.PIKE)
	b.allies[0].root = 1
	_foe(b, 342)
	b._act(b.allies[0])
	check(b.allies[0].pos.x == 300, "Cannot dash while rooted")


func _ward() -> void:
	var b := _fight(R.WARD, 9, 4, true)
	var a := b.allies[1]
	check(b.allies[0].barrier == 20 and a.barrier == 20 and b.allies[2].barrier == 0,
		"Ward protects self and nearby allies")
	B.Awakening.open(b)
	check(a.barrier == 20, "No duplicate Ward pool")
	var f := _foe(b, 360)
	a.shield = 4
	check(b._damage(f, a, 19) == 0 and a.barrier == 5 and a.shield == 0, "Equipment first")
	check(b._damage(f, a, 12) == 7 and a.barrier == 0, "Barrier exhaustion")
	B.Awakening.open(b)
	check(a.barrier == 0, "No refill after depletion")


func _spark() -> void:
	var b := _fight(R.SPARK)
	var a := b.allies[0]
	_foe(b, 342)
	var chain := []
	for x in [400, 456, 511, 563]:
		chain.append(_foe(b, x))
	b._act(a)
	for i in 4:
		check(is_equal_approx(1000 - chain[i].hp, a.hit * (0.6 if i < 3 else 0)), "Chain hop")
	b = _fight(R.SPARK)
	_foe(b, 342)
	var remote := _foe(b, 418)
	b._act(b.allies[0])
	check(remote.hp == 1000, "Chain breaks after 75 px")


func _tide() -> void:
	var b := _fight(R.TIDE)
	var center := _foe(b, 340)
	var edge := _foe(b, 395)
	var distant := _foe(b, 396)
	var chief := _foe(b, 367, 202, B.Book.BARON)
	b._act(b.allies[0])
	check(center.stun == 1.5 and edge.stun == 1.5 and edge.pace() == 0, "Freeze radius")
	check(distant.stun == 0 and chief.stun == 0, "Outside and bosses resist")
	edge.advance(1.51)
	check(edge.stun == 0 and edge.pace() > 0, "Thaw")


func _bell() -> void:
	var b := _fight(R.BELL, 9, 4, true)
	var bell := b.allies[0]
	var patient := b.allies[1]
	_foe(b, 553)
	b.advance(B.STEP)
	check(bell.gift_tick < 0, "Wait for casualty")
	patient.hp = 0
	bell.silence_until = 0.09
	b.advance(B.STEP)
	check(patient.fell and not b.motion.fallen.is_empty(), "No revival while silenced")
	b.advance(B.STEP)
	check(is_equal_approx(patient.hp, 0.35 * patient.max_hp) and not patient.fell and (
		b.motion.fallen.is_empty() and bell.healing == patient.hp), "One return without ghost")
	patient.hp = 0
	b.advance(B.STEP)
	check(patient.hp == 0 and patient.fell, "No second revival")
	b = _fight(R.BELL, 9, 4, true)
	for a in b.allies:
		a.hp = 0
	b.advance(B.STEP)
	check(b.outcome == B.LOSS, "Fallen Bell cannot rescue itself")


func _moth() -> void:
	var b := _fight(30)
	var a := b.allies[0]
	var other := _foe(b, 570)
	b.advance(B.STEP)
	check(a.gift_tick < 0 and other.breaks.is_empty(), "Wait for contact")
	var mole := _foe(b, 332, 200, B.Book.MOLE)
	mole.age = 1
	mole.hidden = true
	b.advance(B.STEP)
	check(not mole.hidden and mole.revealed_until >= 5, "Hidden target triggers reveal")
	check(other.breaks.has(25) and other.breaks[25] == 4, "All current foes exposed")
	var fresh := _foe(b, 561)
	b.advance(B.STEP)
	check(not fresh.breaks.has(25), "No future arrival application")
	other.advance(4.01)
	check(not other.breaks.has(25), "Armor break ends")


func _thresholds() -> void:
	for family in [0, 1, 2, 3, 4, 5, 30]:
		for setup in [[8, 4], [9, 3], [9, 4]]:
			var b := _fight(family, setup[0], setup[1], true)
			var a := b.allies[0]
			_foe(b, 326)
			_foe(b, 362)
			b.allies[1].hp = 0
			b.advance(B.STEP)
			var active: bool = setup == [9, 4]
			check((a.gift_tick >= 0) == active, "Role %d, %s" % [family, str(setup)])
			var used := a.gift_tick
			a.cooldown = 0
			b.advance(B.STEP)
			check(used == a.gift_tick, "Once per fight")


func _all_masteries() -> void:
	# Exercise both mastery branches of every family in the live fixed-step pipeline.
	var count := 0
	for family in 43:
		for form in [2, 4]:
			var b := _fight(family, 9, form, true)
			var a := b.allies[0]
			var tag := "Family %d form %d" % [family, form]
			_foe(b, 326)
			_foe(b, 362)
			b.allies[1].hp = 0
			b.advance(B.STEP)
			check(a.gift_tick >= 0 and not a.gift_points.is_empty(), tag + " first use")
			var first := a.gift_tick
			b.advance(1.5)
			check(a.gift_tick == first, tag + " still spent")
			count += int(first >= 0)
	check(count == 86, "All rank-three forms activated in combat")
	print("Awakenings triggered in combat ", count, "/86")
