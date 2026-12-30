extends SceneTree
## Compare production records and every transaction against the independent Preview CSV.
const Team := preload("res://arena/company.gd")
const Fixture := preload("res://tests/formation_fixture.gd")
const Kit := preload("res://arena/equipment.gd")
const Market := preload("res://arena/market.gd")
const RunFile := preload("res://arena/run_file.gd")
var data := preload("res://tests/preview_data.gd").new()
var failures := 0
var levels := 0


func check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)


func _initialize() -> void:
	check(data.rows.size() == 63 and Kit.Catalog.CATALOG.size() == 63, "Source count")
	for id in 63:
		_item(id)
	check(levels == 131, "All level records")
	_rotation()
	_ownership()
	_save()
	print("Preview audit ", levels, " levels / failures = ", failures)
	quit(1 if failures else 0)


func _item(id: int) -> void:
	var team := Team.new(11)
	team.marks = 200
	var source := data.rows[id]
	var live: Dictionary = Kit.Catalog.CATALOG[id]
	var tag := "ID %02d " % (id + 1)
	check(source[0].to_int() == id + 1 and source[1].to_upper() == live.name, tag + "name")
	check(Kit.Catalog.RARITIES[live.grade] == source[3].to_upper(), tag + "grade")
	check(live.training == (source[4] == "Training"), tag + "type")
	check(Kit.maximum(id) == data.count(id), tag + "level count")
	check(Kit.cost(id) == data.price(id), tag + "price")
	check(not team.trade("upgrade", id), tag + "unowned")
	for cycle in 13:
		if id in team.market.offers:
			break
		team.refresh()
	var unit := team.get_unit(1)
	unit.role = Kit.CLASSES.get(id, unit.role)
	for lv in range(1, data.count(id) + 1):
		levels += 1
		var key := tag + "level %d " % lv
		check(Kit.stat(id, lv) == data.stat(id, lv), key + "value")
		check(Kit.value(id, lv) == data.magnitude(id, lv), key + "magnitude")
		check(" ".join(live.levels[lv - 1][1]) == data.effect(id, lv), key + "source effect")
		check(not Kit.effect(id, lv).contains("@"), key + "display text")
		var verb := "buy" if lv == 1 else "upgrade"
		var price := data.price(id)
		team.marks = price - 1
		var before := team.snapshot()
		check(not team.trade(verb, id) and before == team.snapshot(), key + "no debt")
		team.marks = price
		check(team.trade(verb, id) and team.marks == 0, key + "exact price")
		check(team.level(id) == lv, key + "live level")
		if lv == 1:
			check(team.trade("equip", id, 1), key + "equip")
		else:
			check(team.owner(id) == 1, key + "no unequip")
			team.undo()
			check(team.marks == price and team.level(id) == lv - 1, key + "undo")
			check(team.trade(verb, id), key + "redo")
		var battle := Team.Battle.new(1, team.units, team.pouch, team.levels)
		check(battle.allies[0].amount(id) == data.magnitude(id, lv), key + "deployed stat")
	team.marks = 50
	var maxed := team.snapshot()
	check(not team.trade("upgrade", id) and team.snapshot() == maxed, tag + "max")
	check(team.trade("remove", id) and team.level(id) == data.count(id), tag + "remove")
	check(team.trade("sell", id) and not team.levels.has(id), tag + "sell")
	check(team.trade("buy", id) and team.level(id) == 1, tag + "fresh copy")


func _rotation() -> void:
	for n in 50:
		var market := Market.new(n)
		var twin := Market.new(n)
		var seen := {}
		var previous: Array[int] = []
		for cycle in 13:
			check(market.offers.size() == 5 and market.offers == twin.offers, "Seeded five")
			for id in market.offers:
				check(id not in previous and market.offers.count(id) == 1, "No repeated cards")
				seen[id] = true
			previous = market.offers.duplicate()
			market.refresh({})
			twin.refresh({})
		check(seen.size() == 63, "Full rotation by draw 13")
	var team := Fixture.ward_and_bow(771)
	var start := team.market.snapshot()
	var stream := team.reel.rng.state
	check(not team.trade("buy", 0), "Block unavailable card")
	check(team.refresh() and team.marks == 2, "Manual refresh charge")
	var changed := team.market.snapshot()
	check(changed != start and team.reel.rng.state == stream, "Separate randomness")
	team.undo()
	check(team.marks == 3 and team.market.snapshot() == start, "Undo refresh")
	check(team.refresh() and team.market.snapshot() == changed, "No reroll on undo")
	team.undo()
	team.marks = 0
	check(not team.refresh() and start == team.market.snapshot(), "No free manual refresh")
	for wave in 2:
		team.start()
		check(not team.refresh(), "No combat refresh")
		team.battle.advance(91)
		check(team.advance(), "Starters can earn marks")
		check((team.market.snapshot() == start) == (wave == 0), "Rotate after two clears")


func _ownership() -> void:
	var team := Fixture.ward_and_bow(771)
	team.marks = 30
	for id in [2, 15]:
		team.trade("buy", id)
		check(team.trade("upgrade", id), "Upgrade in pouch")
		team.trade("equip", id, 1)
	team.refresh()
	check(team.trade("upgrade", 15) and team.level(15) == 3, "Off-shelf upgrade")
	check(team.trade("equip", 15, 2) and team.level(15) == 3, "Transfer")
	check(team.combine(1, 2, Team.ABSORB), "Absorb with upgraded gear")
	check(team.owner(2) == 0 and team.level(2) == 2 and team.level(15) == 3, "Keep both")
	team.undo()
	check(team.owner(2) == 1 and team.level(2) == 2, "Undo with levels")
	team.start()
	check(not team.trade("upgrade", 2), "No in-combat upgrade")


func _save() -> void:
	var loc := "user://upgrade-test-%d.bin" % Time.get_ticks_usec()
	var file := RunFile.new(loc)
	var team := Team.new(771)
	team.marks = 30
	team.pull()
	team.trade("buy", 2)
	team.trade("equip", 2, 1)
	team.trade("upgrade", 2)
	team.trade("buy", 15)
	team.trade("upgrade", 15)
	team.refresh()
	check(file.save(team), "Write planning checkpoint")
	var copy := RunFile.new(loc).resume_run()
	check(copy.snapshot() == team.snapshot(), "Read plan, stock, inventory, RNGs")
	copy.undo()
	check(copy.marks == team.marks + 1 and copy.level(15) == 2, "Saved undo")
	team.start()
	for frame in 600:
		team.battle.advance(Team.Battle.STEP)
		if not team.battle.spent.is_empty():
			break
	check(team.battle.allies[0].guard_left == 1, "First charge")
	check(file.save(team, true), "Save during battle")
	copy = RunFile.new(loc).resume_run()
	check(copy.battle != null and copy.battle.paused, "Resume paused")
	if not copy.battle:
		return
	check(copy.battle.tick == team.battle.tick and copy.battle.allies[0].guard_left == 1,
		"Restore charge and clock")
	copy.battle.paused = false
	copy.battle.advance(91)
	check(file.save(copy, true), "Save report")
	var report := RunFile.new(loc).resume_run()
	check(report.advance() and not report.advance(), "No duplicate reward")
	check(report.owner(2) == -1 and not report.levels.has(2), "No duplicated item")
	check(report.level(15) == 2 and report.owner(15) == 0, "Unspent equipment remains")
	check(file.save(report), "Save after reward")
	var corrupt := FileAccess.open(loc, FileAccess.WRITE)
	corrupt.store_8(1)
	corrupt.close()
	var recovered := RunFile.new(loc).resume_run()
	check(recovered.battle != null and recovered.advance(), "Recover previous generation")
