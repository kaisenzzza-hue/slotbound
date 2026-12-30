extends RefCounted
## One carrier's battle snapshot. Counters only flow back to the plan on a clear.
const Traits := preload("res://arena/traits.gd")
const T := Traits.Id
const Zones := preload("res://arena/core_catalog.gd")
const EDGE := 330
var stats: Dictionary
var notches: int
var chimes: int
var copper: int
var copper_paid: int
var ration: int
var direct := 0
var gale_end := 0
var refunded := -1
var oak_ready := false
var spare := -1
var gaps := 0
var unique := false
var low := false
var stored := 0


func _init(unit: Dictionary) -> void:
	stats = Traits.values(unit)
	notches = unit.get("notches", 0)
	chimes = unit.get("chimes", 0)
	copper = unit.get("copper", 0)
	copper_paid = unit.get("copper_paid", 0)
	ration = unit.get("ration", 0)
	oak_ready = stats.has(T.OAK)


func setup(a, team: Array, reserved: Dictionary) -> void:
	var row_count := 0
	var same := 0
	var empty := [0, 1, 2]
	for other in team:
		same += int(other.role == a.role)
		if other.start_row == a.start_row:
			row_count += 1
			empty.erase(other.group)
	gaps = maxi(0, 3 - row_count)
	unique = same == 1 and stats.has(T.UNIQUE)
	if stats.has(T.WIDE) and gaps:
		var used: Array = reserved.get(a.start_row, [])
		for group in empty:
			if group not in used and used.size() < gaps and (
					spare < 0 or absi(group - a.group) < absi(spare - a.group)):
				spare = group
		if spare >= 0:
			used.append(spare)
			reserved[a.start_row] = used
	if stats.has(T.HOT):
		a.base_reach = maxf(27, a.base_reach - 24)
	a.base_reach += 24 * (int(unique) + stats.get(T.ROOT, 0))
	a.reach = a.base_reach
	if a.cooldown_ticks > 0 and stats.has(T.CLOCK):
		a.cooldown_ticks = roundi(a.cooldown_ticks * (1.0 - pct(T.CLOCK)))


func pct(id: int) -> float:
	return stats.get(id, 0) * 0.01


func haste(now: int) -> float:
	var h := pct(T.QUILL) + pct(T.TWIN)
	if now < gale_end:
		h += pct(T.GALE)
	return h + (0.25 if low else 0.0)


func before_target(b, a) -> void:
	if stats.has(T.ROOT):
		a.coverage = false
	if stats.has(T.SOLSTICE):
		low = b.traits.hp_fraction(b) <= 0.5
		if low:
			a.reach += 48


func priority(b, a):
	var guard := stats.has(T.WATCH)
	var keen := stats.has(T.SCENT)
	if not guard and not keen:
		return null
	var best = null
	for foe in b.enemies:
		if foe.hidden or foe.hp <= 0 or not a.reaches(foe):
			continue
		var west: bool = guard and foe.pos.x < EDGE
		if not west and not keen:
			continue
		if best != null:
			if west != (guard and best.pos.x < EDGE):
				if not west:
					continue
			elif keen and foe.hp != best.hp:
				if foe.hp > best.hp:
					continue
			elif foe.pos.x >= best.pos.x:
				continue
		best = foe
	return best


func _base_bonus(boss_wave: bool, shot: int) -> float:
	var extra := pct(T.EDGEWISE) + pct(T.HOT)
	extra += pct(T.NOTCH) * floori(notches / 6.0) + pct(T.CLEAR) * chimes
	extra += pct(T.CHAIRS) * gaps
	if stats.has(T.ROOT):
		extra += 0.12
	if unique:
		extra += pct(T.UNIQUE)
	if spare >= 0:
		extra += pct(T.WIDE)
	if stats.has(T.SOLSTICE) and not low:
		extra += 0.20
	if shot == 1:
		extra += pct(T.DAWN)
	if shot <= ration:
		extra += 0.25
	if boss_wave:
		extra += pct(T.CROWN)
	return extra


func opening(boss_wave: bool) -> float:
	return (1.0 + _base_bonus(boss_wave, 1)) * (0.8 if stats.has(T.TWIN) else 1.0)


func multiplier(b, a, foe) -> float:
	var extra := _base_bonus(b.boss_wave(), a.shots)
	extra += pct(T.PATIENT) * mini(5, floori(b.tick / 90.0))
	if foe.pos.x < EDGE:
		extra += pct(T.WATCH)
	if stats.has(T.EMBER) and b.pending() == 0 and b.alive(b.enemies) == 1:
		extra += pct(T.EMBER)
	if stats.has(T.RAMPART) and b.traits.hp_fraction(b) <= 0.3:
		extra += pct(T.RAMPART)
	if foe.root > 0 or foe.burning() or not foe.slows.is_empty() or not foe.marks.is_empty():
		extra += pct(T.BRIAR)
	if stats.has(T.FLOOD):
		var count := 0
		for target in b.enemies:
			if target.hp > 0 and Zones.row(target.pos) == Zones.row(foe.pos):
				count += 1
		if count >= 4:
			extra += pct(T.FLOOD)
	return (1.0 + extra) * (0.8 if stats.has(T.TWIN) else 1.0)


func credit(b, a, primary: bool, shot: int, cast: bool) -> void:
	direct += 1
	if primary and stats.has(T.NOTCH):
		notches = mini(30, notches + 1)
	if stats.has(T.COPPER) and copper_paid < 2:
		copper += 1
		if copper >= stats[T.COPPER]:
			copper = 0
			copper_paid += 1
			stored += 1
	if stats.has(T.GALE):
		gale_end = b.tick + 120
	if stats.has(T.ECHO) and shot != refunded:
		if a.cooldown_ticks == 0:
			a.cooldown *= 1.0 - pct(T.ECHO)
			refunded = shot
		elif cast and shot == a.shots_cast:
			var left := maxi(0, a.next_skill - b.tick)
			a.next_skill -= roundi(left * pct(T.ECHO))
			refunded = shot
	if direct == stats.get(T.MOSS, -1):
		_mend(b, a)


static func _mend(b, a) -> void:
	var patient = null
	var lowest := 1.0
	for ally in b.allies:
		if ally.hp > 0 and ally.hp / ally.max_hp < lowest:
			lowest = ally.hp / ally.max_hp
			patient = ally
	if patient:
		b.restore(a, patient, patient.max_hp * 0.1)


func commit(unit: Dictionary, chapter_end: bool) -> void:
	unit.erase("ration")
	if stats.has(T.NOTCH):
		unit.notches = notches
	if stats.has(T.CLEAR):
		unit.chimes = chimes
	if stats.has(T.COPPER):
		unit.copper = 0 if chapter_end else copper
		unit.copper_paid = 0 if chapter_end else copper_paid
