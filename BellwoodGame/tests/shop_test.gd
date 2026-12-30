extends SceneTree

const Team := preload("res://arena/company.gd")
const Fixture := preload("res://tests/formation_fixture.gd")
const Kit := preload("res://arena/equipment.gd")
const GEAR := Kit.Catalog
const I := Kit.Id

var failures := 0


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)


func _initialize() -> void:
	check(GEAR.CATALOG.size() == 63, "Complete stock")
	for i in 63:
		_trade(i)
	_limits()
	_inheritance()
	_consumption()
	print("63 item transaction and inventory checks / failures = ", failures)
	quit(1 if failures else 0)


func _trade(i: int) -> void:
	var team := Team.new(20)
	team.market.offers[0] = i
	var unit := team.get_unit(1)
	unit.role = Kit.CLASSES.get(i, unit.role)
	var cost := Kit.cost(i)
	check(Kit.Id.keys()[i] == GEAR.CATALOG[i].name.replace(" ", "_"), "Atlas ID %d" % i)
	team.marks = cost - 1
	check(not team.trade("buy", i) and not team.can_undo(), "Insufficient funds")
	team.marks = cost
	check(team.trade("buy", i) and team.marks == 0 and team.owner(i) == 0, "Buy %d" % i)
	check(team.trade("equip", i, 1) and team.owner(i) == 1, "Equip %d" % i)
	team.marks = cost
	check(not team.trade("buy", i) and team.marks == cost, "Unique %d" % i)
	check(team.trade("remove", i) and team.owner(i) == 0, "Remove %d" % i)
	team.undo()
	check(team.owner(i) == 1, "Undo remove")
	check(team.trade("sell", i) and team.marks == cost + (cost >> 1), "Sell %d" % i)
	check(team.owner(i) == -1 and team.trade("buy", i), "Restock %d" % i)


func _limits() -> void:
	var team := Fixture.ward_and_bow()
	team.marks = 100
	check(not team.trade("buy", -1) and not team.trade("buy", 63), "Bounded")
	for i in 8:
		team.market.offers[0] = i
		team.trade("buy", i)
	team.market.offers[0] = 8
	check(not team.trade("buy", 8), "Full pouch")
	check(not team.trade("equip", 0, 1), "Bow restriction")
	for i in [0, 1, 2]:
		check(team.trade("equip", i, 2), "Three slots")
	check(not team.trade("equip", 3, 2), "Fourth blocked")
	for i in [8, 9, 10]:
		team.market.offers[0] = i
		team.trade("buy", i)
	check(not team.trade("remove", 1), "No overflow on removal")
	check(team.trade("equip", 1, 1) and team.owner(1) == 1, "Direct transfer when full")
	team.retire(1)
	check(team.units.size() == 2 and team.owner(1) == 1, "Retirement blocked")
	check(not team.combine(1, 2, Team.ABSORB), "No overflow with donor")
	team.trade("sell", 10)
	team.retire(1)
	check(team.owner(1) == 0 and team.units.size() == 1, "Retire returns gear")
	team.undo()
	check(team.owner(1) == 1 and team.units.size() == 2, "Undo retire")
	team.start()
	for verb in ["sell", "remove", "buy", "equip"]:
		check(not team.trade(verb, 1, 2), "Battle locked")


func _inheritance() -> void:
	var team := Fixture.ward_and_bow(1261)
	team.market.offers.assign([0, 1, 2, 3, 4])
	team.marks = 30
	team.pull()
	team.pull()
	team.place(0, Vector2(352, 201))
	team.trade("buy", 0)
	team.trade("equip", 0, 2)
	team.trade("buy", 1)
	team.trade("equip", 1, 3)
	check(team.combine(3, 2, Team.FORM.B2), "Promote")
	check(team.owner(1) == 0 and team.owner(0) == 2, "Promote keeps receiver gear")
	team.undo()
	check(team.combine(3, 2, Team.ABSORB) and team.owner(1) == 0, "Absorb returns gear")
	team.undo()
	check(team.owner(1) == 3 and team.owner(0) == 2, "Undo recovers donor")


func _consumption() -> void:
	var team := Team.new()
	team.market.offers[0] = I.LEAF_GUARD
	team.trade("buy", I.LEAF_GUARD)
	team.trade("equip", I.LEAF_GUARD, 1)
	team.start()
	team.battle.advance(91)
	check(team.battle.spent.has(I.LEAF_GUARD), "Guard triggered")
	check(team.advance() and team.owner(I.LEAF_GUARD) == -1, "Consumed on clear")
	check(team.trade("buy", I.LEAF_GUARD), "Rebuy used item")
