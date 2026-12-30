extends RefCounted
## Geometry for the open clearing. Rows and groups never constrain movement.
const F := preload("res://arena/fighter.gd")
const Zones := preload("res://arena/core_catalog.gd")
const TILE := 30.0
var flood_end := 0
var fog: Array[Dictionary] = []


static func row(f: F) -> int:
	return f.start_row if f.ally else Zones.row(f.pos)


static func living(group: Array) -> Array:
	return group.filter(func(a): return a.hp > 0)


static func in_row(group: Array, n: int) -> Array:
	return living(group).filter(func(a): return row(a) == n)


static func column(group: Array, n: int) -> Array:
	return living(group).filter(func(a): return a.group == n)


static func busiest(group: Array, vertical := false, few := false) -> int:
	var sizes := [0, 0, 0]
	for a in living(group):
		sizes[a.group if vertical else row(a)] += 1
	return sizes.find(sizes.min() if few else sizes.max())


static func nearby(foes: Array, src: F, radius := INF) -> Array:
	var group := living(foes).filter(func(a):
		return a != src and a.pos.distance_to(src.pos) <= radius)
	group.sort_custom(func(a, b):
		return a.pos.distance_squared_to(src.pos) < b.pos.distance_squared_to(src.pos))
	return group


static func followers(b, src: F, radius := INF) -> Array:
	return nearby(in_row(b.enemies, row(src)), src, radius).filter(func(a):
		return a.pos.x >= src.pos.x)


static func ordered(group: Array, field := "west") -> Array:
	var units := living(group)
	match field:
		"hit": units.sort_custom(func(a, b): return a.hit > b.hit)
		"reach": units.sort_custom(func(a, b): return a.reach > b.reach)
		_: units.sort_custom(func(a, b): return a.pos.x < b.pos.x)
	return units


static func delay(a: F, duration: float) -> void:
	a.cooldown = maxf(0, a.cooldown) + duration


static func pause(a: F, duration: float) -> void:
	a.stun = maxf(a.stun, duration)


static func cut_range(a: F, amount: int, seconds: float) -> void:
	F.extend(a.range_cuts, amount, seconds)


static func rush(a: F, units: float, seconds: float) -> void:
	a.dash = units * 36
	a.dash_until = a.age + seconds


static func step_west(b, a: F, distance: float) -> void:
	a.pos.x = maxf(b.MIN_POS.x, a.pos.x - distance)


static func lane_y(n: int) -> float:
	return 164.0 + 42 * n


static func proc(a: F) -> void:
	a.triggers += 1
	a.last_proc = a.age
	if a.boss:
		a.stage += 1


static func rear_target(b, a: F) -> F:
	if a.age >= maxf(a.lure_until, a.reverse_until):
		return null
	for t in b.enemies:
		if t.hp <= 0 or t.hidden or not a.reaches(t):
			continue
		if a.age < a.lure_until and a.lure_id == t.id:
			return t
	if a.age < a.reverse_until:
		var visible := ordered(b.enemies).filter(func(t): return not t.hidden and a.reaches(t))
		if not visible.is_empty():
			return visible.back()
	return null
