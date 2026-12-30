extends "res://tests/long_window.gd"
## Drive a fresh attempt using actual buttons. No wave jumps, edited allies or injected rewards.
const Slot := preload("res://arena/endless_file.gd")
const TITLE := "res://title.tscn"
const ARENA := "res://endless.tscn"


func _capture(tag: String) -> void:
	await _frame()
	var pic := root.get_texture().get_image()
	check(pic.save_png("user://" + tag + ".png") == OK, "Screenshot " + tag)


func _run() -> void:
	if FileAccess.file_exists(Slot.ENDLESS_SLOT):
		push_error("Use a fresh Endless QA profile")
		quit(2)
		return
	root.title = "Bellwood QA / Endless"
	root.focus_exited.connect(_record_blur)
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	await _click("new")
	await _click("slot2")
	await _capture("campaigns")
	await _click("go")
	await _scene(ARENA)
	check(game.team.units.size() == 3 and game.team.wave == 1, "Three starting allies")
	await _capture("opening")
	await _click("route")
	await _capture("first_map")
	await _click("scout_row4")
	check(game.scout_region == 4 and not game.targets.has("accept"), "Fixed route scout")
	await _capture("scout")
	await _click("back")
	check(game.modal == "route", "Return to map")
	await _click("back")
	await _click("home")
	await _capture("home")
	await _click("reset")
	await _click("back")
	await _click("back")
	for n in range(1, 161):
		check(game.team.wave == n and not game.save_error, "Wave %d" % n)
		await _prepare(n)
		if failures:
			break
		if n == 5:
			await _click("train")
			await _click("pupil7")
			await _capture("moth")
			await _click("back")
			await _capture("boss")
		await _fight(n)
		if failures or game.team.battle.outcome == Run.Battle.LOSS:
			break
		if n in [5, 30]:
			await _capture("clear%d" % n)
		await _click("accept")
		if n == 30:
			var state: Dictionary = game.team.snapshot()
			await _capture("second_lap")
			await _click("home")
			await _resume()
			check(game.team.snapshot() == state, "Second lap restored")
	if not failures:
		await _finish_run()
	if failures:
		await _capture("failure")
	print("Endless window / wins ", wins, " / bosses ", bosses, " / focus pauses ", pauses,
		" / failures = ", failures)
	quit(1 if failures else 0)


func _resume() -> void:
	await _click("title")
	await _scene(TITLE)
	await _click("continue")
	check(game.campaign == 2 and game.targets.has("slot2"), "Only Endless is readable")
	await _capture("continue")
	await _click("go")
	await _scene(ARENA)


func _fight(n: int) -> void:
	await _click("main")
	if n == 1:
		await _click("main")
		check(game.modal == "pause", "Paused first wave")
		var saved_tick: int = game.team.battle.tick
		await _resume()
		check(game.team.battle.paused and game.team.battle.tick == saved_tick, "Paused replay")
		await _click("main")
	var b: Run.Battle = game.team.battle
	if not b or failures:
		check(false, "Missing fight")
		return
	await _ring_at_opening(b)
	if failures:
		return
	await _click("speed")
	if n == 5:
		await _capture("fight")
	for frame in 1800:
		if b.outcome != b.PLAYING:
			break
		if b.paused:
			await _resume_focus(b)
			if failures:
				return
		await process_frame
	await _frame()
	check(game.modal == "report" and not game.save_error, "Reached report")
	if b.outcome == b.WIN:
		wins += 1
		bosses += int(b.boss_wave())
	print("Wave ", n, " / ", b.tick, " ticks / ", b.alive(b.allies), " standing")


func _finish_run() -> void:
	check(wins > 30 and bosses == wins / 5 and game.team.best() == wins, "Second lap score")
	check(game.team.battle.outcome == Run.Battle.LOSS, "Natural defeat")
	await _capture("defeat")
	await _click("back")
	check(game.modal == "" and game.team.battle.outcome == Run.Battle.LOSS, "Inspect final field")
	await _click("main")
	await _click("details")
	await _click("back")
	await _resume()
	check(game.modal == "report" and not game.targets.has("regroup"), "No rewind")
	await _click("accept")
	await _capture("restart")
	await _click("back")
	check(game.modal == "report" and game.team.wave == wins + 1, "Cancel restart")
	await _click("accept")
	await _click("accept")
	check(game.team.wave == 1 and game.team.best() == wins, "Restart keeps best")
	await _click("home")
	await _click("title")
	await _scene(TITLE)
	await _click("new")
	await _click("slot2")
	await _click("level2")
	await _click("go")
	check(game.modal == "confirm", "Confirm before replacing")
	await _click("replace")
	await _scene(ARENA)
	check(game.team.difficulty == 2 and game.team.best() == 0 and (
		game.team.records[1] == wins), "Separate difficulty records")
	await _click("home")
	await _capture("records")
	for path in [Slot.DEFAULT, Slot.SLOT, Slot.Lodge.SLOT]:
		check(not FileAccess.file_exists(path), "No campaign or Lodge write")
