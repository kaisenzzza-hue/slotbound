extends "res://arena/company.gd"
## Separate campaign state. Allies join by story milestone. Only victories grant lessons.
const Route := preload("res://arena/long_route.gd")
const Fight := preload("res://arena/long_battle.gd")
const JOINS := [1, 2, 3, 4, 5, 7, 9]
const ROLES := [2, 0, 5, 3, 4, 1, 2]
const POSITIONS := [
	Vector2(398, 204), Vector2(295, 228), Vector2(348, 181), Vector2(286, 168),
	Vector2(249, 242), Vector2(405, 160), Vector2(404, 249)
]
var lessons := 0
var opening_plan := {}


func _init(run_seed := -1) -> void:
	super(run_seed)
	units[0].seat = 0
	notice = "LONG WATCH / WIN TO EARN LESSONS"
	opening_plan = _field_plan()


func equip_heirloom(id: int, tier: int) -> bool:
	if not super(id, tier):
		return false
	opening_plan = _field_plan()
	return true


func boss_in(number := 0) -> int:
	return Route.until_boss(number if number else wave)


func last_wave() -> int:
	return Route.LAST


func capacity() -> int:
	return JOINS.filter(func(n): return n <= wave).size()


func orders(zone: int) -> Array[Dictionary]:
	return Route.schedule(zone * Route.LENGTH + Route.local(wave), legacy_fight())


func choose_region(_index: int) -> bool:
	return false


func _family(seat: int) -> int:
	return ROLES[seat]


func _fight_type() -> GDScript:
	return Fight


func _zone(number: int) -> int:
	return Route.region(number)


func wave_marks() -> int:
	return Route.reward(wave)


func _bring_party() -> void:
	var added := 0
	for seat in capacity():
		if units.any(func(u): return u.seat == seat):
			continue
		var point: Vector2 = POSITIONS[seat]
		if not room(point):
			point = _free_spot()
		assert(point != Vector2.ZERO)
		_deploy(_family(seat), point)
		units.back().seat = seat
		added += 1
	arrivals = added


func train_block(id: int, branch: int) -> String:
	var unit := get_unit(id)
	if unit.is_empty() or battle:
		return "PLAN ONLY"
	if unit.rank >= 3:
		return "MASTERY REACHED"
	if unit.rank == 1 and branch not in [1, 3] or unit.rank == 2 and branch != unit.form + 1:
		return "WRONG BRANCH"
	var opens := 3 if unit.rank == 1 else 9
	if wave < opens:
		return "OPENS WAVE %d" % opens
	return "NEED 1 LESSON" if lessons <= 0 else ""


func train(id: int, branch: int, badge: int, index: int) -> bool:
	var unit := get_unit(id)
	if train_block(id, branch) != "" or Traits.reason(unit, unit.rank, badge, index, true) != "":
		return false
	_remember()
	lessons -= 1
	Traits.bind(unit, unit.rank, badge, index)
	unit.form = branch
	unit.rank += 1
	notice = "TRAINED / " + Rules.card(unit).name
	return true


func study(id: int, imprint: int) -> bool:
	var unit := get_unit(id)
	if battle or unit.is_empty() or lessons < 1 or imprint not in range(6):
		return false
	if unit.seal == imprint and unit.level == 5:
		return false
	_remember()
	lessons -= 1
	unit.level = unit.level + 1 if unit.seal == imprint else 1
	unit.seal = imprint
	unit.seals = {imprint: unit.level}
	notice = "STUDIED / " + Rules.seal_name(unit)
	return true


func start(edition := Battle.Balance.CURRENT) -> bool:
	if battle or units.is_empty():
		return false
	arrivals = 0
	_history.clear()
	revision += 1
	battle = _fight_type().new(wave, units, pouch, levels, sockets, {}, region, trait_bank,
		difficulty, edition)
	return true


func retry(regroup := false) -> bool:
	if not battle or battle.outcome != Battle.LOSS:
		return false
	battle = null
	if regroup:
		restore(opening_plan.duplicate(true))
	revision += 1
	notice = "REGROUPED / PLAN AGAIN" if regroup else "RETRY / ADJUST THE FORMATION"
	return true


func advance() -> bool:
	if not battle or battle.outcome != Battle.WIN or not has_wave(wave + 1):
		return false
	revision += 1
	_keep_experience()
	for used in battle.spent:
		levels.erase(used)
		for unit in units:
			unit.gear.erase(used)
	battle.traits.commit(self, battle)
	marks += wave_marks()
	lessons += 1
	battle = null
	wave += 1
	var next_zone := _zone(wave)
	if next_zone != region:
		replaced = false
	region = next_zone
	if (wave - 1) % Market.PERIOD == 0:
		market.refresh(levels)
	_bring_party()
	notice = "CAMP / TRAIN WITH LESSONS" if arrivals == 0 else "REINFORCEMENTS / +%d" % arrivals
	opening_plan = _field_plan()
	return true


func snapshot() -> Dictionary:
	var state := _field_plan()
	state.camp = opening_plan.duplicate(true)
	return state


func _field_plan() -> Dictionary:
	return {
		"difficulty": difficulty,
		"long_watch": 1, "wave": wave, "region": region, "lessons": lessons, "next": _next,
		"units": units.duplicate(true), "pouch": pouch.duplicate(), "levels": levels.duplicate(),
		"marks": marks, "market": market.snapshot(), "trait_bank": trait_bank.duplicate(),
		"sockets": sockets.duplicate(), "replaced": replaced,
	}


func restore(state: Dictionary) -> void:
	arrivals = 0
	revision += 1
	if state.has("camp"):
		opening_plan = state.camp.duplicate(true)
	difficulty = state.get("difficulty", 1)
	wave = state.wave
	region = state.region
	lessons = state.lessons
	_next = state.next
	units.assign(state.units.duplicate(true))
	pouch.assign(state.pouch)
	levels.assign(state.levels)
	marks = state.marks
	market.restore(state.market)
	trait_bank = state.trait_bank.duplicate()
	sockets.assign(state.sockets)
	replaced = state.replaced
	notice = "LONG WATCH / WAVE %02d" % wave
