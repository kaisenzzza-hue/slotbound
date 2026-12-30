extends "res://tests/entry_window.gd"
## All pictures come from the live interface. Only the party fixtures are scripted.
const Sweep := preload("res://tests/balance_sweep.gd")


func _check_targets() -> void:
	for key in screen.targets:
		var rect: Rect2i = screen.targets[key]
		expect(Rect2i(0, 0, 640, 360).encloses(rect), "In bounds " + key)
		expect(screen.hit(rect.get_center()) == key, "Uncovered " + key)


func _picture(tag: String) -> void:
	await capture("ui_" + tag)
	_check_targets()


func _check_focus() -> void:
	var before: Dictionary = screen.team.snapshot()
	await _press(KEY_TAB)
	expect(screen.keyboard and screen.targets.has(screen.focus_key), "Tab focuses a control")
	var key := "item%d" % screen.team.market.offers[0]
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(screen.targets[key].get_center())
	motion.global_position = motion.position
	motion.relative = Vector2(2, 0)
	root.push_input(motion, true)
	await _picture("hint")
	expect(not screen.keyboard and screen.hit(screen.pointer) == key, "Mouse takes focus")
	expect(screen.team.snapshot() == before, "Hints leave gameplay untouched")


func run() -> void:
	if not _saves().is_empty():
		quit(2)
		return
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	await _picture("title")
	await _press(KEY_ENTER)
	await _picture("choice")
	await tap("go")
	await _scene(SHORT)
	await _picture("field")
	await _check_focus()
	await click(screen.team.units[0].pos)
	await _picture("unit")
	expect(screen.targets.traits.end.y <= screen.targets.marks.position.y, "Traits clear imprints")
	for index in 3:
		expect(screen.targets.has("slot%d" % index), "Equipment slot %d" % index)
	await tap("slot0")
	await _picture("shop")
	await tap("field")
	screen.team = Sweep.company("branch_a", 12)
	screen.team.sockets.assign([0, 34])
	screen.team.hearts = 2
	screen.queue_redraw()
	await _picture("sockets")
	await tap("main")
	await _picture("boss")
	if screen.team.battle.paused and screen.modal.is_empty():
		await tap("main")
	await _press(KEY_P)
	var tick: int = screen.team.battle.tick
	await _picture("pause")
	expect(screen.modal == "pause" and screen.team.battle.tick == tick, "Paused overlay")
	var size := root.get_texture().get_image().get_size()
	expect(size == Vector2i(640, 360), "Native pixel size")
	print("UI review / window ", DisplayServer.window_get_size(), " / viewport ", size,
		" / failures = ", failures)
	quit(1 if failures else 0)
