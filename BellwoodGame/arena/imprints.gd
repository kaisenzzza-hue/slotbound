extends RefCounted
## Only primary attacks enter hit(). Reaction damage cannot recursively start another chain.
enum Seal {
	DOUBLE_NOCK,
	THORN_LINE,
	KNOT_MALLET,
	COAL_SKIP,
	RISING_BROOK,
	DRUMROLL,
	DUST_VEIL,
	BRAMBLE_HOOK,
	STUMP_LOCK,
	NETTLE_INK,
	SHELL_POOL,
	SAP_TITHE,
	REED_ARC,
	WOLF_WHISTLE,
	BURST_HUSK,
	COLD_CINDER,
	HIGH_WATER,
	LAST_TOLL,
	KITE_FALL,
	GLASS_TWIN,
	FAULT_RING,
	STAR_SHOWER,
	SPRING_BACK,
	MIRROR_CHIME,
	HELD_NOON,
	LANTERN_WAKE,
	OAK_DECREE,
	KILN_GIANT,
	SALT_RAIN,
	GHOST_CHOIR,
	POLLEN_PIN,
}
const F := preload("res://arena/fighter.gd")
const Region := preload("res://arena/core_catalog.gd")
const Skills := preload("res://arena/skills.gd")
const TILE := F.Rules.TILE
var shields: Array[int] = []
var blasts := []
var singers := []
var bearers := []


func open(b) -> void:
	for a in b.allies:
		if not a.seals.is_empty():
			bearers.append(a)
	_oak(b)


func _oak(b) -> void:
	var power := 0
	for a in bearers:
		power = maxi(power, int(a.value(Seal.OAK_DECREE)))
	if power > 0:
		for t in b.enemies:
			Skills.status(t.breaks, power, (180 - b.tick) / 30.0)


static func _in_row(b, row: int) -> Array:
	var foes := []
	for foe in b.enemies:
		if foe.hp > 0 and not foe.hidden and Region.row(foe.pos) == row:
			foes.append(foe)
	foes.sort_custom(func(x, y): return x.pos.x < y.pos.x)
	return foes


static func _near(b, point: Vector2, distance: float, skip := []) -> Array:
	var foes := []
	for foe in b.enemies:
		if foe.hp > 0 and not foe.hidden and foe not in skip and point.distance_to(foe.pos) <= distance:
			foes.append(foe)
	foes.sort_custom(func(x, y): return point.distance_to(x.pos) < point.distance_to(y.pos))
	return foes


static func _strike(b, a: F, foe: F, id: int) -> void:
	b._damage(a, foe, a.hit * a.power(id), false, true)


func ring(b) -> void:
	for a in bearers:
		if a.hp <= 0 or a.group != b.cores.group:
			continue
		if a.seals.has(Seal.SHELL_POOL):
			shields.append(b.tick + int(a.value(Seal.SHELL_POOL) * 30))
		if a.seals.has(Seal.FAULT_RING):
			for row in 3:
				var group := _in_row(b, row)
				if not group.is_empty():
					var foe: F = group[0]
					_strike(b, a, foe, Seal.FAULT_RING)
					if not foe.boss:
						foe.root = maxf(foe.root, 0.5)
		if a.seals.has(Seal.KILN_GIANT):
			for x in [283, 376, 468]:
				var p := Vector2(x, 164 + 42 * a.start_row)
				for foe in _near(b, p, TILE):
					if Region.row(foe.pos) == a.start_row:
						_strike(b, a, foe, Seal.KILN_GIANT)


func block(b) -> bool:
	while not shields.is_empty():
		if shields.pop_front() >= b.tick:
			return true
	return false


func wound(b, patient: F) -> void:
	for a in bearers:
		if a.hp <= 0 or a.spring_used or not a.seals.has(Seal.SPRING_BACK):
			continue
		a.spring_used = true
		a.spring_until = b.tick + 120
		if patient.hp > 0:
			b.restore(a, patient, 10)


func kill(b, a: F, dead: F, reaction: bool) -> void:
	if a.seals.has(Seal.SAP_TITHE) and not a.paid:
		a.tithe += 1
		if a.tithe >= a.value(Seal.SAP_TITHE):
			a.paid = true
			for friend in b.allies:
				if friend.hp > 0:
					b.restore(a, friend, 10)
	if reaction:
		return
	if a.seals.has(Seal.GHOST_CHOIR) and a.singers < 2:
		a.singers += 1
		singers.append({"a": a, "next": b.tick + 30, "left": 5})
	if a.seals.has(Seal.BURST_HUSK):
		for foe in _near(b, dead.pos, 1.5 * TILE):
			_strike(b, a, foe, Seal.BURST_HUSK)


func tick(b) -> void:
	if bearers.is_empty():
		return
	if b.tick < 180:
		_oak(b)
	for event in blasts.duplicate():
		if event.at <= b.tick:
			blasts.erase(event)
			for foe in _near(b, event.foe.pos, TILE):
				_strike(b, event.a, foe, Seal.KITE_FALL)
	for singer in singers.duplicate():
		if b.tick >= singer.next:
			var row := _in_row(b, singer.a.start_row)
			if not row.is_empty() and singer.a.hp > 0:
				_strike(b, singer.a, row[0], Seal.GHOST_CHOIR)
			singer.left -= 1
			singer.next += 30
			if singer.left == 0:
				singers.erase(singer)
	for a in bearers:
		if a.hp <= 0:
			continue
		if a.seals.has(Seal.HIGH_WATER):
			if a.water_until == 0:
				for foe in b.enemies:
					if foe.hp > 0 and foe.pos.x < 408:
						a.water_until = b.tick + 120
						break
			if b.tick < a.water_until:
				a.reach += 48
		if a.seals.has(Seal.SALT_RAIN) and b.tick % 30 == 0:
			for foe in _in_row(b, a.start_row):
				_strike(b, a, foe, Seal.SALT_RAIN)
		var elapsed: int = b.tick - b.cores.end
		if a.seals.has(Seal.LANTERN_WAKE) and a.group == b.cores.group and elapsed > 0 and (
				elapsed <= 120 and elapsed % 30 == 0):
			var group := _in_row(b, a.start_row)
			if not group.is_empty():
				_strike(b, a, group[0], Seal.LANTERN_WAKE)


func hit(b, a: F, t: F, line: Array, closest: F, dealt: float) -> void:
	for source in t.mirror:
		var owner: F = b._roster[source]
		if owner != a and owner.hp > 0 and b.tick < t.mirror[source]:
			b._damage(owner, t, dealt * owner.power(Seal.GLASS_TWIN), false, true, false, 0, true)
	if a.seals.is_empty():
		return
	var first := not a.seal_contacts.has(t.id)
	a.seal_contacts[t.id] = true
	if a.seals.has(Seal.DOUBLE_NOCK) and a.shots % 3 == 0:
		_strike(b, a, t, Seal.DOUBLE_NOCK)
	if a.seals.has(Seal.THORN_LINE) and not line.is_empty():
		var fraction := a.power(Seal.THORN_LINE) + a.pct(F.I.SPLIT_SHAFT)
		b._damage(a, line[0], a.hit * fraction, false, true)
	if a.seals.has(Seal.COAL_SKIP) and closest:
		b._damage(a, closest, dealt * a.power(Seal.COAL_SKIP), false, true, false, 0, true)
	if a.seals.has(Seal.MIRROR_CHIME) and b.cores.ringing() and a.group == b.cores.group:
		_strike(b, a, t, Seal.MIRROR_CHIME)
	_area(b, a, t)
	if t.hp <= 0:
		return
	if a.seals.has(Seal.DUST_VEIL) and a.shots % 3 == 0:
		Skills.status(t.penalties, int(a.value(Seal.DUST_VEIL)), 3)
	if a.seals.has(Seal.NETTLE_INK) and a.shots % 3 == 0:
		Skills.ignite(a, t, a.value(Seal.NETTLE_INK), 3, -1)
	if a.seals.has(Seal.GLASS_TWIN) and first:
		t.mirror[a.id] = b.tick + 90
	if a.seals.has(Seal.POLLEN_PIN) and a.shots % 3 == 0:
		t.shrink = 3
		Skills.status(t.slows, int(a.value(Seal.POLLEN_PIN)), 3)
		Skills.status(t.penalties, 100, 1)
	if t.boss:
		return
	if a.seals.has(Seal.BRAMBLE_HOOK) and a.shots % 4 == 0:
		t.pos.x = minf(b.MAX_POS.x, t.pos.x + a.value(Seal.BRAMBLE_HOOK) * TILE)
	if a.seals.has(Seal.STUMP_LOCK) and a.shots % 5 == 0:
		t.root = maxf(t.root, a.value(Seal.STUMP_LOCK))
	if a.seals.has(Seal.WOLF_WHISTLE) and first:
		t.flee = maxf(t.flee, a.value(Seal.WOLF_WHISTLE))
	if a.seals.has(Seal.KITE_FALL) and a.shots % 6 == 0:
		t.root = maxf(t.root, 1)
		blasts.append({"at": b.tick + 30, "a": a, "foe": t})
	if a.seals.has(Seal.LAST_TOLL) and t.hp <= t.max_hp * a.power(Seal.LAST_TOLL):
		b._damage(a, t, t.hp, true, true, false, 0, true)


func _area(b, a: F, t: F) -> void:
	if a.seals.has(Seal.REED_ARC) and a.shots % 4 == 0:
		var visited := [t]
		for i in 2:
			var next := _near(b, visited.back().pos, 2 * TILE, visited)
			if next.is_empty():
				break
			visited.append(next[0])
			_strike(b, a, next[0], Seal.REED_ARC)
	if a.seals.has(Seal.COLD_CINDER) and a.shots % 3 == 0:
		for foe in _near(b, t.pos, TILE):
			Skills.status(foe.slows, int(a.value(Seal.COLD_CINDER)), 2)
	if a.seals.has(Seal.STAR_SHOWER) and a.shots % 5 == 0:
		for foe in _near(b, t.pos, 2 * TILE, [t]).slice(0, 3):
			_strike(b, a, foe, Seal.STAR_SHOWER)
	if a.seals.has(Seal.HELD_NOON) and a.shots % 8 == 0:
		for foe in b.enemies:
			if not foe.hidden and not foe.boss and absf(foe.pos.x - a.pos.x) <= a.reach:
				foe.root = maxf(foe.root, a.value(Seal.HELD_NOON))
