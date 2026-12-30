extends RefCounted
## Per-battle skill resolution. No mutable combat state is stored in the catalog.
const F := preload("res://arena/fighter.gd")
const Book := preload("res://arena/form_skills.gd")
const Region := preload("res://arena/core_catalog.gd")
const TILE := F.Rules.TILE
const HZ := 30
var delayed: Array[Dictionary] = []
var reveals := [-1, -1, -1]


static func data(a: F) -> Dictionary:
	return Book.CAST.get(a.skill_id, {})


static func ready(b, a: F, s: Dictionary) -> bool:
	return not s.is_empty() and b.tick >= a.next_skill and (a.shots + 1) % s.get("nth", 1) == 0


static func _priority(b, a: F, t: F, s: Dictionary) -> float:
	var lead := -t.pos.x
	var aim: String = s.get("aim", "fast" if a.role == F.ROLE.PIKE else "lead")
	match aim:
		"fast": lead += t.pace() * 1000
		"boss": lead += int(t.boss) * 1000
		"armor": lead += maxi(0, t.armor - F.strongest(t.breaks)) * 1000
		"hp": lead += t.hp * 1000
		"fresh": lead += int(not t.burning()) * 1000
		"runner": lead += int(t.runner()) * 1000
		"marked": lead += int(not t.marks.is_empty()) * 1000
		"pack":
			for foe in b.enemies:
				if foe.hp > 0 and not foe.hidden and t.pos.distance_to(foe.pos) <= s.radius * TILE:
					lead += 1000
	return lead


static func can_find(s: Dictionary) -> bool:
	return s.has("reveal") or s.has("show_row") or s.has("show_all")


static func target(b, a: F) -> F:
	var s := data(a)
	var use := ready(b, a, s)
	var best: F
	var score := -INF
	for foe in b.enemies:
		if foe.hp <= 0 or not a.reaches(foe):
			continue
		if foe.hidden and not (use and can_find(s)):
			continue
		var value := _priority(b, a, foe, s if use else {})
		if use and (s.has("runners") or s.has("all_runners")) and foe.runner():
			value += 100000
		if use and s.has("all_runners") and not foe.runner():
			value = -foe.pos.x
		if foe.hidden:
			value += 200000
		if value > score:
			best = foe
			score = value
	return best


static func _eligible(a: F, s: Dictionary, t: F) -> bool:
	if s.has("runners") and not t.runner():
		return false
	if s.has("first_runner") and (not t.runner() or a.skill_contacts.has(t.id)):
		return false
	if s.has("armored") and t.armor <= 0:
		return false
	return not s.has("burning") or t.burning()


static func _revealing_line(b, a: F, t: F, line: Array) -> Array:
	# Only the revealing attack can select burrowed followers.
	var candidates := line.duplicate()
	var direction := a.pos.direction_to(t.pos)
	for foe in b.enemies:
		if foe == t or not foe.hidden or foe.hp <= 0:
			continue
		var offset: Vector2 = foe.pos - t.pos
		if direction.dot(offset) > 0 and absf(direction.cross(offset)) < 22.0:
			candidates.append(foe)
	candidates.sort_custom(func(x, y): return x.pos.distance_to(t.pos) < y.pos.distance_to(t.pos))
	return candidates


static func _targets(b, a: F, t: F, s: Dictionary, line: Array) -> Array:
	var chosen := [t]
	if s.has("line"):
		if can_find(s):
			line = _revealing_line(b, a, t, line)
		for foe in line:
			if _eligible(a, s, foe):
				chosen.append(foe)
				if chosen.size() > s.line:
					break
		return chosen
	var others := []
	for foe in b.enemies:
		if foe == t or foe.hp <= 0 or (foe.hidden and not can_find(s)):
			continue
		if s.has("radius"):
			if t.pos.distance_to(foe.pos) <= s.radius * TILE:
				others.append(foe)
		elif s.has("row"):
			if Region.row(t.pos) == Region.row(foe.pos):
				others.append(foe)
		elif a.reaches(foe) and _eligible(a, s, foe):
			others.append(foe)
	others.sort_custom(func(x, y): return _priority(b, a, x, s) > _priority(b, a, y, s))
	if s.has("all_runners"):
		var lead := t
		for other in others:
			if other.pos.x < lead.pos.x:
				lead = other
		for other in others:
			if other.runner() or other == lead:
				chosen.append(other)
		if not t.runner() and t != lead:
			chosen.erase(t)
		return chosen
	var limit: int = s.get("count", 999 if s.has("row") or s.has("radius") else 1)
	chosen.append_array(others.slice(0, limit - 1))
	return chosen


static func allies(b, a: F) -> Array:
	var team := []
	for other in b.allies:
		if other != a and other.hp > 0 and other.group == a.group:
			team.append(other)
	return team


func begin(b, a: F, t: F, line: Array) -> Dictionary:
	var s := data(a)
	if s.is_empty() or a.next_skill > b.tick or a.shots % s.get("nth", 1) != 0:
		return {}
	if not _eligible(a, s, t):
		return {}
	if s.has("speed") and not s.has("stun") and allies(b, a).is_empty():
		return {}
	var targets := _targets(b, a, t, s, line)
	if s.has("line") and targets.size() == 1 and not (
			s.has("slow") or s.has("break") or s.has("root") or s.has("burn")
			or s.has("mark") or s.has("reveal") or s.has("hot_repeat")):
		return {}
	a.next_skill = b.tick + a.cooldown_ticks
	a.shots_cast = a.shots
	a.casts += 1
	a.skill_contacts[t.id] = true
	# A lethal first strike resolves death before surviving targets receive their burn.
	if s.has("death") or s.has("spread"):
		t.death_flames[a.id] = a.skill_id
	if s.has("show_all"):
		b.reveal_end = maxi(b.reveal_end, b.tick + s.show_all * HZ)
	if s.has("show_row"):
		var row := Region.row(t.pos)
		reveals[row] = maxi(reveals[row], b.tick + s.show_row * HZ)
	if can_find(s):
		for foe in b.enemies:
			if (s.has("show_all") or (s.has("show_row") and Region.row(foe.pos) == Region.row(t.pos))
					or foe in targets):
				foe.hidden = false
				var seconds: int = s.get("reveal", s.get("show_all", s.get("show_row", 0)))
				foe.revealed_until = maxf(foe.revealed_until, foe.age + seconds)
	if s.has("quick") and t.runner():
		a.fast_until = b.tick + s.quick[1] * HZ
	if s.has("speed"):
		for other in allies(b, a):
			status(other.haste_buffs, s.speed[0], s.speed[1])
			if s.has("pen"):
				status(other.pierce_buffs, s.pen, s.speed[1])
	var lead := t
	for foe in targets:
		if foe.pos.x < lead.pos.x:
			lead = foe
	return {"spec": s, "targets": targets, "center": t.pos, "lead": lead}


static func pierce(a: F, t: F, s: Dictionary) -> int:
	var n: int = s.get("pierce", 0)
	if s.has("alternating") and a.shots % 2 == 0:
		n += 20
	if t.boss:
		n += s.get("boss_pen", 0)
	return n


static func scale(a: F, t: F, cast: Dictionary) -> float:
	if cast.is_empty():
		return 1.0
	var s: Dictionary = cast.spec
	var pct: float = s.get("hit", s.get("burst", 100))
	if s.has("all_runners") and not t.runner():
		pct = s.lead_hit if cast.lead == t else 100
	if s.has("alternating") and a.shots % 2 == 1:
		pct += 20
	if s.has("far") and a.pos.distance_to(t.pos) > 3 * TILE:
		pct += s.far
	elif t.boss:
		pct += s.get("boss", 0)
	if t.boss:
		pct = s.get("boss_hit", pct)
	if t.hp < t.max_hp * 0.5:
		pct = s.get("low_hit", pct) + s.get("low", 0)
	if t.runner():
		pct = s.get("runner_double", pct) + s.get("runner", 0)
		if t.pace() > 0:
			pct = s.get("moving", pct)
		if t.pos.x < 408:
			pct += s.get("passed", 0)
	if not t.marks.is_empty():
		pct += s.get("marked", 0)
	if not t.slows.is_empty():
		pct += s.get("slowed", 0)
	if t.burning():
		pct = s.get("hot_hit", pct) + s.get("hot", 0)
	if t.armor > F.strongest(t.breaks):
		pct = s.get("armored_hit", pct)
	else:
		pct += s.get("bare", 0)
	return pct * 0.01


static func status(effects: Dictionary, magnitude: int, duration: float) -> void:
	effects[magnitude] = maxf(effects.get(magnitude, 0), duration)


static func ignite(a: F, t: F, value: float, seconds: int, tag: int) -> void:
	if t.hp <= 0:
		return
	var key := Vector2i(a.id, tag)
	if t.fire.is_empty() and t.burn_ticks == 0:
		t.burn_timer = HZ
	t.fire[key] = {"source": a.id, "power": value, "ticks": seconds, "tag": tag}


static func fire_damage(b, t: F) -> void:
	t.burn_timer -= 1
	if t.burn_timer > 0:
		return
	t.burn_timer = HZ
	var owner: F
	var damage := 0.0
	if t.burn_ticks > 0:
		owner = b.burn_source(t)
		damage = b.FX.burn_hit(owner)
		t.burn_ticks -= 1
	for key in t.fire.keys():
		var dot: Dictionary = t.fire[key]
		if dot.power > damage:
			owner = b._roster[dot.source]
			damage = dot.power
		dot.ticks -= 1
		if dot.ticks == 0:
			t.fire.erase(key)
	if owner:
		b._damage(owner, t, damage, true)
	if t.hp > 0:
		for id in t.death_flames.keys():
			if not t.fire.has(Vector2i(id, t.death_flames[id])):
				t.death_flames.erase(id)


static func remaining(b, t: F) -> float:
	var total := 0.0
	for i in 6:
		var amount := 0.0
		if t.burn_ticks > i:
			amount = b.FX.burn_hit(b.burn_source(t))
		for dot in t.fire.values():
			if dot.ticks > i:
				amount = maxf(amount, dot.power)
		total += amount
	return total


func _status(b, a: F, t: F, s: Dictionary) -> void:
	if t.hp <= 0:
		return
	var armored := t.armor > F.strongest(t.breaks)
	var stun: float = s.get("armored_stun", 0) if armored else 0
	if not t.boss:
		if s.has("root"):
			t.root = maxf(t.root, s.root + a.amount(F.I.MAGNET_CLOGS))
		t.stun = maxf(t.stun, s.get("stun", stun))
	var slow: Array = s.get("slow", [])
	if s.has("slow_runner") and t.runner():
		slow = s.slow_runner
	if t.boss:
		slow = s.get("boss_slow", slow)
	if not slow.is_empty():
		var strength: int = s.get("run_slow", slow[0]) if t.runner() else slow[0]
		var seconds: float = slow[1] + a.amount(F.I.RIVER_GLASS) + a.amount(F.I.TIDE_ATLAS)
		if a.wears(F.I.TIDE_ATLAS):
			strength += 3
		if s.has("after") and not t.boss:
			delayed.append({"at": b.tick + roundi(HZ * s.after), "foe": t,
				"slow": strength, "seconds": seconds})
		else:
			status(t.slows, strength, seconds)
	if s.has("mark"):
		status(t.marks, s.mark[0], s.mark[1])
	var strip: Array = s.get("break", [])
	if t.boss:
		strip = s.get("boss_break", strip)
	if not strip.is_empty():
		status(t.breaks, strip[0], strip[1])
	var burn: Array = s.get("burn", [])
	if t.runner():
		burn = s.get("runner_burn", burn)
	if not burn.is_empty():
		var damage: float = burn[0] + b.FX.burn_hit(a) - 2
		if s.has("double_ticks") and t.runner():
			damage *= 2
		ignite(a, t, damage, burn[1], a.skill_id)
		if s.has("death") or s.has("spread"):
			t.death_flames[a.id] = a.skill_id


func resolve(b, a: F, primary: F, cast: Dictionary) -> void:
	if cast.is_empty():
		return
	var s: Dictionary = cast.spec
	var radius: float = s.get("radius", 0) * TILE
	for t in cast.targets:
		var repeat: float = s.get("repeat", 0)
		if t.runner():
			repeat = s.get("run_repeat", s.get("runner_double", repeat))
			if t.pace() > 0:
				repeat = s.get("moving", repeat)
		if t.boss:
			repeat = s.get("boss_repeat", repeat)
		if t.burning():
			repeat = s.get("hot_repeat", repeat)
		var bypass := pierce(a, t, s)
		if t != primary:
			var hit: float = s.get("extra", s.get("splash", s.get("burst", 0)))
			var armored: bool = s.has("armored_hit") and t.armor > F.strongest(t.breaks)
			if s.has("hit") or armored or (s.has("hot_hit") and t.burning()):
				hit = scale(a, t, cast) * 100
			if s.has("twice_runner") and t.runner():
				hit *= 2
			if hit > 0:
				hit += a.amount(F.I.SPLIT_SHAFT)
				_extra(b, a, t, a.form_hit * hit * 0.01, bypass, a.shots)
		_status(b, a, t, s)
		if t.root > 0:
			repeat = s.get("root_repeat", repeat)
		if s.has("all_runners") and t.runner() and t == cast.lead:
			repeat = s.lead_hit
		for i in (s.get("times", 2) - 1 if repeat > 0 else 0):
			_extra(b, a, t, a.form_hit * repeat * 0.01, bypass, a.shots)
		if s.has("later"):
			delayed.append({"at": b.tick + HZ, "actor": a, "foe": t, "pct": s.later,
				"shot": a.shots})
	for i in range(1, s.get("waves", 1)):
		delayed.append({"at": b.tick + HZ * i, "actor": a, "pos": cast.center, "radius": radius,
			"except": primary if s.has("splash") else null, "spec": s, "shot": a.shots,
			"pct": s.get("again", s.get("burst", s.get("splash", 0)))})


static func _extra(b, a: F, t: F, amount: float, bypass: int, shot: int) -> void:
	b._damage(a, t, amount, false, true, false, bypass, false, false, shot)


func on_death(b, dead: F) -> void:
	for id in dead.death_flames:
		var a: F = b._roster[id]
		var s: Dictionary = Book.CAST[dead.death_flames[id]]
		for other in b.enemies.duplicate():
			if other.hp <= 0 or other.hidden or other.pos.distance_to(dead.pos) > TILE:
				continue
			if s.has("spread"):
				ignite(a, other, 11 + b.FX.burn_hit(a) - 2, 4, 203)
			else:
				b._damage(a, other, a.form_hit * s.death * 0.01, false, true)


func tick(b) -> void:
	for foe in b.enemies:
		if foe.hidden and reveals[Region.row(foe.pos)] >= b.tick:
			foe.hidden = false
	for a in b.allies:
		if a.hp <= 0 or a.age < a.lock_until or not data(a).has("sight"):
			continue
		var sight = data(a).sight
		for foe in b.enemies:
			if not foe.hidden:
				continue
			if sight is String:
				if Region.row(foe.pos) == a.start_row:
					foe.hidden = false
			elif a.pos.distance_to(foe.pos) <= sight * TILE:
				foe.hidden = false
	for event in delayed.duplicate():
		if event.at > b.tick:
			continue
		delayed.erase(event)
		if event.has("slow"):
			status(event.foe.slows, event.slow, event.seconds)
		elif event.has("foe"):
			_extra(b, event.actor, event.foe, event.actor.form_hit * event.pct * 0.01, 0, event.shot)
		else:
			for t in b.enemies.duplicate():
				if t.hp <= 0 or t.hidden or t == event.except:
					continue
				if t.pos.distance_to(event.pos) <= event.radius:
					var raw: float = event.actor.form_hit * event.pct * 0.01
					_extra(b, event.actor, t, raw, event.spec.get("pierce", 0), event.shot)
					_status(b, event.actor, t, event.spec)
