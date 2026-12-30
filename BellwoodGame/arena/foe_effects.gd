extends "res://arena/foe_march.gd"
## Only encounters from the expanded campaign use the new powers.
const THRESHOLDS := {
	14:[0.5], 27:[0.75,0.30], 33:[0.30], 48:[0.5], 51:[0.70,0.35], 56:[0.60],
	59:[0.5], 64:[0.65,0.30], 76:[0.75,0.5,0.25]
}


static func warning(f: F) -> String:
	var id := f.role + 1
	if id == 75:
		return "RESISTS " + ("BASICS" if f.triggers % 2 == 0 else "SKILLS")
	if f.age < f.last_proc + 1:
		return f.skill_name + "!"
	if id in PERIODS:
		var wait: float = PERIODS[id] * (f.triggers + 1) - f.age
		return "%s %.1fS" % [f.skill_name, maxf(0, wait)]
	if id in MILESTONES:
		for n in MILESTONES[id]:
			if n > f.tile:
				var remaining: float = (n * SECONDS - f.journey) * f.speed / maxf(1, f.pace())
				return "%s %.1fS" % [f.skill_name, remaining]
	var stages: Array = THRESHOLDS.get(id, [0.5] if id == 9 else [0.7, 0.35] if id < 12 else [])
	if f.stage < stages.size():
		return "%s AT %d%%" % [f.skill_name, roundi(stages[f.stage] * 100)]
	return "MIRROR / RANGE HEALS" if id == 51 and f.age < f.resist_until else "FINAL PHASE"


func threshold(b, f: F) -> void:
	var id := f.role + 1
	if id not in THRESHOLDS:
		return
	var points: Array = THRESHOLDS[id]
	while f.triggers < points.size() and f.hp <= points[f.triggers] * f.max_hp:
		proc(f)
		match id:
			14:
				for other in followers(b, f).slice(0, 2):
					other.shell_until = other.age + 3
					_passive(b, other, other.role + 1)
			27:
				for a in column(b.allies, busiest(b.allies, true)): pause(a, 1.5)
			33:
				f.base_armor = 0
				f.armor = 0
				for a in nearby(b.allies, f, 60): delay(a, 1)
			48: flood_end = b.tick + 150
			51: f.resist_until = f.age + 2
			56:
				var targets := nearby(b.allies, f)
				if targets: f.pos = f.pos.move_toward(targets[0].pos, 45)
			59: b._summon(51, Vector2(544, f.pos.y))
			64:
				for i in 3: b._summon(51, Vector2(510, lane_y(i)))
				f.shell_until = f.age + 3
				f.armor = f.base_armor + 20
			76:
				for a in in_row(b.allies, busiest(b.allies)): cut_range(a, 2, 2)
				f.pos.y = lane_y(busiest(b.allies, false, true))


static func on_defeat(b, f: F) -> void:
	match f.role + 1:
		52:
			var targets := nearby(b.allies, f, TILE)
			if targets: delay(targets[0], 0.5)
		53:
			for other in nearby(b.enemies, f, 60).slice(0, 2): rush(other, 0.5, 2)
	for other in nearby(b.enemies, f, 60):
		if other.role + 1 == 61 and other.triggers < 3:
			other.base_armor += 10
			other.armor += 10
			proc(other)


static func intercept(b, a: F, t: F) -> bool:
	if a.charm_id:
		var owner := a.charm_id
		a.charm_id = 0
		for foe in b.enemies:
			if foe.id == owner and foe.hp > 0:
				b.restore(foe, foe, 18)
				return true
	if t.role + 1 == 51 and t.age < t.resist_until and a.reach >= 120:
		b.restore(t, t, 6)
		return true
	return false


static func direct(b, a: F, t: F) -> void:
	t.received += 1
	match t.role + 1:
		29:
			if t.received == 3: delay(a, 0.7)
		45:
			if t.received % 3 == 0:
				F.extend(nearby(b.allies, t)[0].speed_cuts, 20, 2)
		74:
			if t.received >= 5:
				var next := followers(b, t)
				if next:
					step_west(b, next[0], TILE)
					t.received = 0
					proc(t)


static func attack_factor(a: F) -> float:
	var amount := 0.70 if a.age < a.weak_until else 1.0
	if a.weak_hits > 0:
		a.weak_hits -= 1
		amount *= 0.65
	if a.half_hit:
		a.half_hit = false
		amount *= 0.5
	return amount


func mitigate(b, a: F, t: F, hit: float, direct_hit: bool, burn: bool, cast: bool) -> float:
	var id := t.role + 1
	if direct_hit:
		direct(b, a, t)
		if id == 19 and t.received == 1:
			return 0
		if id == 71 and t.age < t.resist_until:
			return 0
		for zone in fog:
			if Zones.row(zone.pos) == row(t) and t.pos.x <= zone.pos.x and (
					t.pos.x >= zone.pos.x - 90):
				hit *= 0.75
				break
	if id == 67 and not burn and a.start_row != row(t) and t.age < t.resist_until:
		return 0
	if id == 75 and not burn and (direct_hit and not cast) == (t.triggers % 2 == 0):
		hit *= 0.55
	if t.ward_pool and b.tick < t.ward_pool.until:
		var absorbed := minf(t.ward_pool.left, hit)
		t.ward_pool.left -= absorbed
		hit -= absorbed
	return hit
