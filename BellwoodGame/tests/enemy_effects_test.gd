extends SceneTree
## Independent examples use the one-based E numbers in the Preview CSV.
const Team := preload("res://arena/company.gd")
const B := Team.Battle
const F := B.Fighter
var b: B
var f: F
var west: F
var mid: F
var east: F
var south: F
var tail: F
var cases := {}
var failed := 0


func _initialize() -> void:
	_watch()
	_grotto()
	_dunes()
	_fen()
	_kiln()
	_veil()
	_boss_strike()
	for id in range(1, 78):
		if not cases.has(id):
			failed += 1
			push_error("Missing effect case %d" % id)
	print("Enemy effects ", cases.size(), "/77 / failures = ", failed)
	quit(1 if failed else 0)


func setup(id: int, follower := 1) -> void:
	var team := Team.new(7)
	team.units.clear()
	team._deploy(0, Vector2(262, 160))
	team._deploy(1, Vector2(360, 160))
	team._deploy(2, Vector2(447, 160))
	team._deploy(3, Vector2(265, 249))
	team._deploy(4, Vector2(266, 205))
	b = B.new(3, team.units)
	b.enemies.clear()
	b._cursor = b.arrivals.size()
	west = b.allies[0]
	mid = b.allies[1]
	east = b.allies[2]
	south = b.allies[3]
	b._summon(id - 1, Vector2(464, 160))
	f = b.enemies[0]
	b._summon(follower - 1, Vector2(481, 160))
	tail = b.enemies[1]


func check(ok: bool, reason: String) -> void:
	cases[f.role + 1] = true
	if not ok:
		failed += 1
		push_error("E%d %s / %s" % [f.role + 1, f.name, reason])


func effect_step() -> void:
	# Rebuild current reach from equipment before applying each tick of a range cut.
	for a in b.allies:
		b.FX.tick(b, a)
	b.powers.tick(b)


func cross_at(n: int) -> void:
	f.journey = n * 0.6 - 1.5 * B.STEP
	f.tile = n - 1
	var before := f.triggers
	effect_step()
	check(f.triggers == before, "No early crossing")
	effect_step()
	check(f.triggers == before + 1, "Cross once")
	effect_step()
	check(f.triggers == before + 1, "No repeated crossing")


func clock_at(seconds: float) -> void:
	var before := f.triggers
	f.age = seconds - 0.1
	b.powers.tick(b)
	check(f.triggers == before, "Not before timer")
	f.age = seconds
	b.powers.tick(b)
	check(f.triggers == before + 1, "On timer")


func damage_to(pct: float) -> void:
	f.hp = f.max_hp * pct
	b._thresholds(f)
	b._thresholds(f)


func hit(ally: F, enemy: F, amount := 1.0) -> float:
	return b._damage(ally, enemy, amount, false, false, true)


func _watch() -> void:
	setup(1)
	check(f.pace() == 36 and not f.runner(), "March")
	setup(2)
	check(f.runner() and is_equal_approx(f.pace(), 64.8), "Fast")
	setup(3)
	check(is_equal_approx(hit(west, f, 10), 6), "Armor")
	setup(4)
	b._damage(west, f, 99)
	check(b.enemies.size() == 4 and b.enemies.back().role == 4, "Two fragments")
	setup(5)
	check(f.pace() == 54 and f.max_hp == 9, "Fragment")
	setup(6)
	tail.hp = 1
	f.age = 2.9
	b._heal(f)
	check(tail.hp == 1, "No early heal")
	f.age = 3
	b._heal(f)
	check(tail.hp == 13, "Heal")
	setup(7)
	f.advance(0.8)
	check(f.hidden, "Burrow")
	f.advance(1.6)
	check(not f.hidden, "Surface")
	setup(8)
	var old := f.speed
	damage_to(0.5)
	check(f.speed == old * 2, "One charge")
	setup(9)
	damage_to(0.51)
	check(f.armor == 40, "Armor before threshold")
	damage_to(0.5)
	check(f.armor == 0 and f.stun == 2, "Molt")
	setup(10)
	damage_to(0.7)
	check(f.pos.y == 147 and f.stun == 1, "North blink")
	damage_to(0.35)
	check(f.pos.y == 265 and f.stage == 2, "South blink")
	setup(11)
	damage_to(0.34)
	check(b.enemies.size() == 6 and f.stage == 2, "Both calls once")
	setup(12)
	cross_at(6)
	check(is_equal_approx(f.pace(), f.speed + 18), "Dash")
	setup(13)
	cross_at(4)
	check(east.reach == 27 and west.range_cuts.is_empty(), "Range floor")
	setup(14)
	damage_to(0.5)
	check(tail.armor == 20, "Follower armor")
	tail.age = 3.1
	b.powers.tick(b)
	check(tail.armor == 0, "Rally expires")


func _grotto() -> void:
	setup(15)
	f.root = 3
	b.powers.tick(b)
	check(f.flight and f.root == 0, "Glide")
	cross_at(6)
	f.root = 2
	b.powers.tick(b)
	check(not f.flight and f.root == 2, "Grounded")
	setup(16)
	cross_at(3)
	check(west.speed_cuts.has(25), "West slowed")
	setup(17, 17)
	b.powers.tick(b)
	check(f.armor == 25, "Adjacent armor")
	tail.pos.x += 60
	b.powers.tick(b)
	check(f.armor == 10, "Separate")
	setup(18)
	cross_at(5)
	check(west.reach == 48, "Longest reach")
	west.advance(2)
	check(west.reach == 96, "Restored")
	setup(19)
	check(b._damage(west, f, 4) == 4 and hit(west, f) == 0 and hit(west, f) == 1, "Decoy")
	setup(20)
	clock_at(5)
	check(east.weak_until == 2 and west.weak_until == 0, "Strongest hit")
	setup(21)
	cross_at(4)
	cross_at(8)
	check(b.enemies.size() == 4 and b.enemies.back().role == 14, "Hatches")
	setup(22)
	cross_at(6)
	check(mid.cooldown == 0.6 and east.cooldown == 0, "Middle delay")
	setup(23)
	f.slows[20] = 7
	f.journey = 2.99
	b.powers.tick(b)
	check(f.armor == 10 and f.pace() == f.speed, "Slow resistance")
	setup(24, 15)
	damage_to(0.4)
	b.powers.tick(b)
	check(tail.hp > 0, "Strict threshold")
	damage_to(0.39)
	b.powers.tick(b)
	check(tail.hp == 0 and is_equal_approx(f.hp, 0.39 * f.max_hp + 54), "Feed once")
	setup(25)
	cross_at(3)
	cross_at(7)
	check(west.reach == 72 and mid.range_cuts.has(1) and south.reach == 96, "Flashes")
	setup(26)
	clock_at(4)
	check(east.speed_cuts.has(40), "Nearest")
	setup(27)
	damage_to(0.75)
	check(west.stun == 1.5 and south.stun == 1.5 and mid.stun == 0, "Largest group")
	damage_to(0.30)
	check(f.triggers == 2, "Second seal")


func _dunes() -> void:
	setup(28)
	cross_at(5)
	check(f.pos.x == 446, "Hop")
	setup(28)
	f.slows[10] = 1
	cross_at(5)
	check(f.pos.x == 464, "No hop while slowed")
	setup(29)
	for i in 4: hit(west, f)
	check(west.cooldown == 0.7, "One delay")
	setup(30)
	for i in 3: check(is_equal_approx(hit(west, f, 10), 4.5), "First three")
	check(hit(west, f, 10) == 9, "Worn out")
	setup(31)
	cross_at(4)
	check(west.range_cuts.get(1) == 4, "Rear")
	setup(32)
	f.root = 1
	clock_at(4)
	check(f.pos.x == 464, "Root prevents surge")
	f.root = 0
	clock_at(8)
	check(f.pos.x == 434, "Next surge")
	setup(33)
	damage_to(0.3)
	check(f.armor == 0 and east.cooldown == 1 and mid.cooldown == 0, "Last rattle")
	setup(34)
	cross_at(5)
	for i in 3: check(B.Powers.attack_factor(east) == 0.65, "Three weakened hits")
	check(B.Powers.attack_factor(east) == 1, "Bind ends")
	setup(35)
	clock_at(5)
	check(is_equal_approx(tail.pace(), tail.speed + 14.4), "Nearby follower")
	setup(36)
	cross_at(4)
	cross_at(8)
	check(east.cooldown == 1 and south.cooldown == 0, "Two delays")
	setup(37)
	f.hp -= 50
	clock_at(6)
	check(east.stun == 1, "Pause strongest")
	b._attack(east, f)
	check(f.hp == f.max_hp - 32 and east.charm_id == 0, "Borrow a hit")
	setup(38)
	f.hp -= 300
	cross_at(3)
	cross_at(6)
	cross_at(9)
	check(f.hp == f.max_hp - 125, "Five posts")


func _fen() -> void:
	setup(39)
	f.slows[40] = 4
	f.journey = 3
	b.powers.tick(b)
	check(is_equal_approx(f.pace(), f.speed * 0.8), "Half slow in water")
	setup(40)
	tail.slows = {15: 1.0, 30: 1.0}
	cross_at(3)
	check(tail.slows.size() == 1, "Only one cleansed")
	setup(41)
	cross_at(6)
	check(east.stun == 0.4 and south.range_cuts.has(1), "Both extremes")
	setup(42)
	tail.pos.x = 421
	cross_at(5)
	check(hit(west, tail, 4) == 3 and b._damage(west, tail, 4, true) == 4, "Fog")
	setup(43)
	tail.pos.x = 450
	b.powers.tick(b)
	tail.pos.x = 465
	b.powers.tick(b)
	check(f.pace() > f.speed and f.triggers == 1, "Pass slower foe")
	setup(44)
	f.journey = 3
	b.powers.tick(b)
	check(f.armor == 45, "Leaf armor")
	setup(45)
	for i in 3: hit(west, f)
	check(east.speed_cuts.has(20), "Mud")
	setup(46)
	cross_at(3)
	check(west.range_cuts.has(2) and mid.range_cuts.is_empty(), "Web")
	setup(47)
	cross_at(5)
	f.root = 2
	b.powers.tick(b)
	check(f.pos.x == 464 and f.leap_at == 0, "Cancel leap")
	setup(47)
	cross_at(5)
	f.advance(1.1)
	b.powers.tick(b)
	check(f.pos.x == 404, "Unblocked leap")
	setup(48, 44)
	tail.journey = 2
	damage_to(0.5)
	b.powers.tick(b)
	check(tail.armor == 45 and b.powers.flood_end == 150, "Expanded water")
	setup(49)
	cross_at(4)
	mid.begin_attack(f, 0)
	check(is_equal_approx(mid.cooldown, mid.interval + 0.3), "Steam")
	setup(50)
	clock_at(5)
	check(B.Powers.attack_factor(west) == 0.5 and not south.half_hit, "Busy row")
	setup(51)
	damage_to(0.7)
	west.reach = 120
	var before := f.hp
	b._attack(west, f)
	check(f.hp == before + 6, "Long shot heals")
	b._attack(east, f)
	check(f.hp < before + 6, "Melee bypass")


func _kiln() -> void:
	setup(52)
	b._damage(west, f, 999)
	check(east.cooldown == 0.5 and mid.cooldown == 0, "Last cough")
	setup(53)
	b._damage(west, f, 999)
	check(tail.pace() == 54, "Flash")
	setup(54)
	cross_at(4)
	check(mid.range_cuts.has(1) and east.range_cuts.has(1) and not west.range_cuts, "Tongs")
	setup(55)
	cross_at(5)
	check(b._target(east) == f and east.lure_id == f.id, "Lure")
	setup(56)
	damage_to(0.6)
	check(f.pos == east.pos, "Grapple")
	setup(57)
	cross_at(6)
	check(tail.pos.x == 451, "Backdraft")
	setup(58)
	cross_at(4)
	b._attack(east, f)
	check(f.breaks.is_empty() and f.hp < f.max_hp, "Basics without skill")
	east.advance(2.1)
	b._attack(east, f)
	check(f.breaks.has(10), "Skills resume")
	setup(59)
	damage_to(0.5)
	check(b.enemies.size() == 3 and b.enemies.back().role == 51, "Clay mould")
	setup(60)
	cross_at(3)
	check(south.speed_cuts.has(50), "Chain")
	setup(61)
	for i in 4:
		b._summon(0, f.pos)
		b._damage(east, b.enemies.back(), 500)
	check(f.armor == 45, "Stoke capped")
	setup(62)
	b.cores.ring(b, west.group)
	clock_at(5)
	check(west.speed_cuts.is_empty() and east.speed_cuts.has(20), "Ring resists")
	setup(63)
	cross_at(3)
	check(west.weak_until == 2 and east.weak_until == 2 and south.weak_until == 0, "Scorch")
	setup(64)
	damage_to(0.29)
	check(b.enemies.size() == 8 and f.armor == 50, "Double breach")
	f.advance(3.1)
	b.powers.tick(b)
	check(f.armor == 30, "Whale armor expires")


func _veil() -> void:
	setup(65)
	cross_at(3)
	check(south.cooldown == 0.8, "Opposite")
	setup(66)
	cross_at(4)
	check(south.range_cuts.has(2), "Dim horizon")
	setup(67)
	cross_at(4)
	check(hit(south, f) == 0 and hit(west, f) > 0, "Side screen")
	setup(68)
	cross_at(5)
	east.reach = 200
	check(b._target(east) == tail, "Reverse targeting")
	setup(69)
	cross_at(6)
	check(f.pos.y == 248, "Quieter row")
	setup(70)
	tail.pos.y = 250
	cross_at(4)
	check(f.pos.y == 250 and tail.pos.y == 160, "Swap")
	setup(71)
	clock_at(4)
	check(hit(west, f) == 0 and b._damage(west, f, 2, true) == 2, "Burn during evade")
	setup(72)
	cross_at(3)
	check(hit(west, f, 50) == 0 and is_equal_approx(f.ward_pool.left, 27.5), "Armor first")
	check(is_equal_approx(hit(west, tail, 30), 2.5) and f.ward_pool.left == 0, "Shared pool")
	setup(73)
	clock_at(4)
	clock_at(8)
	check(west.cooldown == 1 and mid.cooldown == 1 and south.cooldown == 2, "Rotation")
	setup(74)
	for i in 5: hit(west, f)
	check(tail.pos.x == 451 and f.received == 0, "Push and reset")
	setup(75)
	check(is_equal_approx(hit(west, f, 10), 4.675), "Resist basics")
	var timed := b._damage(west, f, 10, false, false, true, 0, false, true)
	check(is_equal_approx(timed, 8.5), "Timed primary counts as skill")
	clock_at(3)
	check(is_equal_approx(hit(west, f, 10), 8.5), "Vulnerable to basics")
	check(is_equal_approx(b._damage(west, f, 10), 4.675), "Resist skills")
	setup(76)
	damage_to(0.25)
	check(f.triggers == 3 and f.pos.y == 206 and mid.range_cuts.has(2), "Three audits")
	setup(77)
	cross_at(4)
	check(west.stun == 2 and mid.stun == 2 and east.stun == 0 and south.stun == 0, "Eclipse")


func _boss_strike() -> void:
	setup(77)
	b._act(f)
	var hp := east.hp
	check(f.warning_at == 24, "Strike warning")
	b.tick = 23
	b.powers.tick(b)
	check(hp == east.hp, "No early strike")
	b.tick = 24
	b.powers.tick(b)
	check(east.hp < hp and f.warning_at == 0, "Strike resolves")
	setup(77)
	b._act(f)
	f.hp = 0
	hp = east.hp
	b.tick = 24
	b.powers.tick(b)
	check(east.hp == hp, "Cancel dead boss strike")
