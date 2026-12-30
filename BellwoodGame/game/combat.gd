extends RefCounted
## One wave of automatic defense. Only confirmed posts contribute. World-space
## impacts let the UI show a hit even when the victim has already left the wave.

enum Role { BOW, PIKE, WARD, SPARK, TIDE, BELL }

const Roster := preload("res://game/unit_roster.gd")
const Book := preload("res://game/wave_book.gd")
const Marcher := preload("res://game/marcher.gd")
const FORM := Roster.Form
const HZ := 60
const RING_TICKS := 5 * HZ
const FEEDBACK_TICKS := 24
const EPS := 0.0000001
const HEAL := -1

class Defender:
	var id: int
	var role: int
	var form: int
	var road: int
	var tile: int
	var column: int
	var reach: int
	var hit: float
	var interval: float
	var next_tick := 0.0
	var last_tick := -100
	var facing := -1
	var shots := 0
	var runner_hits := 0
	var kills := 0
	var damage := 0.0

	func _init(post: Dictionary, profile: Dictionary) -> void:
		id = post.id
		role = post.role
		form = post.form
		road = post.road
		tile = post.tile
		column = post.slot % 3
		reach = profile.reach
		hit = float(profile.hit)
		interval = profile.interval

	func aura() -> float:
		if role != Role.BELL:
			return 0.0
		return [0.10, 0.15, 0.25, 0.0, 0.0][form]

	func radius() -> float:
		match role:
			Role.WARD:
				return 1.0 if form in [FORM.B2, FORM.B3] else 0.0
			Role.SPARK:
				return [1.0, 1.5, 2.0, 0.0, 1.0][form]
			Role.TIDE:
				return [0.0, 0.0, 0.0, 1.0, 2.0][form]
		return 0.0

	func secondary_fraction() -> float:
		match role:
			Role.BOW:
				return 0.5 if form == FORM.A2 else 0.6
			Role.WARD:
				return 0.4
			Role.SPARK:
				return 0.0 if form == FORM.B3 else 0.5
		return 0.0

	func primary_hit(target: Marcher) -> float:
		if role == Role.BOW and form == FORM.B3 and Book.profile(target.kind).boss:
			return hit * 1.25
		if role == Role.PIKE and target.runner():
			runner_hits += 1
			if form in [FORM.B2, FORM.B3]:
				return hit * (1.25 if form == FORM.B2 else 1.5)
		return hit

	func fire(tick: int, target_tile: float, hz: int) -> void:
		# Carry sub-tick rounding while firing continuously. Idle time never banks shots.
		if tick - next_tick >= 1.0:
			next_tick = float(tick)
		next_tick += interval * hz
		last_tick = tick
		facing = -1 if target_tile < tile else 1
		shots += 1


var defenders: Array[Defender] = []
var impacts: Array[Dictionary] = []
var shots := 0
var damage := 0.0
var restored := 0.0
var bell_column := -1
var bell_left := 0
var _by_id: Dictionary[int, Defender] = {}


func _init(posts: Array) -> void:
	for post in posts:
		var profile: Dictionary = Roster.family(post.role, post.grade)[post.form]
		var defender := Defender.new(post, profile)
		defenders.append(defender)
		_by_id[defender.id] = defender
	# Choose the strongest other aura once, independent of formation order.
	for unit in defenders:
		var speed := 0.0
		for ally in defenders:
			if ally != unit and ally.column == unit.column:
				speed = maxf(speed, ally.aura())
		unit.interval /= 1.0 + speed


func can_ring(column: int) -> bool:
	if column < 0 or column > 2 or bell_column >= 0:
		return false
	for unit in defenders:
		if unit.column == column:
			return true
	return false


func ring(column: int) -> bool:
	if not can_ring(column):
		return false
	bell_column = column
	bell_left = RING_TICKS
	return true


func strongest() -> Defender:
	var best: Defender
	for unit in defenders:
		if unit.damage > 0.0 and (best == null or unit.damage > best.damage):
			best = unit
	return best


func _preferred(unit: Defender, enemy: Marcher, best: Marcher) -> bool:
	if unit.role == Role.PIKE:
		var pace := enemy.effective_speed() - best.effective_speed()
		if absf(pace) > EPS:
			return pace > 0.0
	if absf(enemy.tile - best.tile) > EPS:
		return enemy.tile > best.tile
	return enemy.id < best.id


func target_for(unit: Defender, enemies: Array[Marcher]) -> Marcher:
	var any_road := bell_left > 0 and unit.column == bell_column
	var best: Marcher
	for enemy in enemies:
		if not any_road and enemy.road != unit.road:
			continue
		if enemy.hidden() or enemy.hp <= 0.0 or absf(enemy.tile - unit.tile) > unit.reach + EPS:
			continue
		if best == null or _preferred(unit, enemy, best):
			best = enemy
	return best


func resolve(tick: int, enemies: Array[Marcher], apply_hp: Callable) -> void:
	while not impacts.is_empty() and tick - impacts[0].tick >= FEEDBACK_TICKS:
		impacts.pop_front()
	_burns(tick, enemies, apply_hp)
	_support(tick, enemies, apply_hp)
	# A later defender sees earlier kills, summons and effects. Each individual
	# attack snapshots its own neighbors before its primary can split or summon.
	for unit in defenders:
		if tick + EPS < unit.next_tick:
			continue
		var target := target_for(unit, enemies)
		if target == null:
			continue
		unit.fire(tick, target.tile, HZ)
		shots += 1
		var neighbors := _neighbors(unit, target, enemies)
		_hit(tick, unit, target, unit.primary_hit(target), true, apply_hp)
		for neighbor in neighbors:
			_hit(tick, unit, neighbor, unit.hit * unit.secondary_fraction(), false, apply_hp)
	bell_left = maxi(0, bell_left - 1)


func _neighbors(unit: Defender, target: Marcher, enemies: Array[Marcher]) -> Array[Marcher]:
	var result: Array[Marcher] = []
	var radius := unit.radius()
	var pierce := unit.role == Role.BOW and unit.form in [FORM.A2, FORM.A3]
	if not pierce and radius <= 0.0:
		return result
	for other in enemies:
		if other == target or other.road != target.road or other.hidden():
			continue
		if pierce:
			if other.tile <= target.tile + EPS and absf(other.tile - unit.tile) <= unit.reach + EPS:
				result.append(other)
		elif absf(other.tile - target.tile) <= radius + EPS:
			result.append(other)
	if pierce:
		result.sort_custom(_trailing_order)
		var count := 1 if unit.form == FORM.A2 else 2
		if result.size() > count:
			result.resize(count)
	return result


func _trailing_order(a: Marcher, b: Marcher) -> bool:
	return a.id < b.id if a.tile == b.tile else a.tile > b.tile


func _hit(tick: int, unit: Defender, target: Marcher, raw: float, primary: bool,
		apply_hp: Callable) -> void:
	if raw > 0.0:
		var adjusted := raw * (1.0 - target.effective_armor() / 100.0)
		_damage(tick, unit, target, adjusted, primary, apply_hp)
	if target.hp <= 0.0:
		return
	# Status-only neighbors (Ripple, Flood, Wildfire) take no immediate damage.
	match unit.role:
		Role.WARD:
			match unit.form:
				FORM.BASE, FORM.B3:
					target.dent.apply(10, 3 * HZ)
				FORM.A2:
					target.dent.apply(25, 3 * HZ)
				FORM.A3:
					target.dent.apply(100, 4 * HZ)
		Role.TIDE:
			var amount: int = [30, 40, 50, 30, 30][unit.form]
			target.slow.apply(amount, (3 if unit.form == FORM.A3 else 2) * HZ)
		Role.PIKE:
			if target.runner() and unit.form == FORM.A2:
				target.slow.apply(25, HZ)
			elif unit.form == FORM.A3 and target.runner() and unit.runner_hits % 3 == 0:
				if not Book.profile(target.kind).boss:
					target.root_ticks = HZ
		Role.SPARK:
			if unit.form in [FORM.B2, FORM.B3]:
				if target.burn_source < 0:
					target.burn_next = tick + HZ
				target.burn_source = unit.id
				target.burn_until = tick + 3 * HZ
		Role.BELL:
			if unit.form in [FORM.B2, FORM.B3]:
				target.mark.apply(10 if unit.form == FORM.B2 else 20, 2 * HZ)


func _damage(tick: int, unit: Defender, target: Marcher, raw: float, primary: bool,
		apply_hp: Callable) -> void:
	var amount := minf(target.hp, raw * (1.0 + target.mark.power / 100.0))
	var remaining := target.hp - amount
	if remaining < EPS:
		amount = target.hp
		remaining = 0.0
	unit.damage += amount
	damage += amount
	if remaining == 0.0:
		unit.kills += 1
	impacts.append({
		"tick": tick, "role": unit.role, "primary": primary, "amount": amount,
		"origin": Vector2(unit.tile, unit.road), "end": Vector2(target.tile, target.road),
		"victim": target.id, "fatal": remaining == 0.0,
	})
	apply_hp.call(target, remaining)


func _burns(tick: int, enemies: Array[Marcher], apply_hp: Callable) -> void:
	# Burn can kill, split or summon. Iterate a snapshot of only the due victims.
	var due: Array[Marcher] = []
	for enemy in enemies:
		if enemy.burn_source >= 0 and tick >= enemy.burn_next:
			due.append(enemy)
	for enemy in due:
		var source: Defender = _by_id[enemy.burn_source]
		enemy.burn_next += HZ
		if enemy.burn_next > enemy.burn_until:
			enemy.burn_source = -1
		_damage(tick, source, enemy, 2.0, false, apply_hp)


func _support(tick: int, enemies: Array[Marcher], apply_hp: Callable) -> void:
	for healer in enemies:
		if healer.kind != Book.GLOW or healer.age_ticks == 0 or healer.age_ticks % (3 * HZ) != 0:
			continue
		var patient: Marcher
		var missing := 0.0
		for ally in enemies:
			if ally == healer or ally.road != healer.road or ally.hidden():
				continue
			var info := Book.profile(ally.kind)
			if info.boss or absf(ally.tile - healer.tile) > 2.0 + EPS:
				continue
			var deficit := float(info.hp) - ally.hp
			if deficit > missing + EPS:
				missing = deficit
				patient = ally
		if patient == null:
			continue
		var amount := minf(12.0, missing)
		restored += amount
		impacts.append({
			"tick": tick, "role": HEAL, "primary": true, "amount": amount,
			"origin": Vector2(healer.tile, healer.road), "end": Vector2(patient.tile, patient.road),
			"victim": patient.id, "fatal": false,
		})
		# A positive heal on an ordinary ally cannot add or remove an enemy.
		apply_hp.call(patient, patient.hp + amount)
