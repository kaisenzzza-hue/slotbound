extends "res://tests/arena_window.gd"
## Windowed checks of the production controls, no extra funds for the first wave.

const Market := preload("res://arena/market.gd")
const Kit := preload("res://arena/equipment.gd")


func run() -> void:
	print("Profile ", OS.get_user_data_dir())
	change_scene_to_file("res://main.tscn")
	await scene_changed
	screen = current_scene
	screen.team = Duo.ward_and_bow()
	screen.team.market = Market.new(771)
	await capture("initial")
	await tap("shop")
	await capture("counter")
	await tap("stock2")
	await tap("trade_buy")
	expect(screen.team.marks == 1 and screen.team.owner(2) == 0, "Buy Leaf Guard")
	await capture("packed")
	await tap("trade_equip")
	expect(screen.team.owner(2) == 1, "Equip Ward")
	await capture("worn")
	await tap("next_unit")
	await tap("trade_equip")
	expect(screen.team.owner(2) == 2, "Move to Bow")
	await tap("trade_remove")
	expect(screen.team.owner(2) == 0, "Remove")
	await tap("trade_sell")
	await tap("trade_sell")
	expect(screen.team.owner(2) == -1 and screen.team.marks == 2, "Confirmed resale")
	for i in 3:
		await tap("undo")
	expect(screen.team.owner(2) == 1, "Undo to Ward")
	await tap("field")
	await click(Vector2(398, 204))
	await capture("equipped")
	await tap("slot0")
	expect(screen.wearer == 1 and screen.item == 2, "Inspect Ward slot")
	await tap("main")
	await tap("main")
	await tap("speed")
	await tap("shop")
	expect(not screen.targets.has("trade_sell"), "No sales in battle")
	await tap("field")
	await wait_report()
	await capture("shop_win")
	expect(screen.team.battle.spent.has(2), "Used in battle")
	await tap("accept")
	expect(screen.team.owner(2) == -1 and screen.team.marks == 3, "Restocked after clear")
	await upgrade_run()
	if not failures:
		await browse()
	print("Window test failures = ", failures)
	quit(1 if failures else 0)


func upgrade_run() -> void:
	var cards: Array = screen.team.market.offers.duplicate()
	await tap("shop")
	await tap("stock15")
	await tap("trade_buy")
	await tap("trade_equip")
	expect(not screen.targets.has("trade_upgrade"), "One mark short")
	await capture("short")
	await tap("main")
	await tap("shop")
	expect(screen.team.market.offers == cards, "Stable while browsing")
	await tap("field")
	await tap("main")
	await tap("speed")
	await wait_report()
	await tap("accept")
	expect(screen.team.wave == 3 and screen.team.market.offers != cards, "Automatic restock")
	await tap("shop")
	await tap("item15")
	await capture("before_level")
	await tap("trade_upgrade")
	expect(screen.team.level(15) == 2 and screen.team.marks == 1, "Earned upgrade")
	await capture("upgraded")
	await tap("refresh")
	expect(screen.team.marks == 0 and not screen.targets.has("refresh"), "Refresh payment")
	var plan: Dictionary = screen.team.snapshot()
	await capture("restock")
	await tap("main")
	await process_frame
	reload_current_scene()
	await scene_changed
	screen = current_scene
	expect(screen.team.snapshot() == plan, "Scene reload kept item, stock and funds")
	await capture("resumed")
	await tap("main")
	expect(screen.team.battle.allies[0].amount(15) == 10, "Deployed level 2 Bark Glove")
	await tap("speed")
	await wait_report()
	await capture("after_level")
	await tap("back")
	await tap("home")
	await tap("reset")
	await tap("accept")


func browse() -> void:
	# Independent UI coverage fixture, with extra funds and six classes.
	screen.team = Duo.ward_and_bow()
	screen.team.wave = 5
	screen.team.marks = 900
	screen.team.market = Market.new(207)
	var positions := [Vector2(245, 155), Vector2(317, 164), Vector2(364, 240), Vector2(451, 160)]
	for role in [1, 3, 4, 5]:
		screen.team.reserve.append(role)
		screen.team.place(role, positions.pop_front())
	await tap("shop")
	var seen := {}
	for cycle in 13:
		var cards: Array = screen.team.market.offers.duplicate()
		for id in cards:
			if seen.has(id):
				continue
			seen[id] = true
			await purchase(id)
			if failures:
				return
		if cycle < 12:
			await tap("refresh")
	expect(seen.size() == 63, "All reachable")
	print("All ", seen.size(), " cards bought, equipped, maxed and sold")


func purchase(id: int) -> void:
	await tap("stock%d" % id)
	expect(screen.item == id, "Inspect %d" % id)
	await tap("trade_buy")
	for step in 6:
		if Kit.allowed(id, screen.team.get_unit(screen.wearer).role):
			break
		await tap("next_unit")
	await tap("trade_equip")
	expect(screen.team.owner(id) == screen.wearer, "Wear %d" % id)
	for level in range(2, Kit.maximum(id) + 1):
		await tap("trade_upgrade")
		expect(screen.team.level(id) == level, "Upgrade %d to %d" % [id, level])
	expect(not screen.targets.has("trade_upgrade"), "Hide invalid action at max")
	if id in [10, 30, 52, 62]:
		await capture("gear%d" % id)
	await tap("trade_sell")
	await tap("trade_sell")
	expect(screen.team.owner(id) == -1, "Sell %d" % id)
