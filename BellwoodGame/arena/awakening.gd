extends RefCounted
## A blessing belongs to one combatant. A fresh deployment resets its single use.
const F := preload("res://arena/fighter.gd")
const R := F.ROLE


static func ready(a: F) -> bool:
	return a.awake and a.gift_tick < 0 and a.hp > 0 and a.stun <= 0.00001 and (
		a.age >= maxf(a.lock_until, a.silence_until))


static func _use(b, a: F) -> void:
	a.gift_tick = b.tick
	a.cast_at = b.tick
	a.gift_points.append(a.pos)


static func open(b) -> void:
	for ward in b.allies:
		if ward.role != R.WARD or not ready(ward):
			continue
		_use(b, ward)
		for friend in b.allies:
			if friend.hp > 0 and ward.pos.distance_to(friend.pos) <= F.Rules.AURA:
				friend.barrier = maxf(friend.barrier, 20.0)
				ward.gift_points.append(friend.pos)


static func scout(b, a: F) -> void:
	# Allow contact with a hidden group even if there is no visible attack target.
	if not ready(a):
		return
	for foe in b.enemies:
		if foe.hp > 0 and a.reaches(foe):
			_use(b, a)
			for enemy in b.enemies:
				if enemy.hp > 0:
					enemy.hidden = false
					enemy.revealed_until = maxf(enemy.revealed_until, enemy.age + 4.0)
					F.extend(enemy.breaks, 25, 4.0)
					a.gift_points.append(enemy.pos)
			return


static func rescue(b, bell: F) -> void:
	if not ready(bell):
		return
	for friend in b.allies:
		if friend.hp > 0:
			continue
		_use(b, bell)
		friend.hp = friend.max_hp * 0.35
		friend.fell = false
		bell.healing += friend.hp
		bell.gift_points.append(friend.pos)
		b.motion.return_ally(friend.id)
		b.motion.trace(b.tick, bell, friend, -friend.hp, b.Motion.HEAL)
		return


static func strike(b, a: F, target: F, line: Array) -> void:
	if a.role not in [R.BOW, R.PIKE, R.SPARK, R.TIDE] or not ready(a):
		return
	_use(b, a)
	a.gift_points.append(target.pos)
	match a.role:
		R.BOW:
			for foe in line:
				if foe.hp > 0 and not foe.hidden:
					_hit(b, a, foe, 0.75)
					if a.gift_points.size() == 5:
						break
		R.PIKE:
			var direction := a.pos.direction_to(target.pos)
			var distance := maxf(0.0, a.pos.distance_to(target.pos) - 26.0)
			if a.root <= 0:
				b._walk(a, (a.pos + direction * distance).clamp(b.MIN_POS, b.MAX_POS))
			for foe in b.enemies.duplicate():
				var delta: Vector2 = foe.pos - a.pos
				if foe.hp > 0 and not foe.hidden and delta.length() <= 55.0 and (
						delta.dot(direction) >= 0):
					_hit(b, a, foe, 0.75)
		R.SPARK:
			_chain(b, a, target)
		R.TIDE:
			for foe in b.enemies:
				if foe.hp > 0 and not foe.hidden and not foe.boss and (
						target.pos.distance_to(foe.pos) <= 55.0):
					foe.stun = maxf(foe.stun, 1.5)
					a.gift_points.append(foe.pos)


static func _hit(b, a: F, foe: F, scale: float) -> void:
	a.gift_points.append(foe.pos)
	b._secondary(a, foe, a.hit * scale)


static func _chain(b, a: F, source: F) -> void:
	var visited := [source]
	for hop in 3:
		var next: F
		var distance := 75.0
		for foe in b.enemies:
			if foe.hp <= 0 or foe.hidden or foe in visited:
				continue
			var gap := source.pos.distance_to(foe.pos)
			if gap <= distance:
				next = foe
				distance = gap
		if not next:
			break
		visited.append(next)
		_hit(b, a, next, 0.6)
		source = next
