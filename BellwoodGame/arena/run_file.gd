extends "res://arena/save_pair.gd"
## Two generations. Write and validate the next generation before rotating.
## A combat checkpoint stores the initial plan and elapsed fixed steps, not scene objects.
const Team := preload("res://arena/company.gd")
const Lodge := preload("res://arena/lodge.gd")
const Kit := preload("res://arena/equipment.gd")
const FORMAT := 1
const DEFAULT := "user://bellwood-arena-v1.bin"

var last_team: Team
var revision := -1
var step := 0
var frozen := false


func _init(location := DEFAULT) -> void:
	super(location)


func save(team: Team, force := false) -> bool:
	if blocked:
		return false
	var battle := team.battle
	var now := battle.tick if battle else 0
	var paused := battle != null and (battle.paused or battle.outcome != Team.Battle.PLAYING)
	if not force and team == last_team and revision == team.revision:
		if paused == frozen and now - step < 30:
			return true
	var data := {"format": FORMAT, "plan": team.snapshot(), "undo": team._history,
		"tick": now if battle else -1, "speed": battle.speed if battle else 1,
		"result": battle != null and battle.outcome != Team.Battle.PLAYING}
	if battle:
		data.combat_version = battle.edition
	elif team.units.any(func(u): return u.has("xp") or u.has("locked")):
		# Keep an older launcher from silently dropping growth or ignoring a lock.
		data.combat_version = Team.Battle.Balance.CURRENT
	if battle and battle.cores.start >= 0:
		data.ring = battle.cores.start
		data.group = battle.cores.group
	if not _commit(data):
		return false
	last_team = team
	revision = team.revision
	step = now
	frozen = paused
	return true


func _read(location: String) -> Dictionary:
	var file := FileAccess.open(location, FileAccess.READ)
	if not file or file.get_length() < 8:
		return {}
	var data = file.get_var(false)
	if not _compatible(data, location):
		return {}
	if not data.get("undo") is Array or not data.get("plan") is Dictionary:
		return {}
	if not data.get("tick") is int or data.tick < -1 or data.tick > Team.Battle.LIMIT * 30:
		return {}
	if not data.get("speed") is int or data.speed not in [1, 2] or not _valid_plan(data.plan):
		return {}
	return data if _valid_ring(data) else {}


func _compatible(data: Variant, location: String) -> bool:
	if not data is Dictionary or not data.get("format") is int:
		return false
	var version = data.get("combat_version", Team.Battle.Balance.LEGACY)
	if data.format > FORMAT or (version is int and version > Team.Battle.Balance.CURRENT):
		if location != path + ".tmp":
			blocked = true
		return false
	return data.format == FORMAT


func _valid_ring(data: Dictionary) -> bool:
	var version = data.get("combat_version", Team.Battle.Balance.LEGACY)
	if not version is int or version < Team.Battle.Balance.LEGACY or (
			version > Team.Battle.Balance.CURRENT):
		return false
	if not data.has("ring"):
		return not data.has("group")
	if not data.ring is int or data.ring < 0 or data.ring > data.tick:
		return false
	if not data.get("group") is int or data.group not in [0, 1, 2]:
		return false
	return Team.Cores.count(data.plan.units, data.group) > 0


func _valid_level(plan: Dictionary) -> bool:
	var value = plan.get("difficulty", 1)
	return value is int and value in [0, 1, 2]


func _valid_plan(plan: Dictionary) -> bool:
	var lives = plan.get("hearts", Team.MAX_HEARTS)
	if not lives is int or lives not in range(1, Team.MAX_HEARTS + 1) or (
			not _valid_level(plan) or not Team.Traits.valid_bank(plan.get("trait_bank", {}))):
		return false
	if not plan.get("region", -1) is int or plan.get("region", -1) not in range(-1, 6):
		return false
	if not plan.has_all(["wave", "levels", "market", "units", "pouch", "marks",
			"stream", "next", "grid", "lines", "reserve", "supplies"]):
		return false
	if not _valid_market(plan.market) or not plan.levels is Dictionary:
		return false
	if not _valid_roster(plan):
		return false
	return _valid_cores(plan) and _valid_items(plan) and Team.Fate.valid(
		plan.get("fate", {}), plan.wave)


func _valid_cores(plan: Dictionary) -> bool:
	var slots = plan.get("sockets", [-1, -1])
	if not _valid_slots(slots, plan.wave):
		return false
	for key in ["replaced", "can_shift", "nudged", "discount", "rebate_used"]:
		if not plan.get(key, false) is bool:
			return false
	if plan.get("replaced", false) and (plan.wave < Team.Cores.CHANGE or slots[0] < 0):
		return false
	if plan.get("can_shift", false) and (plan.get("nudged", false) or plan.grid.size() != 9
			or not plan.lines.is_empty() or not plan.reserve.is_empty()):
		return false
	return not plan.get("discount", false) or (plan.get("rebate_used", false) and slots[0] >= 0)


func _valid_slots(slots: Variant, wave: int) -> bool:
	if not slots is Array or slots.size() != 2:
		return false
	for i in 2:
		var id = slots[i]
		if not id is int or id < -1 or id >= Team.Cores.CATALOG.size():
			return false
		if id >= 0 and wave < Team.Cores.OPEN[i]:
			return false
	return slots[1] < 0 or (slots[0] >= 0 and Team.Cores.CATALOG[slots[0]].family !=
		Team.Cores.CATALOG[slots[1]].family)


func _valid_market(stock: Variant) -> bool:
	if not stock is Dictionary or not stock.has_all(["offers", "bag", "stream"]):
		return false
	if not stock.offers is Array or not stock.bag is Array or stock.offers.size() != 5:
		return false
	for card in stock.offers + stock.bag:
		if not card is int or not Kit.valid(card):
			return false
	for id in stock.offers:
		if stock.offers.count(id) != 1:
			return false
	return stock.stream is int


func _valid_roster(plan: Dictionary) -> bool:
	for key in ["wave", "next", "supplies", "marks", "stream"]:
		if not plan[key] is int:
			return false
	for key in ["grid", "lines", "units", "pouch", "reserve"]:
		if not plan[key] is Array:
			return false
	if plan.marks < 0 or plan.supplies < 0 or plan.pouch.size() > Kit.POUCH:
		return false
	var grade = plan.get("reel_grade", 0)
	return grade is int and grade in range(8) and plan.wave >= Team.Recruitment.OPEN[grade] and (
		plan.wave in range(1, 13) and plan.units.size() in range(1, 9 + Team.GUESTS)
		and _valid_reel(plan))


func _valid_reel(plan: Dictionary) -> bool:
	if plan.grid.size() not in [0, 9]:
		return false
	for role in plan.grid + plan.reserve:
		if not role is int or role not in range(43):
			return false
	# The renderer indexes LINES directly. Validate against the board itself,
	# independently of unplaced rewards and the grade selected for the next pull.
	var board: Array[int] = []
	board.assign(plan.grid)
	return plan.lines.all(func(id): return id is int) and (
		plan.lines == Team.Recruitment.matches(board))


func _valid_family(u: Dictionary) -> bool:
	var grade = u.get("grade", 0)
	if not grade is int or grade not in range(8) or not u.role is int:
		return false
	if (u.role != 6 if grade == 7 else u.role not in range(6)):
		return false
	if not u.form is int or u.form not in range(5) or u.rank != [1, 2, 3, 2, 3][u.form]:
		return false
	if not u.get("seals", {}) is Dictionary or not u.seal is int or not u.level is int:
		return false
	return Team.Battle.Fighter.Growth.valid(u) and _valid_marks(u) and Team.Traits.valid(u)


func _valid_marks(u: Dictionary) -> bool:
	if u.seal < -1 or (u.seal == -1 and u.level != 0):
		return false
	if u.get("seals", {}).get(u.seal, u.level) != u.level:
		return false
	var seals := Team.Rules.inherited(u)
	for id in seals:
		if not id is int or id not in range(31) or not seals[id] is int or (
				seals[id] not in range(1, 6)):
			return false
	return seals.size() <= Team.Rules.capacity(u) and u.get("paid", false) is bool and (
		u.get("tithe", 0) is int and u.get("tithe", 0) >= 0)


func _valid_items(plan: Dictionary) -> bool:
	var owned: Array = plan.pouch.duplicate()
	var identities := {}
	for unit in plan.units:
		if not unit is Dictionary or not unit.has_all(["id", "role", "form", "pos",
				"rank", "gear", "level", "seal"]) or not unit.gear is Array or (
				unit.gear.size() > Kit.SLOTS):
			return false
		if not _valid_family(unit) or not unit.id is int or unit.id <= 0 or unit.id >= plan.next or (
				identities.has(unit.id) or not unit.pos is Vector2 or not unit.pos.is_finite()):
			return false
		if not Team.Rules.DEPLOY.grow(0.1).has_point(unit.pos):
			return false
		identities[unit.id] = true
		owned.append_array(unit.gear)
	for id in plan.levels:
		if not id is int or not Kit.valid(id) or owned.count(id) != 1:
			return false
		if not plan.levels[id] is int or plan.levels[id] not in range(1, Kit.maximum(id) + 1):
			return false
	return owned.size() == plan.levels.size()


func _fresh(difficulty := 1) -> Team:
	var team := Team.new()
	team.difficulty = difficulty
	return team


func _checkpoint() -> Dictionary:
	# A newer application may own this slot. Never silently roll it back.
	blocked = false
	var data := _read(path)
	if data.is_empty() and not blocked:
		data = _read(path + ".prev")
	return data


func _summary(_plan: Dictionary) -> Dictionary:
	return {}


func preview() -> Dictionary:
	# Reading a slot on the title screen must never create or rotate a checkpoint.
	var data := _checkpoint()
	if blocked:
		return {"blocked": true, "newer": true}
	if data.is_empty():
		if FileAccess.file_exists(path) or FileAccess.file_exists(path + ".prev"):
			return {"blocked": true}
		return {}
	var p: Dictionary = data.plan
	var result := {"difficulty": p.get("difficulty", 1), "wave": p.wave, "region": p.get("region", 0),
		"count": p.units.size(), "marks": p.marks, "combat": data.tick >= 0,
		"result": data.get("result", false) == true}
	result.merge(_summary(p))
	return result


func new_run(lodge: Lodge = null, difficulty := 1) -> Team:
	var team := _fresh(difficulty)
	if lodge:
		team.command = lodge.command_limit()
	if lodge and lodge.available(lodge.chosen):
		team.equip_heirloom(lodge.chosen, lodge.level(lodge.chosen))
	return team


func resume_run(lodge: Lodge = null) -> Team:
	var data := _checkpoint()
	if data.is_empty():
		blocked = FileAccess.file_exists(path) or FileAccess.file_exists(path + ".prev")
		return new_run(null if blocked else lodge)
	var team := _fresh()
	team.restore(data.plan)
	if lodge:
		team.command = lodge.command_limit()
	for state in data.undo:
		if state is Dictionary and _valid_plan(state) and (
				state.get("difficulty", 1) == team.difficulty and
				state.get("hearts", Team.MAX_HEARTS) == team.hearts):
			team._history.append(state)
	team.notice = "RUN RESTORED"
	if data.tick >= 0:
		team.start(data.get("combat_version", Team.Battle.Balance.LEGACY))
		var elapsed := 0
		if data.has("ring"):
			elapsed = data.ring
			team.battle.advance(elapsed * Team.Battle.STEP)
			team.ring(data.group)
		team.battle.advance((data.tick - elapsed) * Team.Battle.STEP)
		team.battle.speed = data.speed
		team.battle.paused = true
	return team
