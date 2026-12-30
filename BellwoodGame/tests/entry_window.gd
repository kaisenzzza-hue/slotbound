extends "res://tests/arena_window.gd"
## Exercise the real title scene with fresh private save slots. Never reset a real profile.
const SHORT := "res://main.tscn"
const LONG := "res://long_watch.tscn"
const TITLE := "res://title.tscn"
const LESSON := "res://tutorial.tscn"
const Run := preload("res://arena/run_file.gd")
const Camp := preload("res://arena/long_file.gd")
const EndlessSlot := preload("res://arena/endless_file.gd")
const HALL := preload("res://arena/lodge.gd")


func _scene(path: String) -> void:
	for i in 60:
		await process_frame
		if current_scene and current_scene.scene_file_path == path:
			screen = current_scene
			await RenderingServer.frame_post_draw
			await process_frame
			return
	expect(false, "Expected scene " + path)
	quit(1)


func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	await process_frame
	await process_frame


func _saves() -> Dictionary:
	var result := {}
	for file in [Run.DEFAULT, Camp.SLOT, EndlessSlot.ENDLESS_SLOT, HALL.SLOT]:
		for suffix in ["", ".prev"]:
			if FileAccess.file_exists(file + suffix):
				result[file + suffix] = FileAccess.get_sha256(file + suffix)
	return result


func run() -> void:
	Engine.remove_meta("test_checkpoint")
	if not _saves().is_empty():
		push_error("Use a fresh QA directory")
		quit(1)
		return
	expect(ProjectSettings.get_setting("application/run/main_scene") == TITLE, "F5 opens title")
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	await capture("first_title")
	expect(not screen.targets.has("continue") and _saves().is_empty(), "Clean launch")
	await _press(KEY_ENTER)
	expect(screen.modal == "new", "Keyboard opens New Game")
	await _press(KEY_ESCAPE)
	await tap("settings")
	await tap("dim")
	await tap("motion")
	await tap("labels")
	await capture("settings")
	await tap("audio")
	await tap("less1")
	await tap("back")
	await tap("back")
	await tap("tutorial")
	await _scene(LESSON)
	await _lesson()
	if failures:
		quit(1)
		return
	expect(_saves().is_empty(), "No practice profile or progress")
	await tap("new")
	await tap("level0")
	await capture("campaigns")
	await tap("go")
	await _scene(SHORT)
	expect(screen.team.difficulty == 0 and screen.team.units.size() == 1, "Story start")
	expect(screen.reduced and screen.dim_field and screen.unit_labels and
		screen.sound.levels[1] == 50, "Saved preferences")
	await capture("story_start")
	await tap("main")
	for i in 34:
		await process_frame
	await _press(KEY_P)
	var tick: int = screen.team.battle.tick
	await capture("pause")
	await tap("details")
	await tap("back")
	await tap("reset")
	await tap("back")
	await tap("settings")
	await tap("audio")
	await tap("defaults")
	await tap("back")
	await tap("display_reset")
	await tap("back")
	expect(screen.modal == "pause" and screen.team.battle.tick == tick, "Frozen across menus")
	await tap("title")
	await _scene(TITLE)
	var stored := _saves()
	await tap("new")
	await tap("go")
	await capture("confirm")
	await tap("back")
	expect(_saves() == stored, "Cancel preserves both generations")
	await tap("slot1")
	await tap("level2")
	await tap("go")
	await _scene(LONG)
	expect(screen.team.difficulty == 2 and not screen.reduced, "Veteran Long Watch")
	await tap("home")
	await tap("reset")
	await tap("accept")
	expect(screen.team.difficulty == 2, "Same difficulty after restart")
	await tap("home")
	await tap("title")
	await _scene(TITLE)
	await capture("return_title")
	await tap("continue")
	await tap("slot1")
	await capture("saves")
	await tap("go")
	await _scene(LONG)
	await tap("home")
	await tap("title")
	await _scene(TITLE)
	await tap("continue")
	await tap("slot0")
	await tap("go")
	await _scene(SHORT)
	expect(screen.team.battle.paused and screen.team.battle.tick == tick, "Continue at exact tick")
	await tap("main")
	await tap("speed")
	await wait_report()
	await capture("story_report")
	await tap("details")
	await capture("details")
	await tap("back")
	expect(screen.modal == "report" and screen.lodge.total() == 1, "Report and Lodge")
	await tap("title")
	await _scene(TITLE)
	stored = _saves()
	await tap("tutorial")
	await _scene(LESSON)
	await _alternate_lesson()
	await tap("exit")
	await _scene(TITLE)
	expect(stored == _saves(), "Alternate practice preserved existing profiles")
	await tap("new")
	await tap("go")
	await tap("replace")
	await _scene(SHORT)
	expect(screen.team.difficulty == 1 and screen.team.battle == null, "Confirmed replacement")
	expect(Camp.new().preview().difficulty == 2 and screen.lodge.total() == 1, "Separate saves")
	print("Entry window / tutorial, both slots, pause, options, resume, results / failures = ",
		failures)
	quit(1 if failures else 0)


func _lesson() -> void:
	await capture("lesson")
	await click(screen.team.units[0].pos)
	expect(screen.targets.has("meet") and screen.selected == -1, "Keep lesson controls visible")
	await _press(KEY_ENTER)
	await tap("helper")
	await capture("lesson_move")
	await drag(screen.team.get_unit(2).pos, Vector2(250, 225))
	expect(screen.step == 2, "Reject misplaced practice unit")
	await drag(screen.team.get_unit(2).pos, screen.SPOT)
	expect(screen.team.get_unit(2).pos.distance_to(screen.team.get_unit(1).pos) <= 86,
		"The Ward is within the Bell support radius")
	await tap("company")
	await capture("lesson_absorb")
	await drag(screen.team.get_unit(4).pos, screen.team.get_unit(1).pos)
	await tap("pick0")
	await tap("accept")
	expect(screen.team.get_unit(1).seal == 0, "Inherit Bow imprint")
	await drag(screen.team.get_unit(3).pos, screen.team.get_unit(2).pos)
	await capture("lesson_choice")
	await tap("pick1")
	await tap("accept")
	await capture("lesson_trait")
	await tap("accept")
	expect(screen.team.get_unit(2).rank == 2, "Promote through trait")
	await tap("shop")
	await capture("lesson_shop")
	await tap("trade_buy")
	await tap("trade_equip")
	await tap("field")
	expect(screen.team.owner(15) == 1, "Wear glove")
	if failures:
		return
	await tap("main")
	await tap("speed")
	for i in 900:
		await process_frame
		if screen.modal == "finished":
			break
		if screen.team.battle.paused:
			await tap("main")
	await capture("lesson_end")
	expect(screen.modal == "finished" and screen.team.battle.outcome == 1, "Practice win")
	await tap("again")
	expect(screen.step == 0 and screen.team.units.size() == 1, "Replay")
	await tap("exit")
	await _scene(TITLE)


func _alternate_lesson() -> void:
	for i in 5:
		await _press(KEY_ENTER)
	expect(screen.modal == "combine", "Enter targets the Ward")
	await _press(KEY_ESCAPE)
	expect(screen.step == 4 and screen.modal == "", "Cancel and repeat")
	await _press(KEY_ENTER)
	await _press(KEY_ENTER)
	await _press(KEY_ENTER)
	await _press(KEY_ENTER)
	expect(screen.step == 5 and screen.modal == "combine", "Keyboard promotion")
	await tap("pick2")
	await tap("accept")
	await tap("accept")
	expect(screen.team.get_unit(2).form == 3, "Signal branch")
	await tap("shop")
	await tap("trade_buy")
	await tap("trade_equip")
	await tap("main")
	await tap("main")
	if not screen.team.battle:
		expect(false, "Training battle")
		return
	await _press(KEY_P)
	var at_tick: int = screen.team.battle.tick
	for i in 5:
		await process_frame
	expect(screen.team.battle.tick == at_tick, "Practice pause")
	await _press(KEY_P)
	await tap("speed")
	for i in 900:
		await process_frame
		if screen.modal == "finished":
			break
	expect(screen.modal == "finished" and screen.team.battle.outcome == 1, "Signal win")
