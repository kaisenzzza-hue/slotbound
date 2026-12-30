extends "res://arena/plan.gd"
## Atomic preparation commands, combat commitment and wave rewards.


func equip_heirloom(id: int, tier: int) -> bool:
	# Only the new-run factory may outfit the initial Ward. Restoring never reissues.
	if revision or battle or wave != 1 or units.size() != 1 or not levels.is_empty():
		return false
	if not Kit.allowed(id, units[0].role) or tier < 1 or tier > Kit.maximum(id):
		return false
	var index := market.offers.find(id)
	if index >= 0:
		# The opening deck contains each ID once. Preserve all four unaffected offers.
		market.offers[index] = market.bag.pop_back()
	levels[id] = tier
	units[0].gear.append(id)
	notice = "HEIRLOOM / %s LV %d" % [Kit.Catalog.CATALOG[id].name, tier]
	revision += 1
	return true


func refresh() -> bool:
	if battle != null or marks < Market.PRICE:
		return false
	_remember()
	marks -= Market.PRICE
	market.refresh(levels)
	notice = "NEW STOCK / -1 MARK"
	return true


func trade(verb: String, id: int, wearer := -1) -> bool:
	notice = trade_block(verb, id, wearer)
	if not notice.is_empty():
		return false
	_remember()
	if verb == "upgrade":
		marks -= Kit.cost(id)
		levels[id] = level(id) + 1
		notice = "UPGRADED TO LV %d" % level(id)
		return true
	var current := owner(id)
	if current > 0:
		get_unit(current).gear.erase(id)
	elif current == 0:
		pouch.erase(id)
	match verb:
		"buy":
			levels[id] = 1
			marks -= Kit.cost(id)
			pouch.append(id)
			notice = "BOUGHT / IN POUCH"
		"remove":
			pouch.append(id)
			notice = "RETURNED TO POUCH"
		"equip":
			get_unit(wearer).gear.append(id)
			notice = "EQUIPPED ON U%02d" % wearer
		"sell":
			levels.erase(id)
			marks += Kit.cost(id) >> 1
			notice = "SOLD / +%d MARKS" % (Kit.cost(id) >> 1)
	return true


func core_block(slot: int, id: int) -> String:
	if battle or slot not in [0, 1] or id < 0 or id >= Cores.CATALOG.size():
		return "UNAVAILABLE"
	if wave < Cores.OPEN[slot]:
		return "OPENS WAVE %d" % Cores.OPEN[slot]
	if id in sockets:
		return "ALREADY ACTIVE"
	if slot == 1 and sockets[0] < 0:
		return "FILL FIRST SOCKET"
	var other := sockets[1 - slot]
	if other >= 0 and Cores.CATALOG[other].family == Cores.CATALOG[id].family:
		return "CHOOSE ANOTHER FAMILY"
	return _swap_block() if sockets[slot] >= 0 else ""


func _swap_block() -> String:
	if replaced:
		return "SWAP USED"
	return "SWAP AT WAVE 11" if wave < Cores.CHANGE else ""


func choose_core(slot: int, id: int) -> bool:
	notice = core_block(slot, id)
	if not notice.is_empty():
		return false
	_remember()
	replaced = replaced or sockets[slot] >= 0
	sockets[slot] = id
	notice = "SOCKETED " + Cores.CATALOG[id].name
	return true


func ring(group: int) -> bool:
	if not battle or not battle.cores.ring(battle, group):
		return false
	battle.imprints.ring(battle)
	revision += 1
	return true


func qualifies() -> bool:
	for id in sockets:
		if id < 0:
			continue
		for group in 3:
			if Cores.coverage(id, units, group) > 0:
				return true
	return false


func price() -> int:
	return 0 if discount else Recruitment.COST


func pull_block() -> String:
	if battle != null:
		return "IN BATTLE"
	if units.size() >= capacity():
		return "TEAM FULL"
	if not reserve.is_empty():
		return "PLACE RESERVE"
	if supplies < price():
		return "NO SUPPLIES"
	return ""


func pull() -> bool:
	notice = pull_block()
	if not notice.is_empty():
		return false
	_remember()
	supplies -= price()
	discount = false
	grid = reel.roll(reel_grade)
	_settle()
	can_shift = not nudged and lines.is_empty()
	if lines.is_empty() and not rebate_used and qualifies():
		discount = true
		rebate_used = true
		notice = "NO MATCH / CORE GIVES ONE FREE PULL"
	return true


func nudge(column: int) -> bool:
	if battle or nudged or not can_shift or column not in [0, 1, 2]:
		return false
	if grid.size() != 9 or not lines.is_empty() or not reserve.is_empty():
		return false
	_remember()
	nudged = true
	can_shift = false
	var bottom := grid[column + 6]
	grid[column + 6] = grid[column + 3]
	grid[column + 3] = grid[column]
	grid[column] = bottom
	_settle()
	if lines.is_empty():
		notice = "NUDGE / NO MATCH"
	return true


func _settle() -> void:
	lines = Recruitment.matches(grid)
	for index in lines:
		reserve.append(grid[Recruitment.LINES[index][0]])
	if reserve.is_empty():
		notice = "NO MATCH / PULL AGAIN OR FIGHT" if supplies else "NO MATCH / FIGHT TO RESUPPLY"
	else:
		notice = "%d SUMMONED / PLACE FROM RESERVE" % reserve.size()


func place(role: int, point: Vector2) -> bool:
	if battle != null or not reserve.has(role):
		return false
	if units.size() >= field_limit():
		notice = "TEAM FULL / MERGE OR ABSORB"
		return false
	if not room(point):
		notice = "PICK AN OPEN SPOT"
		return false
	_remember()
	reserve.erase(role)
	_deploy(role, point)
	notice = Rules.Roster.FAMILIES[role][0].name + " JOINED THE WATCH"
	return true


func move(id: int, point: Vector2) -> bool:
	var unit := get_unit(id)
	if battle != null or unit.is_empty() or unit.pos == point:
		return false
	if not room(point, id):
		notice = "LEAVE ROOM OR DROP ON A UNIT"
		return false
	_remember()
	unit.pos = point
	notice = "FORMATION UPDATED"
	return true


func _keep_experience() -> void:
	# The stored plan is always the pre-fight state for deterministic checkpoint replay.
	for actor in battle.allies:
		get_unit(actor.id).xp = battle.result_xp(actor)


func retire(id: int) -> void:
	var unit := get_unit(id)
	if battle != null or unit.is_empty():
		return
	if unit.get("locked", false):
		notice = "UNLOCK THIS UNIT FIRST"
		return
	if units.size() == 1:
		notice = "KEEP ONE UNIT ON THE FIELD"
		return
	if not can_pack(unit):
		notice = "MAKE POUCH SPACE FIRST"
		return
	_remember()
	pouch.append_array(unit.gear)
	units.erase(unit)
	notice = "RETIRED / FIELD SLOT OPEN" if units.size() < field_limit() else "RETIRED"


func choices(donor: int, target: int) -> Array[int]:
	var options: Array[int] = []
	var a := get_unit(donor)
	var b := get_unit(target)
	if battle != null or donor == target or a.is_empty() or b.is_empty():
		return options
	if a.get("locked", false):
		return options
	if Rules.inherited(b).get(Rules.source(a), 0) < 5:
		options.append(ABSORB)
	if Rules.family_of(a) == Rules.family_of(b) and a.rank == b.rank:
		if b.rank == 1:
			options.append(FORM.A2)
			options.append(FORM.B2)
		elif b.rank == 2:
			options.append(b.form + 1)
	return options


func combine(donor: int, target: int, choice: int, replace := -1, badge := 0, index := 0) -> bool:
	if not choices(donor, target).has(choice):
		return false
	var a := get_unit(donor)
	var b := get_unit(target)
	var filled := Rules.inherited(b)
	if choice != ABSORB:
		# Older callers have no badge picker. Keep their promotions deterministic.
		if badge == 0:
			badge = Traits.Id.CLOCK if b.rank == 1 else Traits.Id.ECHO
			if Traits.values(b).has(badge):
				badge = Traits.Id.UNIQUE
		if Traits.reason(b, b.rank, badge, index, true) != "":
			return false
	elif badge != 0:
		return false
	if choice == ABSORB and Rules.needs_replace(a, b):
		if filled.size() == 1:
			replace = filled.keys()[0]
		if not filled.has(replace):
			notice = "CHOOSE AN IMPRINT TO REPLACE"
			return false
		filled.erase(replace)
	if not can_pack(a):
		notice = "MAKE POUCH SPACE FIRST"
		return false
	_remember()
	pouch.append_array(a.gear)
	if choice == ABSORB:
		b.seal = Rules.source(a)
		b.level = filled.get(b.seal, 0) + 1
		filled[b.seal] = b.level
		b.seals = filled
		notice = "INHERITED " + Rules.seal_name(b)
	else:
		Traits.bind(b, b.rank, badge, index)
		b.form = choice
		b.rank += 1
		notice = "PROMOTED TO " + Rules.card(b).name
	var reward := Traits.consume(trait_bank, a, b)
	if not reward.is_empty():
		notice = reward
	units.erase(a)
	return true


func track(id: int) -> bool:
	if battle or wave not in [1, 5, 9] or id == fate.pick:
		return false
	if id != -1 and id not in Fate.CHAPTER_IDS[Fate.chapter(wave)]:
		return false
	_remember()
	fate.pick = id
	notice = "OBJECTIVE SKIPPED" if id < 0 else "TRACKING " + Fate.CATALOG[id].name
	return true


func claim(id: int) -> bool:
	if battle or fate.pending.is_empty() or id not in fate.choices(self):
		return false
	if fate.pending[0] == Fate.Stone.MOSS_EYE:
		if pouch.size() >= Kit.POUCH:
			return false
		_remember()
		pouch.append(id)
		levels[id] = 1
		notice = "FREE ITEM IN POUCH"
	else:
		if fate_spaces() == 0:
			return false
		var point := _free_spot()
		if point == Vector2.ZERO:
			return false
		_remember()
		_deploy(id % 6, point)
		var form := fate.form(id)
		units.back().form = form
		units.back().rank = 1 if form == 0 else 2 if form in [1, 3] else 3
		arrivals = 1
		notice = "%s JOINED / DRAG TO MOVE" % Rules.card(units.back()).name
	fate.pending.pop_front()
	return true


func _free_spot() -> Vector2:
	# Fifteen candidates two spacings apart. Each existing ally can block at most one.
	for x in range(255, 511, 60):
		for y in range(148, 269, 60):
			if room(Vector2(x, y)):
				return Vector2(x, y)
	return Vector2.ZERO


func _fate_companions(stone: int) -> void:
	var bows := stone == Fate.Stone.TWINSEED
	var family := Rules.Role.BOW if bows else Rules.Roster.column(Rules.Role.MOTH,
		Rules.Roster.SPECIAL)
	var count: int = Fate.CATALOG[stone].value
	for i in count:
		var point := _free_spot() if fate_spaces() > 0 else Vector2.ZERO
		if point == Vector2.ZERO:
			reserve.append(family)
		else:
			_deploy(family, point)
			arrivals += 1
	var name_tag := "TWINSEED BOWS" if bows else "SPECIAL MOTH"
	notice = "%s / %d JOINED" % [name_tag, arrivals]
	if count > arrivals:
		notice += " / %d IN RESERVE" % (count - arrivals)


func start(edition := Battle.Balance.CURRENT) -> bool:
	if battle != null:
		return false
	if units.is_empty():
		if reserve.is_empty():
			_deploy(Rules.Role.WARD, START_POSITION)
			notice = "EMERGENCY WARD / READY TO FIGHT"
		else:
			notice = "PLACE A RESERVE FIRST"
		return false
	arrivals = 0
	_history.clear()
	revision += 1
	battle = Battle.new(wave, units, pouch, levels, sockets, fate.bonus(wave), region,
		trait_bank, difficulty, edition)
	return true


func advance() -> bool:
	if battle == null or battle.outcome != Battle.WIN or wave >= Book.LAST:
		return false
	revision += 1
	_keep_experience()
	for used in battle.spent:
		levels.erase(used)
		for unit in units:
			unit.gear.erase(used)
	var payout := Book.reward(wave)
	for actor in battle.allies:
		var unit := get_unit(actor.id)
		unit.tithe = 0 if wave % 4 == 0 else actor.tithe
		unit.paid = false if wave % 4 == 0 else actor.paid
	var earned := fate.resolve(self)
	battle.traits.commit(self, battle)
	supplies += payout.x
	marks += payout.y
	wave += 1
	region = maxi(region, 0)
	nudged = false
	can_shift = false
	discount = false
	rebate_used = false
	if (wave - 1) % Market.PERIOD == 0:
		market.refresh(levels)
	battle = null
	notice = "RESTED / +%d SUPPLIES +%d MARKS" % [payout.x, payout.y]
	if wave in Cores.OPEN:
		notice = "NEW CORE SOCKET / PRESS C"
	elif wave == Cores.CHANGE:
		notice = "ONE FREE CORE SWAP / PRESS C"
	if earned in [Fate.Stone.TWINSEED, Fate.Stone.MOONSTONE]:
		_fate_companions(earned)
	return true
