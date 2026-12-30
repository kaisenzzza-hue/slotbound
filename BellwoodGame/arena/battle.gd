extends RefCounted
## Fixed-step army combat. The campaign book supplies counts and arrival times only.

enum { PLAYING, WIN, LOSS }
const Awakening := preload("res://arena/awakening.gd")
const Balance := preload("res://arena/balance.gd")
const FX := preload("res://arena/gear_effects.gd")
const CoreEffects := preload("res://arena/core_effects.gd")
const Skills := preload("res://arena/skills.gd")
const Imprints := preload("res://arena/imprints.gd")
const I := FX.I
const Book := preload("res://game/wave_book.gd")
const Rules := preload("res://arena/rules.gd")
const Fighter := preload("res://arena/fighter.gd")
const Map := preload("res://arena/encounters.gd")
const Motion := preload("res://arena/motion.gd")
const Powers := preload("res://arena/foe_effects.gd")
const TraitEffects := preload("res://arena/trait_effects.gd")
const ROLE := Rules.Role
const FORM := Rules.FORM
const STEP := 1.0 / 30.0
const LIMIT := 90
const MIN_POS := Vector2(237, 143)
const MAX_POS := Vector2(579, 269)

const MODES := ["STORY", "STANDARD", "VETERAN"]
var edition := Balance.CURRENT
var difficulty := 1
var wave: int
var region: int
var powers := Powers.new()
var traits := TraitEffects.new()
var cores := CoreEffects.new()
var skills := Skills.new()
var imprints := Imprints.new()
var bonus: Dictionary
var broken_kills := 0
var slow_kills := 0
var early_runners := 0
var early_fragments := 0
var early_moles := 0
var ring_rows := {}
var spent: Array[int] = []
var ally_fell := false
var reveal_end := 0
var allies: Array[Fighter] = []
var enemies: Array[Fighter] = []
var motion := Motion.new()
var outcome := PLAYING
var paused := false
var speed := 1
var tick := 0
var entered := {}
var spawned := 0
var defeated := 0
var arrivals: Array[Dictionary] = []
var _cursor := 0
var _fraction := 0.0
var _roster: Dictionary[int, Fighter] = {}


static func percent(level: int, number: int) -> int:
	# Veteran builds up to the first boss so a lone opening Ward can still win.
	return Balance.difficulty(level, number)


func _init(number: int, team: Array[Dictionary], pouch: Array = [], levels := {},
		sockets: Array = [], rewards := {}, route := 0, ledger := {}, level := 1,
		version := Balance.CURRENT) -> void:
	edition = version
	difficulty = level
	region = route
	wave = number
	bonus = {"moth": false, "guard": 0, "extra": 0, "haste": 0.0, "reach": 0, "boss": false}
	bonus.merge(rewards, true)
	for unit in team:
		var actor := Fighter.new(unit.id, unit.role, unit.pos, unit)
		if version == Balance.LEGACY and unit.role == ROLE.PIKE:
			actor.max_hp = Rules.health(ROLE.PIKE, unit.rank, true)
			actor.hp = actor.max_hp
			actor.speed = 67
		FX.prepare(actor, unit, pouch, levels)
		actor.base_reach += bonus.reach
		actor.reach = actor.base_reach
		allies.append(actor)
		_roster[actor.id] = actor
	cores.prepare(self, team, sockets)
	traits.prepare(self, ledger)
	arrivals = _orders()
	_arrive()
	imprints.open(self)
	Awakening.open(self)


func result_xp(actor: Fighter) -> int:
	return mini(Fighter.Growth.CAP, actor.xp + int(outcome == WIN and actor.ally))


func _orders() -> Array[Dictionary]:
	return Map.schedule(region, wave, edition == Balance.LEGACY)


func long_mode() -> bool:
	return false


func boss_wave() -> bool:
	return wave % 4 == 0


func scheduled_boss() -> int:
	# Watch escorts can arrive before their leader. Keep the ID after the wave ends.
	for entry in arrivals:
		if Book.profile(entry.kind).boss:
			return entry.kind
	return -1


static func entrance(index: int) -> Vector2:
	# Scatter arrivals across the far edge. No enemy is tied to a row or route.
	var angle := index * 2.11
	return Vector2(564.0 - 10.0 * cos(angle), 206.0 + 53.0 * sin(angle))


func pending() -> int:
	return arrivals.size() - _cursor


func until_arrival() -> int:
	if pending() <= 0 or not enemies.is_empty() or outcome != PLAYING:
		return 0
	return maxi(0, arrivals[_cursor].second * 30 - tick)


func alive(team: Array[Fighter]) -> int:
	var count := 0
	for actor in team:
		if actor.hp > 0:
			count += 1
	return count


func _enemy_stats(kind: int, elite: bool) -> Dictionary:
	return Balance.profile(kind, region, wave, long_mode(), elite, difficulty, edition)


func _summon(kind: int, at: Vector2, elite := false) -> void:
	entered[kind] = true
	spawned += 1
	var enemy := Fighter.new(-spawned, kind, at.clamp(MIN_POS, MAX_POS))
	var stats := _enemy_stats(kind, elite)
	enemy.elite = stats.elite
	enemy.max_hp = stats.hp
	enemy.hp = enemy.max_hp
	enemy.hit = stats.hit
	enemies.append(enemy)


func burn_source(enemy: Fighter) -> Fighter:
	return _roster[enemy.burn_owner]


func _arrive() -> void:
	while pending() > 0 and arrivals[_cursor].second * 30 <= tick:
		_summon(arrivals[_cursor].kind, entrance(_cursor), arrivals[_cursor].get("elite", false))
		_cursor += 1


func advance(seconds: float) -> void:
	if paused or outcome != PLAYING or not is_finite(seconds) or seconds <= 0:
		return
	_fraction += seconds * speed
	while _fraction + 0.00000001 >= STEP and outcome == PLAYING:
		_fraction -= STEP
		_step()


func _step() -> void:
	tick += 1
	motion.expire(tick)
	_arrive()
	# Take a snapshot. Fresh summons start moving next tick.
	var turn := allies + enemies
	for actor in turn:
		if actor.hp <= 0:
			continue
		actor.advance(STEP)
		if tick < reveal_end:
			actor.hidden = false
			if not actor.ally and actor.role == Book.MOLE:
				actor.revealed_until = actor.age + (reveal_end - tick) * STEP
		if actor.burn_ticks > 0 or not actor.fire.is_empty():
			Skills.fire_damage(self, actor)
	for ally in allies:
		if ally.hp > 0 and (not ally.gear.is_empty() or not cores.slots.is_empty()
				or ally.seals.has(16) or (ally.badges and ally.badges.low)):
			FX.tick(self, ally)
	for scout in allies:
		if scout.awake and scout.role == ROLE.MOTH:
			Awakening.scout(self, scout)
	skills.tick(self)
	imprints.tick(self)
	if region >= 0:
		powers.tick(self)
	if bonus.moth:
		_scout()
	if not cores.slots.is_empty() or cores.start >= 0:
		cores.tick(self)
	for actor in turn:
		if actor.hp > 0:
			_act(actor)
	traits.finish_tick(self)
	for bell in allies:
		if bell.awake and bell.role == ROLE.BELL:
			Awakening.rescue(self, bell)
	# A second pass resolves crowding when several melee actors enter together.
	for pass_index in 2:
		_separate(turn)
	for a in allies:
		if a.hp <= 0 and not a.fell:
			motion.fall(a, tick)
	for i in range(enemies.size() - 1, -1, -1):
		if enemies[i].hp <= 0:
			motion.fall(enemies[i], tick)
			enemies.remove_at(i)
	if alive(allies) == 0:
		outcome = LOSS
	elif enemies.is_empty() and pending() == 0:
		outcome = WIN
	elif tick >= LIMIT * 30:
		outcome = LOSS


func _scout() -> void:
	for foe in enemies:
		if foe.hidden:
			for a in allies:
				if a.hp > 0 and a.pos.distance_to(foe.pos) <= Rules.TILE:
					foe.hidden = false
					break


func _separate(turn: Array[Fighter]) -> void:
	for i in turn.size():
		var a := turn[i]
		if a.hp <= 0 or a.hidden:
			continue
		for j in range(i):
			var b := turn[j]
			if b.hp <= 0 or b.hidden:
				continue
			var delta := a.pos - b.pos
			var distance := delta.length()
			var span := 28.0 if a.ally == b.ally else 26.0
			if a.boss or b.boss:
				span += 4.0 if a.ally == b.ally else 2.0
			if distance >= span:
				continue
			var axis := delta.normalized() if distance > 0 else Vector2.DOWN
			var push := axis * (span - distance) * 0.5
			a.pos = (a.pos + push).clamp(MIN_POS, MAX_POS)
			b.pos = (b.pos - push).clamp(MIN_POS, MAX_POS)


func _target(actor: Fighter) -> Fighter:
	if actor.ally and actor.age < maxf(actor.lure_until, actor.reverse_until):
		var forced := Powers.rear_target(self, actor)
		if forced:
			return forced
	if actor.badges:
		var preferred: Fighter = actor.badges.priority(self, actor)
		if preferred:
			return preferred
	if actor.ally and actor.grade > 0 and actor.age >= actor.lock_until and not (
			actor.wears(I.STAG_VISOR) or actor.wears(I.BRASS_COMPASS)):
		var priority := Skills.target(self, actor)
		if priority != null:
			return priority
	var best: Fighter
	var best_cost := INF
	for other in (enemies if actor.ally else allies):
		if other.hp <= 0 or other.hidden:
			continue
		var distance := actor.pos.distance_to(other.pos)
		var cost := distance
		if actor.ally and actor.reaches(other):
			if actor.coverage:
				cost -= 1000.0
			if actor.wears(I.STAG_VISOR):
				cost -= 200.0 + other.max_hp * 200
			elif actor.wears(I.BRASS_COMPASS):
				cost -= 200.0 + other.pace() * 200
			elif actor.role == ROLE.PIKE:
				cost -= 100.0 + other.pace() * 2.0
		if not actor.ally and other.role == ROLE.WARD and distance < 60.0:
			cost -= 17.0
		if not actor.ally and actor.role == Book.MOLE and actor.age < 3.0:
			cost -= 300.0 if other.role in [ROLE.BELL, ROLE.BOW] else 0.0
		if cost < best_cost:
			best = other
			best_cost = cost
	return best


func _haste(actor: Fighter) -> float:
	var haste := Fighter.strongest(actor.haste_buffs) * 0.01
	for other in allies:
		if actor == other or other.hp <= 0 or other.age < other.lock_until:
			continue
		if other.group == actor.group:
			haste = maxf(haste, Skills.data(other).get("aura", 0) * 0.01)
		if actor.pos.distance_to(other.pos) <= Rules.AURA:
			haste = maxf(haste, other.aura())
	if tick < actor.fast_until:
		haste += 0.25
	if tick < actor.spring_until:
		haste += actor.power(22)
	if actor.badges:
		haste += actor.badges.haste(tick)
	return haste + FX.haste(self, actor) + bonus.haste


func _heal(actor: Fighter) -> void:
	var hold_heal := actor.ally and edition != Balance.LEGACY
	var tolerance := 0.00001 if hold_heal else 0.0
	if actor.age + tolerance < actor.next_heal:
		return
	if actor.age < maxf(actor.silence_until, actor.lock_until):
		return
	if not hold_heal:
		actor.next_heal += 2.0 if actor.ally else 3.0
	var patient: Fighter
	var deficit := 0.0
	var radius := Rules.AURA if actor.ally else 60.0
	for ally in (allies if actor.ally else enemies):
		if ally == actor or ally.boss or ally.hp <= 0 or actor.pos.distance_to(ally.pos) > radius:
			continue
		if ally.max_hp - ally.hp > deficit:
			deficit = ally.max_hp - ally.hp
			patient = ally
	if patient != null:
		# Hold a single charge for the first ally in range. No banking multiple heals.
		if hold_heal:
			actor.next_heal = actor.age + 2.0
		restore(actor, patient, 6.0 + 2 * actor.rank + actor.heal_bonus if actor.ally else 12.0)


func restore(actor: Fighter, patient: Fighter, raw: float) -> void:
	var cut := patient.heal_penalty if patient.age < patient.antiheal_until else 0.0
	var amount := raw * (1.0 - maxf(cut, Fighter.strongest(patient.penalties) * 0.01))
	var excess := maxf(0.0, amount - (patient.max_hp - patient.hp))
	amount = minf(patient.max_hp - patient.hp, amount)
	if amount <= 0 or patient.hp <= 0:
		return
	patient.hp += amount
	actor.healing += amount
	motion.trace(tick, actor, patient, -amount, Motion.HEAL)
	FX.on_heal(self, patient, excess)


func _walk(actor: Fighter, destination: Vector2) -> void:
	var distance := actor.pos.distance_to(destination)
	if distance > 0.001:
		actor.stride += distance
		actor.walked_at = tick
	actor.pos = destination


func _act(actor: Fighter) -> void:
	if actor.stun > 0.00001:
		return
	if actor.flee > 0.00001:
		_walk(actor, Vector2(minf(MAX_POS.x, actor.pos.x + actor.pace() * STEP), actor.pos.y))
		return
	if (actor.ally and actor.role == ROLE.BELL) or (not actor.ally and actor.role == Book.GLOW):
		_heal(actor)
	if actor.badges:
		actor.badges.before_target(self, actor)
	var target := _target(actor)
	if target == null:
		return
	var diff := target.pos - actor.pos
	actor.face = 1 if diff.x >= 0 else -1
	if not actor.reaches(target):
		_walk(actor, actor.pos.move_toward(target.pos, actor.pace() * STEP))
		return
	if actor.cooldown > 0.00001 or actor.hidden:
		return
	if actor.wears(I.VOLLEY_FOLIO) and fmod(actor.age, 4.0) >= 3.0:
		return
	actor.swing_at = tick
	actor.begin_attack(target, _haste(actor) + cores.haste(actor, target) if actor.ally else 0.0)
	if actor.ally:
		_attack(actor, target)
	else:
		_damage(actor, target, actor.hit)
		if actor.boss and region >= 0 and actor.shots % 3 == 1:
			actor.warning_at = tick + 24
			actor.danger = target.pos
		elif actor.boss and region < 0 and actor.shots % 3 == 0:
			for other in allies:
				if other != target and other.hp > 0 and target.pos.distance_to(other.pos) < 48:
					_damage(actor, other, actor.hit * 0.55)


func _attack(actor: Fighter, target: Fighter) -> void:
	if region >= 0 and Powers.intercept(self, actor, target):
		return
	var line: Array[Fighter] = []
	var neighbors: Array[Fighter] = []
	var closest: Fighter
	var distance := 2.0 * Rules.TILE
	var direction := actor.pos.direction_to(target.pos)
	var radius := actor.area()
	for foe in enemies:
		if foe == target or foe.hidden or foe.hp <= 0:
			continue
		var offset := foe.pos - target.pos
		if offset.length() <= radius:
			neighbors.append(foe)
		if offset.length() <= distance:
			closest = foe
			distance = offset.length()
		if direction.dot(offset) > 0 and absf(direction.cross(offset)) < 22.0:
			line.append(foe)
	line.sort_custom(func(a, b): return a.pos.distance_to(target.pos) < b.pos.distance_to(target.pos))
	var timber := actor.timber
	actor.timber = false
	var burning := target.burning()
	var locked := actor.age < actor.lock_until
	var cast := {} if locked else skills.begin(self, actor, target, line)
	var raw := FX.primary(self, actor, target) * cores.multiplier(self, actor, target)
	raw *= Powers.attack_factor(actor)
	raw *= Skills.scale(actor, target, cast)
	if tick < actor.water_until:
		raw *= 1.0 + actor.power(16)
	actor.last_attack = raw
	var second := FX.compass(self, actor, target)
	var bypass := Skills.pierce(actor, target, cast.get("spec", {}))
	var primary := raw
	if actor.badges:
		primary *= actor.badges.multiplier(self, actor, target)
		if actor.badges.spare >= 0:
			bypass += 15
	var timed := actor.cooldown_ticks > 0 and not cast.is_empty()
	if timed:
		actor.cast_at = tick
	var dealt := _damage(actor, target, primary, false, false, true, bypass, false, timed)
	actor.apply_skill(target, true)
	skills.resolve(self, actor, target, cast)
	FX.on_hit(self, actor, target)
	cores.on_hit(self, actor, target, line, burning, timber)
	if actor.wears(I.DAWN_LENS) and actor.shots == 1 and target.hp > 0:
		_damage(actor, target, raw)
	var split := actor.pct(I.SPLIT_SHAFT)
	if second:
		_damage(actor, second, actor.hit * (0.4 + split))
	if not locked and actor.grade == 0 and actor.role == ROLE.BOW and actor.form in [
			FORM.A2, FORM.A3]:
		var mastery := actor.form == FORM.A3
		for i in mini(line.size(), 2 if mastery else 1):
			_secondary(actor, line[i], actor.hit * ((0.6 if mastery else 0.5) + split))
	for foe in neighbors:
		if actor.role == ROLE.WARD:
			_secondary(actor, foe, actor.hit * (0.4 + split))
		elif actor.role == ROLE.SPARK and actor.form != FORM.B3:
			_secondary(actor, foe, actor.hit * (0.5 + split))
		actor.apply_skill(foe, false)
	imprints.hit(self, actor, target, line, closest, dealt)
	if actor.awake and actor.gift_tick < 0:
		Awakening.strike(self, actor, target, line)
	for foe in enemies:
		if foe.flight and foe.role + 1 == 15: foe.root = 0


func _secondary(actor: Fighter, target: Fighter, raw: float) -> void:
	_damage(actor, target, raw, false, false, false, 0, false, false, actor.shots)


func _damage(actor: Fighter, target: Fighter, raw: float, burn := false,
		reaction := false, primary := false, bypass := 0, resolved := false,
		cast := false, shot := -1) -> float:
	if target.hp <= 0:
		return 0.0
	var reduction := Fighter.strongest(target.breaks) + FX.ignore_armor(actor, target)
	if actor.ally and not burn:
		reduction += actor.training_pierce + cores.pierce(actor, primary)
		reduction += bypass + _support_pierce(actor)
	var weave := 45 if not target.ally and target.role + 1 == 30 and primary and (
		target.received < 3) else 0
	var armor := clampi(target.armor + weave - reduction, 0, 90)
	var mark := Fighter.strongest(target.marks) * 0.01
	var hit := raw * (1.0 + mark) * (1.0 if burn else 1 - armor * 0.01)
	if bonus.boss and not target.ally and (target.role == Book.HART or (
			wave == 12 and target.boss and region > 0)):
		hit *= 1.30
	if resolved:
		hit = raw
	if not target.ally and region >= 0:
		hit = powers.mitigate(self, actor, target, hit, primary, burn, cast)
	if target.ally and not actor.boss and hit > 0 and imprints.block(self):
		motion.trace(tick, actor, target, 0, Motion.BLOCK)
		return 0.0
	if bonus.guard > 0 and target.ally and not actor.boss and hit > 0:
		bonus.guard -= 1
		motion.trace(tick, actor, target, 0, Motion.BLOCK)
		return 0.0
	if target.ally and hit > 0:
		hit = FX.protect(self, target, hit)
		if target.barrier > 0:
			var absorbed := minf(hit, target.barrier)
			target.barrier -= absorbed
			hit -= absorbed
		if hit > 0 and not actor.boss:
			hit = traits.guard(self, target, hit)
	var amount := minf(target.hp, hit)
	target.hp -= amount
	if target.hp <= 0 and not target.ally:
		traits.rescue = null
		_record_kill(target)
		if actor.badges and (primary or shot >= 0) and not burn:
			actor.badges.credit(self, actor, primary, actor.shots if primary else shot,
				cast if primary else shot == actor.shots_cast)
	elif target.hp <= 0 and cores.ringing():
		traits.ring_failed = true
	actor.damage += amount
	var cue := Motion.HIT if primary or not actor.ally else Motion.ECHO
	motion.trace(tick, actor, target, amount, Motion.BURN if burn else Motion.CAST if cast else cue)
	if target.ally and amount > 0:
		FX.wounded(self, target)
		imprints.wound(self, target)
	elif not target.ally:
		_thresholds(target)
	if target.hp <= 0:
		actor.kills += 1
		if actor.seals.has(ROLE.TIDE):
			actor.charged = true
		if not target.ally:
			defeated += 1
			if region >= 0:
				Powers.on_defeat(self, target)
			if target.role == Book.POD:
				for offset in [-12, 12]:
					_summon(Book.PIPLET, target.pos + Vector2(0, offset))
					FX.split(self, enemies.back())
			cores.on_kill(self, actor, target, reaction)
			FX.on_kill(self, actor, target, hit - amount, reaction)
			imprints.kill(self, actor, target, reaction)
			skills.on_death(self, target)
	return amount


func _support_pierce(actor: Fighter) -> int:
	var points := Fighter.strongest(actor.pierce_buffs)
	for other in allies:
		if other == actor or other.hp <= 0 or other.group != actor.group or (
				other.age < other.lock_until):
			continue
		var s := Skills.data(other)
		if s.has("aura"):
			points = maxi(points, s.get("pen", 0))
	return points


func _record_kill(foe: Fighter) -> void:
	broken_kills += int(foe.role == Book.IRON and Fighter.strongest(foe.breaks) > 0)
	slow_kills += int(Fighter.strongest(foe.slows) > 0)
	early_runners += int(foe.role == Book.FIN and foe.pos.x > Rules.FIELD.get_center().x)
	early_fragments += int(foe.role == Book.PIPLET and foe.pos.x > 330)
	early_moles += int(foe.role == Book.MOLE and foe.pos.x > 330)
	if cores.start >= 0 and tick > cores.start and tick <= cores.end:
		ring_rows[CoreEffects.Catalog.row(foe.pos)] = true


func _thresholds(foe: Fighter) -> void:
	var ratio := foe.hp / foe.max_hp
	if region >= 0:
		powers.threshold(self, foe)
	match foe.role:
		Book.BOAR, Book.BARON:
			if foe.stage == 0 and ratio <= 0.5:
				foe.stage = 1
				foe.speed *= 2.0
				foe.armor = 0
				foe.interval *= 0.8
				if region >= 0 and foe.boss:
					foe.stun = 2
					foe.last_proc = foe.age
		Book.WITCH, Book.HART:
			while foe.stage < 2 and ratio <= (0.70 if foe.stage == 0 else 0.35):
				foe.stage += 1
				if region >= 0:
					foe.stun += 1 if foe.role == Book.WITCH else 2
					foe.last_proc = foe.age
				if foe.role == Book.WITCH:
					foe.pos = Vector2(521, 147 if foe.stage == 1 else 265)
					foe.cooldown = 0.5
				else:
					_summon(Book.FIN, Vector2(563, 150))
					_summon(Book.FIN, Vector2(568, 266))
