extends SceneTree
## Hand-authored numerical expectations, separate from the live skill definitions.
const B := preload("res://arena/battle.gd")
const R := preload("res://arena/recruitment.gd")
const F := B.Fighter
var failures := 0
var index := 0
var b: B
var a: F
var t: F
var casts := 0


func check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error("Form %03d / %s" % [index, reason])


func near(value: float, expected: float, why: String) -> void:
	check(absf(value - expected) < 0.001, "%s %.3f expected %.3f" % [why, value, expected])


func _initialize() -> void:
	var file := FileAccess.open("res://tests/fixtures/skill_expectations.csv", FileAccess.READ)
	var fields := file.get_csv_line()
	for i in 215:
		index = i
		var row := file.get_csv_line()
		var expected := {}
		for k in fields.size():
			expected[fields[k]] = row[k]
		_case(expected)
		_simulate()
	_boundaries()
	_mixed_targets()
	check(casts == 120, "All timed skills exercised")
	print("215 form encounters and full simulations, ", casts, " cooldowns / failures = ", failures)
	quit(1 if failures else 0)


func _party() -> Array[Dictionary]:
	var u := R.recruit(floori(index / 5.0), 1, Vector2(300, 160))
	u.form = index % 5
	u.rank = [1, 2, 3, 2, 3][u.form]
	return [u, R.recruit(0, 2, Vector2(300, 225))]


func _simulate() -> void:
	var fight := B.new(10, _party())
	fight.advance(91)
	check(fight.outcome != B.PLAYING and fight.tick < 2700, "Wave timed out")


func _fixture() -> void:
	b = B.new(1, _party())
	b.enemies.clear()
	b._cursor = b.arrivals.size()
	a = b.allies[0]
	a.reach = 400
	for i in 7:
		var boss := i == 0 and index in [4, 94, 124, 189]
		b._summon(10 if boss else 1, Vector2(400 + 4 * i, 160))
		var foe: F = b.enemies.back()
		foe.max_hp = 10000
		foe.hp = 4100
		foe.stage = 2
		foe.armor = 0
		if index in [78, 93, 139, 157, 170]:
			foe.burn_ticks = 1
			foe.burn_owner = a.id
			foe.burn_timer = 30
		if index in [128, 175]:
			foe.slows[10] = 1
		if index in [63, 200]:
			foe.marks[10] = 1
		if index in [88, 166, 197]:
			foe.armor = 20
	t = b.enemies[0]


func _attack() -> void:
	a.begin_attack(t, 0)
	b._attack(a, t)


func _case(e: Dictionary) -> void:
	_fixture()
	check(index == int(e.index) and e.form.to_upper() == a.name, "Fixture order")
	a.shots = int(e.shot) - 1
	a.runner_hits = a.shots
	if int(e.pierce):
		t.armor = 40
	var armor := maxi(0, t.armor - int(e.pierce))
	var factor := (1.0 - armor * 0.01) * (1.1 if index in [63, 200] else 1.0)
	_attack()
	near(4100 - t.hp, a.hit * float(e.primary_pct) * 0.01 * factor, "Primary")
	var sec: PackedStringArray = e.secondary_pct_count.split("/")
	var count := int(sec[1]) if sec.size() > 1 else 0
	for i in range(1, 7):
		var amount := a.hit * float(sec[0]) * 0.01 if i <= count else 0.0
		if index == 197:
			amount *= 0.8
		if index == 200:
			amount *= 1.1
		near(4100 - b.enemies[i].hp, amount, "Secondary %d" % i)
	near(b._haste(b.allies[1]), float(e.haste) / 100.0, "Team haste")
	near(b._support_pierce(b.allies[1]), int(e.team_pierce), "Team pierce")
	if index == 160:
		near(b._haste(a), 0.25, "Runner haste")
	if int(e.delay):
		check(t.slows.is_empty(), "Delayed slow not early")
		b.tick = int(e.delay)
		b.skills.tick(b)
	var expected_count := maxi(int(e.targets), 1)
	for i in expected_count:
		_status(b.enemies[i], e)
	if expected_count < 7 and int(e.targets) > 0:
		var other := b.enemies[expected_count]
		check(other.marks.is_empty() and other.fire.is_empty() and other.breaks.is_empty()
			and other.slows.is_empty() and other.root == 0 and other.stun == 0, "Target limit")
	if e.delayed_pct_count != "0":
		var wave: PackedStringArray = e.delayed_pct_count.split("/")
		for n in range(1, int(wave[1])):
			var before := b.enemies[1].hp
			b.tick = 30 * n
			b.skills.tick(b)
			var marked := 1.2 if index == 201 else 1.0
			near(before - b.enemies[1].hp, a.hit * float(wave[0]) * 0.01 * marked, "Repeat area")
	if index == 167:
		var hp := t.hp
		b.tick = 30
		b.skills.tick(b)
		near(hp - t.hp, a.hit * 1.4, "Delayed strike")
	if a.cooldown_ticks > 0:
		casts += 1
		check(a.casts == 1 and a.next_skill == a.cooldown_ticks, "First eligible cast")
		b.tick = a.cooldown_ticks - 1
		_attack()
		check(a.casts == 1, "Basic attack before cooldown")
		b.tick += 1
		_attack()
		check(a.casts == 2, "Recast when ready")


func _status(foe: F, e: Dictionary) -> void:
	for key in ["slow", "mark", "break"]:
		if e[key] == "0":
			continue
		var pair: PackedStringArray = e[key].split("/")
		var values: Dictionary = {"slow": foe.slows, "mark": foe.marks, "break": foe.breaks}[key]
		near(values.get(int(pair[0]), 0), float(pair[1]), key)
	near(foe.root, float(e.root), "Root")
	near(foe.stun, float(e.stun), "Stun")
	if int(e.reveal):
		near(foe.revealed_until, int(e.reveal), "Reveal duration")
	if e.burn != "0":
		var dot: PackedStringArray = e.burn.split("/")
		var amount: float = b.Skills.remaining(b, foe)
		near(amount, int(dot[0]) * int(dot[1]), "Pending burn")
		var before := foe.hp
		for i in 30:
			b.Skills.fire_damage(b, foe)
		var extra := 1.18 if index == 174 else 1.0
		if index == 183 or index == 184:
			extra = 1.36 if index == 183 else 1.38
		near(before - foe.hp, int(dot[0]) * extra, "Burn tick")


func _boundaries() -> void:
	for i in [140, 150, 151, 152, 195, 205]:
		index = i
		_fixture()
		t.pos = Vector2(325, 160)
		t.hidden = true
		b.enemies[1].pos = Vector2(450, 250)
		b.enemies[1].hidden = true
		b.skills.tick(b)
		check(not t.hidden and b.enemies[1].hidden, "Passive reveal boundary")
	for i in [109, 203, 204]:
		index = i
		_fixture()
		_attack()
		var other := b.enemies[1]
		var hp := other.hp
		b._damage(a, t, 5000)
		if i == 203:
			check(other.burning(), "Burn spreads")
		else:
			near(hp - other.hp, a.hit * (0.6 if i == 109 else 0.9), "Death burst")
	for i in [66, 67, 96, 97, 98, 161]:
		index = i
		_fixture()
		t.role = 0
		_attack()
		check(a.next_skill == 0 and a.casts == 0, "Wait for a runner")
	for i in [81, 82, 177, 207]:
		index = i
		_fixture()
		t.boss = true
		_attack()
		check(t.root == 0 and t.stun == 0, "Boss immunity")
		if i < 100:
			near(t.pace(), t.speed * (0.75 if i == 81 else 0.70), "Boss slow")
		else:
			check(t.breaks.has(40 if i == 177 else 100), "Boss break")
	for i in [40, 41, 48, 51, 64, 94, 105, 110, 118, 119, 185, 200]:
		index = i
		_fixture()
		var expected := b.enemies[1]
		match i:
			40, 41: expected.armor = 80
			48: t.burn_ticks = 1
			51: expected.speed = 200
			64, 118: expected.hp += 100
			94, 119:
				t.boss = false
				expected.boss = true
			105: t.pos.x -= 60
			110: t.role = 0
			185: expected.hidden = true
			200: t.marks.clear()
		check(b._target(a) == expected, "Priority")


func _mixed_targets() -> void:
	for i in [109, 203, 204]:
		index = i
		_fixture()
		t.hp = 1
		var neighbor := b.enemies[1]
		var before := neighbor.hp
		_attack()
		if index == 203:
			check(neighbor.burning(), "Spread when initial strike kills")
		else:
			near(before - neighbor.hp, a.hit * (0.6 if index == 109 else 0.9),
				"Burst when initial strike kills")
	index = 197
	_fixture()
	var bare := b.enemies[1]
	bare.armor = 0
	var hp := bare.hp
	_attack()
	near(bare.hp, hp, "Splinter secondary strike requires armor")
	check(bare.breaks.has(100), "Splinter strips whole row")
	index = 186
	_fixture()
	var hidden := b.enemies[1]
	hidden.hidden = true
	_attack()
	check(not hidden.hidden and hidden.revealed_until >= 5, "Veil reveals along its line")
	index = 31
	_fixture()
	hidden = b.enemies[1]
	hidden.hidden = true
	hp = hidden.hp
	_attack()
	check(hidden.hidden and hidden.hp == hp, "Ordinary pierce cannot reveal")
	index = 194
	_fixture()
	t.role = 0
	b.enemies[1].role = 0
	t = b.enemies[2]
	_attack()
	near(4100 - b.enemies[0].hp, a.hit * 1.5, "Non-running leader")
	near(4100 - b.enemies[1].hp, 0, "Ordinary follower")
	near(4100 - t.hp, a.hit * 2, "Running follower")
