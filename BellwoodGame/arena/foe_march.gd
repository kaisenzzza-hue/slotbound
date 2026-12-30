extends "res://arena/foe_targets.gd"
## A movement milestone is 0.6 active seconds, including time engaged in melee.
## This lets a blocked enemy use its skill without running to a fixed destination.
const SECONDS := 0.6
const MILESTONES := {
	12:[6], 13:[4], 15:[6], 16:[3], 18:[5], 21:[4,8], 22:[6], 23:[5],
	25:[3,7], 28:[5], 31:[4], 34:[5], 36:[4,8], 38:[3,6,9],
	40:[3], 41:[6], 42:[5], 46:[3], 47:[5], 49:[4,7],
	54:[4], 55:[5], 57:[6], 58:[4,8], 60:[3], 63:[3,6,9],
	65:[3], 66:[4], 67:[4], 68:[5], 69:[6], 70:[4], 72:[3], 77:[4,8]
}
const PERIODS := {20:5, 26:4, 32:4, 35:5, 37:6, 50:5, 62:5, 71:4, 73:4, 75:3}


func tick(b) -> void:
	for zone in fog.duplicate():
		if b.tick >= zone.until:
			fog.erase(zone)
	for f: F in b.enemies.duplicate():
		if f.hp <= 0:
			continue
		var id := f.role + 1
		if id in MILESTONES or id in [39, 44]:
			_march(b, f, id)
		if id in PERIODS:
			var interval: float = PERIODS[id]
			if f.age + 0.00001 >= (f.triggers + 1) * interval:
				_periodic(b, f, id)
				proc(f)
		_passive(b, f, id)
		if f.boss and f.warning_at > 0 and b.tick >= f.warning_at:
			f.warning_at = 0
			b.motion.blast(b.tick, f.danger)
			for a in nearby(b.allies, f):
				if a.pos.distance_to(f.danger) <= 45:
					b._damage(f, a, f.hit * 0.75)
	for ally in b.allies:
		if not ally.range_cuts.is_empty():
			ally.reach = maxf(27, ally.reach - 24 * F.strongest(ally.range_cuts))


func _march(b, f: F, id: int) -> void:
	if id == 15 and f.flight:
		f.root = 0
	if f.stun > 0 or f.root > 0 or f.flee > 0:
		return
	f.journey += b.STEP * f.pace() / f.speed
	var n := floori((f.journey + 0.00001) / SECONDS)
	if n == f.tile:
		return
	f.tile = n
	if n in MILESTONES.get(id, []):
		_cross(b, f, id)
		proc(f)


func _passive(b, f: F, id: int) -> void:
	var armor := 0
	match id:
		17:
			for other in nearby(b.enemies, f, TILE):
				if other.role == f.role:
					armor = 15
					break
		24:
			if f.hp < 0.4 * f.max_hp and f.triggers == 0:
				for other in nearby(b.enemies, f, 60):
					if other.role + 1 == 15:
						other.hp = 0
						b.restore(f, f, 54)
						proc(f)
						break
		39, 44:
			var water: bool = f.tile in range(4, 8) or (b.tick < flood_end and f.tile in range(3, 10))
			if id == 39:
				f.slow_scale = 0.5 if water else 1.0
			elif water:
				armor = 35
		43:
			if f.triggers == 0:
				for other in living(b.enemies):
					if other == f or other.speed >= f.speed or row(other) != row(f):
						continue
					if f.pos.x > other.pos.x:
						f.passed[other.id] = true
					elif f.passed.has(other.id):
						rush(f, 0.6, 1)
						proc(f)
						break
		47:
			if f.leap_at > 0:
				if f.root > 0:
					f.leap_at = 0
				elif f.age + 0.00001 >= f.leap_at:
					step_west(b, f, 60)
					f.journey = 7 * SECONDS
					f.leap_at = 0
	if id in [17, 44] or f.shell_until > 0:
		f.armor = f.base_armor + armor + (20 if f.age < f.shell_until else 0)


func _cross(b, f: F, id: int) -> void:
	var line := ordered(in_row(b.allies, row(f)))
	var near := nearby(b.allies, f)
	if near.is_empty():
		return
	match id:
		12: rush(f, 0.5, 2)
		13: cut_range(near[0], 1, 3)
		15: f.flight = false
		16: F.extend(ordered(b.allies)[0].speed_cuts, 25, 2)
		18:
			if line: cut_range(ordered(line, "reach")[0], 2, 2)
		21: b._summon(14, f.pos)
		22:
			for a in column(b.allies, 1): delay(a, 0.6)
		23:
			f.armor = maxi(0, f.armor - 25)
			f.base_armor = f.armor
			f.resist_until = f.age + 3
		25:
			for a in line: cut_range(a, 1, 3)
		28:
			if f.slows.is_empty(): step_west(b, f, 18)
		31: cut_range(ordered(b.allies)[0], 1, 4)
		34:
			if line: ordered(line, "hit")[0].weak_hits = 3
		36:
			for a in line: delay(a, 0.5)
		38:
			var group := 3 - int(f.tile / 3.0)
			b.restore(f, f, 35 * column(b.allies, group).size())
		40:
			for other in nearby(b.enemies, f, TILE):
				other.slows.erase(F.strongest(other.slows))
		41:
			pause(near.front(), 0.4)
			cut_range(near.back(), 1, 2)
		42:
			fog.append({"pos": f.pos, "until": b.tick + 60})
		46:
			for a in column(b.allies, busiest(b.allies, true)): cut_range(a, 2, 3)
		47:
			pause(f, 1)
			f.leap_at = f.age + 1
		49:
			for a in column(b.allies, 1): a.steam_until = a.age + 2
		54:
			for a in line:
				if a.group > 0: cut_range(a, 1, 3)
		55:
			var top: F = ordered(b.allies, "hit")[0]
			top.lure_id = f.id
			top.lure_until = top.age + 2
		57:
			for other in followers(b, f).slice(0, 2): step_west(b, other, TILE)
		58: near[0].lock_until = near[0].age + 2
		60: F.extend(near.back().speed_cuts, 50, 4)
		63:
			for a in in_row(b.allies, row(ordered(b.allies, "hit")[0])):
				a.weak_until = a.age + 2
		_: _veil(b, f, id, line)


func _veil(b, f: F, id: int, line: Array) -> void:
	var opposite := 2 - row(f)
	if opposite == 1:
		opposite = 0 if in_row(b.allies, 0).size() <= in_row(b.allies, 2).size() else 2
	var across := ordered(in_row(b.allies, opposite))
	match id:
		65:
			if across: delay(across.front(), 0.8)
		66:
			if across: cut_range(ordered(across, "reach").front(), 2, 3)
		67: f.resist_until = f.age + 3
		68:
			if line: line.back().reverse_until = line.back().age + 2
		69:
			if line.size() > across.size(): f.pos.y = lane_y(opposite)
		70:
			var candidates := ordered(in_row(b.enemies, opposite))
			candidates.erase(f)
			if candidates:
				var other: F = candidates[0]
				var y := f.pos.y
				f.pos.y = other.pos.y
				other.pos.y = y
		72:
			f.ward_pool = {"left": 60.0, "until": b.tick + 120}
			for other in followers(b, f).slice(0, 2): other.ward_pool = f.ward_pool
		77:
			for i in 3:
				var group := ordered(in_row(b.allies, i))
				for a in group.slice(0, maxi(0, group.size() - 1)): pause(a, 2)


func _periodic(b, f: F, id: int) -> void:
	var group := living(b.allies)
	if group.is_empty():
		return
	match id:
		20:
			var line := ordered(in_row(group, row(f)), "hit")
			if line: line[0].weak_until = line[0].age + 2
		26: F.extend(nearby(group, f)[0].speed_cuts, 40, 3)
		32:
			if f.root <= 0: step_west(b, f, TILE)
		35:
			for other in followers(b, f, 90).slice(0, 3): rush(other, 0.4, 2)
		37:
			var strongest: F = ordered(group, "hit")[0]
			pause(strongest, 1)
			strongest.charm_id = f.id
		50:
			for a in in_row(group, busiest(group)): a.half_hit = true
		62:
			for a in group:
				if not b.cores.ringing() or a.group != b.cores.group:
					F.extend(a.speed_cuts, 20, 1.5)
		71: f.resist_until = f.age + 1
		73:
			for i in 3:
				var targets := ordered(in_row(group, i))
				if targets: delay(targets[f.triggers % targets.size()], 1)
		75: f.resist_until = f.age + 3
