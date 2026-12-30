extends "res://tests/entry_window.gd"
## Real viewport navigation. Isolated fixtures exercise losses and unusually large parties.
const Journal := preload("res://arena/journal.gd")


func _type_word(word: String) -> void:
	for ch in word:
		var event := InputEventKey.new()
		event.keycode = ch.unicode_at(0) as Key
		event.unicode = ch.unicode_at(0)
		event.pressed = true
		root.push_input(event, true)
		await process_frame
		await process_frame


func run() -> void:
	Engine.remove_meta("test_checkpoint")
	if not _saves().is_empty() or FileAccess.file_exists(Journal.SLOT):
		quit(2)
		return
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	await capture("guide_title")
	await tap("collection")
	expect(screen.guide.found.size() == 215, "All forms by default")
	await tap("search")
	await _type_word("WARD")
	await _press(KEY_ENTER)
	expect(screen.guide.selected >= 0 and screen.guide.query == "WARD", "Typed name")
	await tap("branch3")
	await tap("branch4")
	expect(screen.guide.selected % 5 == 4, "Inspect mastery")
	await tap("reset_filters")
	await tap("pg_next")
	await tap("pg_prev")
	await tap("found")
	expect(screen.guide.found.is_empty(), "Unplayed campaign")
	await tap("back")
	expect(_saves().is_empty() and not FileAccess.file_exists(Journal.SLOT), "Title read only")
	await tap("new")
	await tap("go")
	await _scene(SHORT)
	await _press(KEY_J)
	await tap("entry10")
	await capture("guide_forms")
	await tap("branch2")
	await capture("guide_branch")
	await tap("category1")
	await tap("rarity")
	await tap("rarity")
	expect(screen.guide.found.size() == 18, "Boss filter")
	await capture("guide_boss")
	await tap("category2")
	await tap("value1")
	await capture("guide_items")
	for i in range(3, 8):
		await tap("category%d" % i)
		if i in [5, 6]:
			await tap("value4")
		await capture("guide_tab%d" % i)
	await _press(KEY_ESCAPE)
	expect(screen.modal == "" and screen.journal.count() == 1, "No false unlocks")
	await _loss()
	await _large()
	await tap("title")
	await _scene(TITLE)
	await _press(KEY_J)
	await tap("found")
	expect(screen.guide.unlocked >= 6, "Saved forms")
	await capture("guide_found")
	await tap("back")
	await tap("new")
	await tap("slot1")
	await tap("go")
	await _scene(LONG)
	await tap("home")
	await tap("collection")
	await tap("category7")
	expect(screen.guide.earned >= 4, "Shared honors")
	await tap("back")
	expect(screen.modal == "home", "Long Watch return")
	print("Guide, retry, shared discoveries, large party / failures = ", failures)
	quit(1 if failures else 0)


func _loss() -> void:
	screen.team.wave = 3
	screen.team.revision += 1
	screen.queue_redraw()
	await process_frame
	await tap("main")
	await tap("speed")
	await _press(KEY_P)
	var tick: int = screen.team.battle.tick
	await tap("collection")
	await tap("search")
	await _type_word("RPH")
	await _press(KEY_ESCAPE)
	await tap("back")
	expect(screen.modal == "pause" and screen.team.battle.tick == tick, "Modal isolation")
	await tap("resume")
	await wait_report()
	expect(screen.team.can_recover(), "Lone Ward loses wave 3")
	await capture("guide_retry")
	await tap("collection")
	await tap("category1")
	await tap("found")
	expect(screen.guide.unlocked > 0, "Enemies recorded")
	await capture("guide_seen")
	await tap("back")
	expect(screen.modal == "report", "Return to report")
	await tap("accept")
	expect(screen.team.wave == 3 and screen.team.hearts == 4, "Retry once")
	var restored := Run.new().resume_run()
	expect(restored.wave == 3 and restored.hearts == 4, "Retry saved")


func _large() -> void:
	screen.lodge.record(12, 12)
	screen.team.command = screen.lodge.command_limit()
	for i in 9:
		screen.team._deploy(i % 6, screen.team._free_spot())
	screen.team.revision += 1
	screen.queue_redraw()
	await process_frame
	await tap("main")
	await tap("speed")
	await capture("guide_party")
	await _press(KEY_P)
	await tap("details")
	await capture("guide_stats")
	await tap("back")
	await tap("resume")
	await wait_report()
	expect(screen.team.battle.outcome == 1 and screen.team.units.size() == 10, "Victory")
	await tap("accept")
	expect(screen.team.wave == 4 and screen.team.units.size() == 10, "Keep all allies")
	await tap("home")
