extends "res://tests/entry_window.gd"
## Exercise actual title and direct scene paths with deliberately incompatible data.


func run() -> void:
	Engine.remove_meta("test_checkpoint")
	if not _saves().is_empty():
		quit(2)
		return
	for slot in [Run.new(), Camp.new(), EndlessSlot.new()]:
		expect(slot.save(slot.new_run(), true), "First generation")
		expect(slot.save(slot.new_run(), true), "Fallback generation")
		var future := FileAccess.open(slot.path, FileAccess.WRITE)
		future.store_var({"format": Run.FORMAT + 1, "payload": "preserve"})
		future.close()
	var before := _saves()
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	expect(not screen.targets.has("continue"), "No downgrade from title")
	await tap("new")
	await capture("protected")
	expect(not screen.targets.has("go") and screen.focus_key == "back", "No overwrite")
	for path in [SHORT, LONG, "res://endless.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		await _scene(TITLE)
		expect(_saves() == before, "Direct entry leaves both generations alone")
		expect(not FileAccess.file_exists("user://bellwood-journal-v1.bin"), "No discoveries")
	print("Protected slots / all three campaigns / failures = ", failures)
	quit(1 if failures else 0)
