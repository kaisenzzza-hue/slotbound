extends RefCounted
## One wave of formation bonuses. Membership is frozen at deployment.
const Catalog := preload("res://arena/core_catalog.gd")
const C := Catalog.Id
const F := preload("res://arena/fighter.gd")
const Gear := preload("res://arena/gear_effects.gd")
const TILE := F.Rules.TILE
const HZ := 30

var slots: Array = []
var starters: Array = []
var group := -1
var start := -1
var end := -1
var now := 0
var burst := false
var fired := {}


func prepare(fight, team: Array, ids: Array) -> void:
	slots = ids.duplicate()
	slots.erase(-1)
	slots.erase(-1)
	starters = team.duplicate(true)
	for i in team.size():
		var a: F = fight.allies[i]
		a.start_row = Catalog.row(a.pos)
		a.group = Catalog.column(a.pos)
		for id in slots:
			if Catalog.eligible(id, team[i], team, -1):
				a.cores.append(id)


func available(fight, index: int) -> bool:
	if start >= 0 or index not in [0, 1, 2]:
		return false
	if fight.outcome != fight.PLAYING or fight.paused:
		return false
	for a in fight.allies:
		if a.group == index and a.hp > 0:
			return true
	return false


func ring(fight, index: int) -> bool:
	if not available(fight, index):
		return false
	group = index
	start = fight.tick
	now = start
	end = start + 5 * HZ
	for i in starters.size():
		var a: F = fight.allies[i]
		for id in slots:
			if id not in a.cores and Catalog.eligible(id, starters[i], starters, group):
				a.cores.append(id)
			if id == C.ROUNDELAY and id in a.cores:
				end = start + 195
				fired[id] = true
	end += fight.bonus.extra
	if C.BEACON_WICK in slots:
		fired[C.BEACON_WICK] = true
		fight.reveal_end = maxi(fight.reveal_end, start + 5 * HZ)
		for foe in fight.enemies:
			if foe.role == F.Book.MOLE:
				foe.hidden = false
				foe.revealed_until = maxf(foe.revealed_until, foe.age + 5)
	return true


func ringing() -> bool:
	return start >= 0 and now <= end


func _active(a: F, id: int, condition := true) -> bool:
	if condition and id in a.cores:
		fired[id] = true
		return true
	return false


func tick(fight) -> void:
	now = fight.tick
	for a in fight.allies:
		if a.hp <= 0:
			continue
		a.coverage = ringing() and a.group == group
		if _active(a, C.RELAY, now > end and now <= end + 60):
			a.coverage = true
		if _active(a, C.SHELL_CHOIR, now > end + 60 and now <= end + 150):
			a.coverage = true
		if _active(a, C.MILL_WHEEL, now >= 270 and now % 270 < 120):
			a.coverage = true
			a.reach += 2 * TILE
		for id in [C.LONG_BRIDGE, C.ARCH_KEEPER, C.OLD_OAK]:
			if _active(a, id):
				a.reach += TILE
		if C.TRAIL_LANTERN in a.cores:
			for foe in fight.enemies:
				if foe.hidden and Catalog.row(foe.pos) == a.start_row:
					foe.hidden = false
					foe.revealed_until = foe.age + 3.0
					fired[C.TRAIL_LANTERN] = true
		if not burst and C.BRAMBLE_MARCH in a.cores:
			_march(fight, a.start_row)
	for foe in fight.enemies.duplicate():
		if foe.hp > 0 and foe.torch_left > 0 and now >= foe.torch_next:
			foe.torch_left -= 1
			foe.torch_next += HZ
			fight._damage(fight._roster[foe.torch_owner], foe, 5.0, true)


func _march(fight, row: int) -> void:
	var targets := []
	for foe in fight.enemies:
		if foe.hp > 0 and not foe.hidden and Catalog.row(foe.pos) == row:
			targets.append(foe)
			if targets.size() == 4:
				break
	if targets.size() != 4:
		return
	burst = true
	fired[C.BRAMBLE_MARCH] = true
	for a in fight.allies:
		if a.hp > 0 and a.start_row == row and C.BRAMBLE_MARCH in a.cores:
			for foe in targets:
				fight._damage(a, foe, a.form_hit * 1.2, false, true)


func haste(a: F, target: F) -> float:
	var value := 0.0
	if _active(a, C.OPEN_CHANNEL):
		value += 0.15
	if _active(a, C.TWIN_PINES):
		value += 0.22
	if _active(a, C.APPRENTICES):
		value += 0.25
	if _active(a, C.STILL_BRASS, ringing()):
		value += 0.12
	if _active(a, C.AFTERTONE, now > end and now <= end + 120):
		value += 0.26
	if _active(a, C.CROWN_TOLL, ringing() and now - start <= 120):
		value += 0.50
	if _active(a, C.MIRROR_BUD):
		value += 0.14
	if _active(a, C.SEED_CIRCLE, not target.slows.is_empty()):
		value += 0.18
	return value


func pierce(a: F, primary: bool) -> int:
	var amount := 0
	if _active(a, C.FORD_STONE):
		amount += 12
	if _active(a, C.ROOT_SCHOOL) or _active(a, C.WILD_CONCORD):
		amount += 10
	if _active(a, C.CROWN_TOLL, ringing() and now - start <= 120):
		amount += 20
	if _active(a, C.FIRST_LIGHT, primary and a.shots == 1):
		amount += 15
	if _active(a, C.SUN_CAUSEWAY, primary and a.shots % 5 == 0):
		amount += 100
	return amount


func _paired(fight, a: F, target: F) -> bool:
	for other in fight.allies:
		if other == a or other.hp <= 0 or other.start_row != a.start_row:
			continue
		if other.role + a.role == 1 and fight._target(other) == target:
			return true
	return false


func multiplier(fight, a: F, target: F) -> float:
	var value := 1.0
	if _active(a, C.LAST_CROSSING, target.pos.x > Gear.EDGE):
		value += 0.25
	if _active(a, C.SECOND_ECHO, ringing() and end - now < 60):
		value += 0.30
	if _active(a, C.QUIET_HOUR, start < 0):
		value += 0.10
	if _active(a, C.MIXED_LINE):
		value += 0.15
	if _active(a, C.COLD_FRONT, not target.slows.is_empty()):
		value += 0.15
	if _active(a, C.RISING_MIST, target.hp < target.max_hp * 0.5):
		value += 0.18
	if _active(a, C.CLOVER_FORD):
		value += 0.32
	if _active(a, C.SUN_CAUSEWAY, a.shots % 5 == 0):
		value += 0.40
	if _active(a, C.TWIN_HAMMERS, ringing()):
		value += 0.16
	if _active(a, C.SCOUT_PACT):
		value += 0.08
	if _active(a, C.AMBER_RESERVE, target.armor > 0):
		value += 0.24
	if _active(a, C.FIRST_LIGHT, a.shots == 1):
		value += 0.45
	if C.FORGE_PACT in a.cores and _active(a, C.FORGE_PACT, _paired(fight, a, target)):
		value += 0.28
	if _active(a, C.WILD_CONCORD):
		value += 0.30
	return value


func _splash(fight, a: F, victim: F, radius: float, ratio: float) -> void:
	for other in fight.enemies.duplicate():
		if other == victim or other.hidden or other.hp <= 0:
			continue
		if other.pos.distance_to(victim.pos) <= radius:
			fight._damage(a, other, a.form_hit * ratio, false, true)


func _ring_hit(a: F, target: F) -> void:
	if _active(a, C.REED_SPRING, a.first_ring):
		target.slows[35] = maxf(2, target.slows.get(35, 0))
	if _active(a, C.GILT_NOTE, a.first_ring):
		F.extend(target.marks, 20, 4)
	if _active(a, C.TORCH_SONG, target.torch_owner == 0):
		target.torch_owner = a.id
		target.torch_next = now + HZ
		target.torch_left = 3
	if _active(a, C.IRON_PEAL):
		F.extend(target.breaks, 35, 4)


func on_hit(fight, a: F, target: F, line: Array, burning: bool, timber: bool) -> void:
	if _active(a, C.TIMBER_RUN, timber):
		for i in mini(2, line.size()):
			fight._damage(a, line[i], a.form_hit * 0.65, false, true)
	if _active(a, C.RIDGE_FIRE, a.shots % 4 == 0):
		_splash(fight, a, target, TILE, 0.35)
	if _active(a, C.ASH_CHORUS, ringing() and burning):
		_splash(fight, a, target, 2 * TILE, 0.70)
	if target.hp <= 0:
		if ringing():
			a.first_ring = false
		return
	if _active(a, C.BRIAR_TURN, target.runner() and not a.caught.has(target.id)):
		target.slows[30] = maxf(target.slows.get(30, 0), 2.0)
		a.caught[target.id] = true
	if _active(a, C.THORN_BEND, target.runner() and not target.boss and now >= a.runner_ready):
		target.root = maxf(target.root, 1.5)
		a.runner_ready = now + 150
	if ringing():
		_ring_hit(a, target)
		if _active(a, C.DOUBLE_CHIME, a.first_ring):
			fight._damage(a, target, a.form_hit * 0.45, false, true)
		a.first_ring = false
	if _active(a, C.SIXTH_VERSE, a.shots % 6 == 0):
		fight._damage(a, target, a.form_hit * 0.85, false, true)
	if _active(a, C.WICK_KEEPER):
		fight._damage(a, target, a.form_hit * 0.20, false, true)


func on_kill(fight, a: F, dead: F, reaction: bool) -> void:
	if C.TIMBER_RUN in a.cores:
		a.timber = true
	if reaction:
		return
	if _active(a, C.SEED_BURST, a.kills % 3 == 0):
		_splash(fight, a, dead, 2 * TILE, 0.90)
	if C.SPORESONG not in a.cores:
		return
	var remaining: float = dead.torch_left * 5.0 + fight.Skills.remaining(fight, dead)
	if remaining <= 0:
		return
	var closest: F
	for other in fight.enemies:
		if other.hp <= 0 or other.hidden or Catalog.row(other.pos) != Catalog.row(dead.pos):
			continue
		if not closest or dead.pos.distance_to(other.pos) < dead.pos.distance_to(closest.pos):
			closest = other
	if closest:
		fired[C.SPORESONG] = true
		fight._damage(a, closest, remaining * 0.60, true, true)
