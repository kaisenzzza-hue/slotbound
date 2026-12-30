extends "res://tests/mixed_test.gd"
## Windowed fixed-party campaign. Exercise the real controller, physics, focus and report.
var game: Control


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-") or DisplayServer.get_name() == "headless":
		push_error("Use a window and an isolated Bellwood-QA- profile")
		quit(2)
		return
	_run.call_deferred()


func _press(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)
		await process_frame


func _record_focus_exit() -> void:
	if is_instance_valid(game) and game.team.battle:
		print("Focus exited on wave ", game.team.wave, " at tick ", game.team.battle.tick)


func _run() -> void:
	Engine.set_meta("test_checkpoint", "user://mixed-window-%d.bin" % Time.get_ticks_usec())
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	root.focus_exited.connect(_record_focus_exit)
	game.team = _party()
	for wave in range(1, 13):
		game._main_action()
		await RenderingServer.frame_post_draw
		var b: B = game.team.battle
		if not b or game.team.wave != wave:
			check(false, "Start wave %d" % wave)
			break
		if wave == 1:
			await _press(KEY_P)
			var paused_at := b.tick
			await process_frame
			check(b.paused and b.tick == paused_at, "Pause")
			await _press(KEY_P)
		await _press(KEY_X)
		check(b.speed == 2, "Speed change")
		var captured := false
		var group := b.allies[1].group
		var rang := false
		while b.outcome == B.PLAYING and not b.paused and not failures:
			if not rang and b.tick >= 30:
				await _press([KEY_1, KEY_2, KEY_3][group])
				rang = true
				check(b.cores.start >= 0 and b.cores.group == group, "Group bell")
			if wave == 12 and b.tick >= 120 and not captured:
				await _capture("mixed_battle")
				captured = true
			await process_frame
		await RenderingServer.frame_post_draw
		print("Wave ", wave, " tick ", b.tick, " paused ", b.paused, " outcome ", b.outcome,
			" modal ", game.modal, " defeated ", b.defeated)
		check(b.outcome == B.WIN and game.modal == "report", "Report %d" % wave)
		check(not game.save_error, "Isolated checkpoint")
		if failures:
			break
		victories += 1
		if wave == 12:
			await _capture("mixed_final")
		else:
			game._accept()
	check(victories == 12, "All twelve battles completed in the window")
	print("Fixed-party window ", victories, "/12 / failures = ", failures)
	quit(1 if failures else 0)


func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	check(picture.save_png("user://" + label + ".png") == OK, "Save image")
