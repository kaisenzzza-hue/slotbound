extends RefCounted
## Per-wave equipment. Temporary copies and timers live only on battle fighters.
const Kit := preload("res://arena/equipment.gd")
const I := Kit.Id
const F := preload("res://arena/fighter.gd")
const Rules := preload("res://arena/rules.gd")
const Book := preload("res://game/wave_book.gd")
const EDGE := 460.0


static func prepare(a: F, record: Dictionary, pouch: Array, levels := {}) -> void:
	a.gear = Kit.resolve(record.get("gear", []), pouch, a.role)
	for id in a.gear:
		if not record.gear.has(id):
			a.copies.append(id)
		a.values[id] = Kit.value(id, 1 if id in a.copies else levels.get(id, 1))
	if a.wears(I.CLOCK_RUNE):
		a.interval *= 1.0 - a.pct(I.CLOCK_RUNE)
		a.hit *= 0.9
	if a.wears(I.FOXFIRE_HEART):
		a.hit *= 1.0 + a.pct(I.FOXFIRE_HEART)
		a.base_reach = maxf(29, a.base_reach - 24)
	if a.wears(I.YEW_STRING):
		a.hit *= 1.0 + a.pct(I.YEW_STRING)
	if a.wears(I.EMBER_PAGES):
		a.hit *= 1.0 + a.pct(I.EMBER_PAGES)
	if a.wears(I.JAY_FEATHER):
		a.base_reach += 24 * a.amount(I.JAY_FEATHER)
	if a.wears(I.WAYSTAR):
		a.base_reach += 24
	a.next_proc = {I.CREST_PENNANT: 6.0, I.OWL_TOTEM: 3.0, I.WIND_BLADE: 3.0}


static func near(fight, a: F) -> F:
	var closest: F
	var distance := Rules.AURA
	for other in fight.allies:
		if other == a or other.hp <= 0:
			continue
		var d := a.pos.distance_to(other.pos)
		if d <= distance:
			closest = other
			distance = d
	return closest


static func foe(fight, pos: Vector2, mode := "nearest") -> F:
	var best: F
	var score := -INF
	for enemy in fight.enemies:
		if enemy.hp <= 0 or enemy.hidden:
			continue
		var value := pos.distance_to(enemy.pos)
		if mode == "nearest":
			value = -value
		if mode == "strong":
			value = enemy.max_hp
		if value > score:
			score = value
			best = enemy
	return best


static func haste(fight, a: F) -> float:
	var bonus := 0.0
	if a.age < a.rally_until:
		bonus += a.rally_speed
	if a.age < a.hurt_until:
		bonus += a.pct(I.SHELL_BROOCH)
	if a.wears(I.FLIGHT_CHARTS):
		bonus += a.pct(I.FLIGHT_CHARTS)
	if a.wears(I.ELK_SADDLE) and not fight.ally_fell:
		bonus += a.pct(I.ELK_SADDLE)
	if a.wears(I.VOLLEY_FOLIO):
		bonus += a.pct(I.VOLLEY_FOLIO)
	if a.wears(I.YEW_STRING):
		bonus -= 0.20
	if a.wears(I.SIGNAL_FLAG) and near(fight, a) != null:
		bonus += a.pct(I.SIGNAL_FLAG)
	for ally in fight.allies:
		if ally != a and ally.hp > 0 and ally.wears(I.BRASS_BELL):
			var close: bool = ally.pos.distance_to(a.pos) <= Rules.AURA
			if close and ally.age < 4 + ally.amount(I.BRASS_BELL):
				bonus += 0.15
	return bonus


static func tick(fight, a: F) -> void:
	a.reach = a.base_reach
	if a.age < a.range_until:
		a.reach += 48
	if a.wears(I.SWIFT_SCARF) and a.hp <= a.max_hp * 0.4:
		a.reach += 24 * a.amount(I.SWIFT_SCARF)
	if a.wears(I.ELK_SADDLE) and not fight.ally_fell:
		a.reach += 24
	if a.wears(I.MOSS_HOOD) or a.wears(I.PEARL_PEAR):
		_reveal(fight, a)
	var target := foe(fight, a.pos, "strong")
	if target == null:
		return
	if a.trigger(I.CREST_PENNANT, 6):
		F.extend(target.marks, int(a.amount(I.CREST_PENNANT)), 3)
	if fight.alive(fight.enemies) >= 4 and a.trigger(I.ACORN_CAIRN):
		for i in range(fight.enemies.size() - 1, -1, -1):
			if fight.enemies[i].hp > 0:
				var strength := int(a.amount(I.ACORN_CAIRN))
				F.extend(fight.enemies[i].slows, strength, 3.0 + a.amount(I.RIVER_GLASS))
				break
	if a.trigger(I.OWL_TOTEM, 3):
		for enemy in fight.enemies.duplicate():
			if enemy.pos.x > EDGE and not enemy.hidden:
				fight._damage(a, enemy, a.hit * a.pct(I.OWL_TOTEM), false, true)
	if a.trigger(I.WIND_BLADE, 3):
		var distant := foe(fight, a.pos, "far")
		if distant:
			fight._damage(a, distant, a.hit * a.pct(I.WIND_BLADE), false, true)


static func _reveal(fight, a: F) -> void:
	for enemy in fight.enemies:
		if not enemy.hidden or enemy.hp <= 0:
			continue
		var seconds := 0.0
		if a.trigger(I.MOSS_HOOD):
			seconds = a.amount(I.MOSS_HOOD)
		elif a.trigger(I.PEARL_PEAR, 8):
			seconds = a.amount(I.PEARL_PEAR)
		if seconds > 0:
			fight.reveal_end = maxi(fight.reveal_end, fight.tick + roundi(seconds * 30))
			for other in fight.enemies:
				if other.hidden:
					other.revealed_until = other.age + seconds
					other.hidden = false
		return


static func compass(fight, actor: F, primary_target: F) -> F:
	var second: F
	if actor.amount(I.BRASS_COMPASS) < 2:
		return null
	for enemy in fight.enemies:
		if enemy == primary_target or enemy.hp <= 0 or enemy.hidden:
			continue
		if actor.pos.distance_to(enemy.pos) <= actor.reach:
			if second == null or enemy.pace() > second.pace():
				second = enemy
	return second


static func primary(fight, a: F, target: F) -> float:
	var raw := a.primary_damage(target)
	if a.wears(I.WIND_BLADE):
		a.next_proc[I.WIND_BLADE] = a.age + 3.0
	if a.wears(I.SHORT_FUSE) and a.shots % 4 == 0:
		raw += a.amount(I.SHORT_FUSE)
	if a.wears(I.NIGHT_PACT) and a.shots == 2:
		raw *= 0.5
	if a.wears(I.BARK_GLOVE):
		raw *= 1.0 + a.pct(I.BARK_GLOVE)
	if a.wears(I.GATE_KEY) and target.pos.x > EDGE:
		raw *= 1.0 + a.pct(I.GATE_KEY)
	if a.wears(I.STILLWATER_INK) and not target.slows.is_empty():
		raw *= 1.0 + a.pct(I.STILLWATER_INK)
	if a.wears(I.LONE_ACORN) and near(fight, a) == null:
		raw *= 1.0 + a.pct(I.LONE_ACORN)
	if a.wears(I.CLAY_PLATE) and target.armor > 0:
		raw *= 1.0 + a.pct(I.CLAY_PLATE)
	if a.wears(I.MOLE_SPADE) and target.role == Book.MOLE and not a.contacts.has(target.id):
		raw *= 1.0 + a.pct(I.MOLE_SPADE)
	if a.wears(I.STAG_VISOR) and target == fight._target(a):
		raw *= 1.0 + a.pct(I.STAG_VISOR)
	if a.wears(I.PIKE_LEDGER) and target.runner():
		raw *= 1.0 + a.pct(I.PIKE_LEDGER)
	if a.wears(I.WAYSTAR) and target.pos.distance_to(a.pos) >= 86:
		raw *= 1.0 + a.pct(I.WAYSTAR)
	if a.briar_ready:
		a.briar_ready = false
		raw *= 1.0 + a.pct(I.BRIAR_BUD)
	target.attackers[a.role] = true
	if a.wears(I.KIN_CHAIN):
		raw *= 1.0 + a.pct(I.KIN_CHAIN) * mini(4, target.attackers.size())
	return raw


static func on_hit(fight, a: F, target: F) -> void:
	var fresh := not a.contacts.has(target.id)
	a.contacts[target.id] = true
	if a.trigger(I.BOG_SCEPTER, 7):
		var left := 3
		for enemy in fight.enemies:
			if enemy.hp > 0 and not enemy.boss and not enemy.hidden:
				enemy.root = maxf(enemy.root, a.amount(I.BOG_SCEPTER) + a.amount(I.MAGNET_CLOGS))
				left -= 1
				if left == 0:
					break
	if target.hp <= 0:
		return
	if a.wears(I.FIELD_NOTES) and a.shots == 1:
		F.extend(target.marks, int(a.amount(I.FIELD_NOTES)), 3)
	if a.wears(I.FERN_VEST):
		F.extend(target.breaks, int(a.amount(I.FERN_VEST)), 2)
	if a.wears(I.LIME_POUCH) and not target.slows.is_empty():
		F.extend(target.breaks, int(a.amount(I.LIME_POUCH)), 3)
	if a.wears(I.WARD_PRIMER):
		target.primer_until = target.age + 3.0
		target.primer_points = int(a.amount(I.WARD_PRIMER))
	if a.wears(I.THORN_TARGE):
		target.antiheal_until = target.age + 3.0
		target.heal_penalty = a.pct(I.THORN_TARGE)
	if fresh and target.role == Book.GLOW and a.wears(I.PIPER_REED):
		target.silence_until = target.age + a.amount(I.PIPER_REED)
	if not target.boss:
		if fresh and target.runner() and a.wears(I.ROOT_LOOP):
			var hold := a.amount(I.ROOT_LOOP) + a.amount(I.MAGNET_CLOGS)
			target.root = maxf(target.root, hold)


static func ignore_armor(a: F, target: F) -> int:
	var points := int(a.amount(I.STONE_FILE))
	if target.age < target.primer_until:
		points += target.primer_points
	if a.wears(I.STONE_CODEX) and a.first_hit_time >= 0 and a.age < a.first_hit_time + 6:
		points += int(a.amount(I.STONE_CODEX))
	return points


static func burn_hit(a: F) -> float:
	return 2.0 + a.amount(I.ASH_SEAL) + (1.0 if a.wears(I.EMBER_PAGES) else 0.0)


static func protect(fight, a: F, amount: float) -> float:
	if a.trigger(I.LEAF_GUARD):
		if I.LEAF_GUARD not in a.copies:
			fight.spent.append(I.LEAF_GUARD)
		a.guard_left = int(a.amount(I.LEAF_GUARD))
	if a.guard_left > 0:
		a.guard_left -= 1
		return 0
	var blocked := minf(amount, a.shield)
	a.shield -= blocked
	return amount - blocked


static func wounded(fight, a: F) -> void:
	if a.hp <= 0:
		if not fight.ally_fell:
			fight.ally_fell = true
			for unit in fight.allies:
				if unit.wears(I.NEST_HELM):
					for ally in fight.allies:
						ally.rally_until = ally.age + 6
						ally.rally_speed = unit.pct(I.NEST_HELM)
		return
	if a.wears(I.SHELL_BROOCH):
		a.hurt_until = a.age + 5
	for item in [I.ROSE_TONIC, I.HONEY_DROP]:
		var threshold := 0.5 if item == I.ROSE_TONIC else a.amount(item) / 10.0
		if a.hp <= a.max_hp * threshold and a.trigger(item):
			if item not in a.copies:
				fight.spent.append(item)
			fight.restore(a, a, 35 * a.amount(item) if item == I.ROSE_TONIC else 26)


static func on_heal(fight, patient: F, excess: float) -> void:
	for ally in fight.allies:
		if ally.hp <= 0:
			continue
		if patient.ally:
			if ally.wears(I.ORCHARD_CUP):
				ally.shield = minf(12 * ally.amount(I.ORCHARD_CUP), ally.shield + excess)
			if ally.trigger(I.GRANITE_CUB, 4):
				var target := foe(fight, ally.pos)
				if target:
					fight._damage(ally, target, ally.hit * ally.pct(I.GRANITE_CUB), false, true)
		else:
			if ally.wears(I.BRIAR_BUD):
				ally.briar_ready = true
			if ally.last_attack > 0 and ally.trigger(I.ECHO_STAMP, ally.amount(I.ECHO_STAMP)):
				fight._damage(ally, patient, ally.last_attack, false, true)


static func on_kill(fight, a: F, dead: F, excess: float, reaction: bool) -> void:
	if a.wears(I.DUSK_COWL):
		a.range_until = a.age + a.amount(I.DUSK_COWL)
	if a.trigger(I.SAND_DIAL, 8):
		a.cooldown = maxf(0, a.cooldown - a.interval * a.pct(I.SAND_DIAL))
	if reaction:
		return
	var target := foe(fight, dead.pos)
	if not target:
		return
	var extra := excess * a.pct(I.SKIPPING_FLINT)
	if a.wears(I.CINDER_CAP):
		extra += fight.Skills.remaining(fight, dead) * a.pct(I.CINDER_CAP)
	if extra > 0:
		fight._damage(a, target, extra, false, true)
	var helper := near(fight, a)
	if helper and target.hp > 0 and a.trigger(I.TWIN_FLARE, 4):
		fight._damage(helper, target, helper.hit * a.pct(I.TWIN_FLARE), false, true)


static func split(fight, fragment: F) -> void:
	for ally in fight.allies:
		if ally.hp > 0 and ally.wears(I.POD_AEGIS):
			fight._damage(ally, fragment, ally.hit * ally.pct(I.POD_AEGIS), false, true)
