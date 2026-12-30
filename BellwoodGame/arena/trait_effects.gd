extends RefCounted
## Party protection, ring completion and rewards shared across carriers.
const F := preload("res://arena/fighter.gd")
const T := preload("res://arena/traits.gd").Id
var bank := {}
var rescue: F
var deadline := 0
var ring_failed := false
var counted := false


static func preview(team, stats: F) -> void:
	# Apply the same deployment and reservation order as prepare, with no battle or save.
	var group := []
	for unit in team.units:
		var a := stats if stats.id == unit.id else F.new(unit.id, unit.role, unit.pos, unit)
		a.start_row = F.Loadout.Zones.row(a.pos)
		a.group = F.Loadout.Zones.column(a.pos)
		group.append(a)
	var reserved := {}
	for a in group:
		if a.badges:
			a.badges.setup(a, group, reserved)
	stats.hit *= stats.badges.opening(team.boss_in() == 0)
	stats.interval /= 1.0 + stats.badges.haste(0)


func prepare(b, ledger: Dictionary) -> void:
	bank = ledger.duplicate()
	var reserved := {}
	for a in b.allies:
		if a.badges:
			a.badges.setup(a, b.allies, reserved)


static func hp_fraction(b) -> float:
	var hp := 0.0
	var full := 0.0
	for ally in b.allies:
		hp += ally.hp
		full += ally.max_hp
	return hp / maxf(1, full)


func guard(b, victim: F, hit: float) -> float:
	for a in b.allies:
		if a.badges and a.hp > 0 and a.badges.oak_ready and b.tick < (
				30 * a.badges.stats[T.OAK]):
			a.badges.oak_ready = false
			return 0.0
	if hit < victim.hp or bank.get("saved", false):
		return hit
	for a in b.allies:
		if a.badges and a.hp > 0 and a.badges.stats.has(T.STAY):
			bank.saved = true
			rescue = victim
			deadline = b.tick + 30
			return maxf(0, victim.hp - 1)
	return hit


func finish_tick(b) -> void:
	if rescue and (rescue.hp <= 0 or b.tick >= deadline):
		if rescue.hp > 0:
			if b.cores.ringing():
				ring_failed = true
			rescue.hp = 0
			b.FX.wounded(b, rescue)
			b.imprints.wound(b, rescue)
		rescue = null
	if b.cores.start < 0 or counted:
		return
	if b.tick >= b.cores.end:
		counted = true
		if ring_failed:
			return
		for a in b.allies:
			if a.hp > 0 and a.group == b.cores.group and a.badges and a.badges.stats.has(T.CLEAR):
				a.badges.chimes = mini(4, a.badges.chimes + 1)


func reward(b) -> int:
	var marks: int = bank.get("cache", 0) + int(bank.get("seed", 0) == 100)
	for a in b.allies:
		if a.badges:
			marks += a.badges.stored
	return marks


func commit(team, b) -> void:
	team.marks += reward(b)
	var chapter_end: bool = b.boss_wave()
	for a in b.allies:
		if a.badges:
			a.badges.commit(team.get_unit(a.id), chapter_end)
	team.trait_bank = bank.duplicate()
	team.trait_bank.erase("cache")
	if team.trait_bank.get("seed", 0) == 100:
		team.trait_bank.erase("seed")
	if chapter_end:
		team.trait_bank.erase("claimed")
