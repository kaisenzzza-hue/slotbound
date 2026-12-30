extends "res://tests/long_window.gd"
## Run in a fresh sandbox. Pass -- --complete after mixed_window and long_window.
const Lodge := preload("res://arena/lodge.gd")


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-Long-Legacy-") or (
			DisplayServer.get_name() == "headless"):
		push_error("Use an isolated Lodge QA window")
		quit(2)
		return
	_run.call_deferred()


func _press(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)
	await _frame()


func _run() -> void:
	var complete := "--complete" in OS.get_cmdline_user_args()
	if not complete and FileAccess.file_exists(Lodge.SLOT):
		push_error("Use a new, empty QA profile")
		quit(2)
		return
	root.focus_exited.connect(func(): losses += 1)
	change_scene_to_file("res://main.tscn")
	await _scene("res://main.tscn")
	if complete:
		await _full()
	else:
		await _fresh()
	print("Lodge window / ", "completion" if complete else "fresh", " / renown ",
		game.lodge.total(), " / focus pauses ", pauses, " / failures = ", failures)
	quit(1 if failures else 0)


func _fresh() -> void:
	await _press(KEY_H)
	check(game.modal == "lodge" and game.lodge.total() == 0, "Fresh Hall")
	await _click("heir14")
	check(not game.targets.has("adopt"), "Locked final item")
	await _capture("lodge_locked")
	await _press(KEY_ESCAPE)
	await _click("main")
	await _classic_win()
	if failures:
		return
	check(game.lodge.total() == 1 and game.lodge.unlocked == 15, "Ward earned first heirloom")
	await _capture("lodge_first")
	await _click("lodge")
	for i in 3:
		await _press(KEY_TAB)
	await _press(KEY_ENTER)
	check(game.showcase == 1 and game.lodge.chosen == -1, "Tab inspects without adopting")
	await _click("heir0")
	await _click("adopt")
	await _capture("lodge_chosen")
	check(game.team.levels.is_empty() and Lodge.new().chosen == 15, "Next run only")
	await _click("back")
	check(game.modal == "report", "Back to victory")
	await _click("accept")
	var plan: Dictionary = game.team.snapshot()
	await _open()
	if failures:
		return
	check(game.run.owner(15) == 1 and game.run.level(15) == 1, "First campaign inherits")
	await _fight(1)
	check(game.lodge.total() == 2, "Shared progress")
	await _press(KEY_H)
	await _press(KEY_LEFT)
	check(game.showcase == 0, "Previous card")
	await _press(KEY_RIGHT)
	await _press(KEY_ENTER)
	check(Lodge.new().chosen == 4, "Keyboard picks second heirloom")
	await _press(KEY_H)
	await _click("accept")
	await _click("home")
	await _capture("lodge_menu")
	await _click("lodge")
	await _click("back")
	await _click("leave")
	await _scene("res://main.tscn")
	check(game.team.snapshot() == plan, "Changing selection preserved older Classic")
	await _click("home")
	await _click("reset")
	await _click("accept")
	check(game.team.owner(4) == 1, "New Classic receives selected item")
	await _click("main")
	await _press(KEY_H)
	var tick: int = game.team.battle.tick
	for i in 8:
		await _frame()
	check(game.team.battle.tick == tick, "Reading Lodge suspends simulation")
	await _press(KEY_ESCAPE)
	await _classic_win()
	check(game.lodge.total() == 2 and game.lodge.unlocked == -1, "Replay cannot earn again")
	await _click("lodge")
	await _click("clear_pick")
	check(Lodge.new().chosen == -1 and game.team.owner(4) == 1, "Unequip next run only")
	await _click("back")
	await _click("accept")
	await _click("home")
	await _click("reset")
	await _click("accept")
	check(game.team.levels.is_empty(), "Unassisted restart")
	await _open()
	if failures:
		return
	check(game.run.wave == 2 and game.run.owner(15) == 1, "Saved Long Watch gear unchanged")
	await _click("home")
	await _click("reset")
	await _click("accept")
	check(game.run.levels.is_empty() and game.lodge.total() == 2, "Reset retains progress")


func _classic_win() -> void:
	await _click("speed")
	for i in 1600:
		if game.modal == "report" or failures:
			break
		if game.team.battle.paused:
			check(losses > pauses, "Unexpected pause")
			pauses += 1
			await _click("main")
		await _frame()
	check(game.modal == "report" and game.team.battle.outcome == Run.Battle.WIN, "Classic win")


func _full() -> void:
	check(game.lodge.total() == 72, "Both final victories recorded on disk")
	if failures:
		return
	await _press(KEY_H)
	for i in Lodge.ITEMS.size():
		await _click("heir%d" % i)
		check(game.targets.has("adopt") and game.showcase == i, "Usable slot %d" % i)
	await _click("adopt")
	await _capture("lodge_complete")
	await _click("back")
	await _open()
	check(game.run.wave == 60 and game.modal == "report", "Campaign victory is preserved")
	await _click("accept")
	await _click("reset")
	await _click("accept")
	check(game.run.owner(46) == 1 and game.lodge.total() == 72, "Elk Saddle starts equipped")
	await _click("unit")
	await _capture("lodge_equipped")
	await _click("close_unit")
	await _fight(1)
	check(game.lodge.total() == 72 and Lodge.new().chosen == 46, "Cap survives replay")
