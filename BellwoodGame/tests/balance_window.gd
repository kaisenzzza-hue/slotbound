extends "res://tests/entry_window.gd"
## Inject viewport events and compare the displayed Scout model with live fighters.
const Sweep := preload("res://tests/balance_sweep.gd")


func run() -> void:
	change_scene_to_file(SHORT)
	await _scene(SHORT)
	screen.team = Sweep.company("branch_a", 11)
	screen.queue_redraw()
	await capture("balance_start")
	await tap("intel")
	await tap("log")
	await tap("enemy2_0")
	var elite := _profile()
	expect(elite.hp == 98 and is_equal_approx(elite.hit, 12.0), "Elite Ironcap stats")
	await capture("balance_elite")
	await tap("enemy2_3")
	var regular := _profile()
	expect(regular.hp == 90 and is_equal_approx(regular.hit, 11.6), "Regular pack scaling")
	await capture("balance_regular")
	await tap("back")
	await tap("main")
	var battle: Run.Team.Battle = screen.team.battle
	expect(battle.enemies[0].elite and battle.enemies[0].max_hp == elite.hp, "Elite spawned")
	for frame in 130:
		if screen.targets.has("inspect_2_-4"):
			break
		await process_frame
	var found := false
	for enemy in battle.enemies:
		if enemy.id == -4 and enemy.role == 2:
			found = not enemy.elite and enemy.max_hp == regular.hp and (
				is_equal_approx(enemy.hit, regular.hit))
	expect(found, "Regular spawned")
	await tap("inspect_2_-4")
	expect(_profile() == regular, "Inspect live regular of elite species")
	var tick := battle.tick
	await capture("balance_inspect")
	expect(battle.tick == tick, "Clock frozen in Scout")
	await tap("back")
	await tap("speed")
	await wait_report()
	expect(battle.outcome == battle.WIN, "Promoted formation clears standard wave 11")
	await tap("accept")
	await tap("intel")
	await tap("region5")
	await tap("enemy76")
	var owl := _profile()
	expect(owl.hp == 1858, "Veil boss HP before combat")
	await capture("balance_boss")
	await tap("back")
	screen.team = Sweep.company("branch_a", 12)
	screen.team.wave = 1
	screen.queue_redraw()
	await process_frame
	await process_frame
	await tap("main")
	for frame in 330:
		await process_frame
		if screen.team.battle.until_arrival() > 0:
			break
	expect(screen.team.battle.until_arrival() > 0, "Break between groups")
	await capture("balance_gap")
	await tap("speed")
	await wait_report()
	expect(screen.team.battle.defeated == 6 and screen.team.battle.outcome == 1, "Both groups")
	print("Balance window / elite, regular, inspection, boss and next arrival / failures = ",
		failures)
	quit(1 if failures else 0)


func _profile() -> Dictionary:
	var orders: Array = screen.team.orders(screen.scout_region)
	var first: int = orders[0].kind if orders[0].get("elite", false) else -1
	return screen._scout_stats(screen._elite_selected(orders, first))
