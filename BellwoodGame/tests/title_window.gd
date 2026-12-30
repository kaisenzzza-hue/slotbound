extends "res://tests/entry_window.gd"
## Only run on an empty temporary profile. Use -- --capture for one native-size loop.
const Art := preload("res://arena/moonrise.gd")
const ORDER := ["new", "tutorial", "collection", "settings", "quit"]


func _picture() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _buttons(order: Array) -> void:
	expect(screen.targets.keys() == order, "Menu and keyboard order")
	for key in order:
		var area: Rect2i = screen.targets[key]
		expect(Rect2i(0, 0, 640, 360).encloses(area), "Onscreen " + key)
		expect(screen.hit(area.get_center()) == key, "Hit center " + key)
		for other in order:
			if other != key:
				expect(not area.intersects(screen.targets[other]), "Separate hit areas")


func _sheet(tex: Texture2D, size: Vector2i) -> void:
	var sheet := tex.get_image()
	expect(sheet.get_size() == size * 4, "4 by 4 atlas")
	var frames := {}
	for index in 16:
		var origin := Vector2i(index % 4, index >> 2) * size
		var cel := sheet.get_region(Rect2i(origin, size))
		expect(cel.get_pixel(0, 0).a == 0, "Transparent corner")
		expect(cel.get_used_rect().has_area(), "Visible frame")
		frames[hash(cel.get_data())] = true
	expect(frames.size() >= 12, "Distinct animated poses")


func _record() -> void:
	# Step the rendered illustration on whole ticks so a slow GPU cannot skip frames.
	screen.set_process(false)
	for i in roundi(Art.LOOP * Art.FPS):
		screen.planning_time = (i + 0.25) / Art.FPS
		screen.queue_redraw()
		var frame := await _picture()
		expect(frame.save_png("user://moonrise-%03d.png" % i) == OK, "Save preview frame")
	print("Recorded ", roundi(Art.LOOP * Art.FPS), " title frames")
	screen.set_process(true)


func _motion() -> void:
	var clock: float = screen.planning_time
	var still := await _picture()
	expect(still.get_size() == Vector2i(640, 360), "Native resolution")
	for i in 18:
		await process_frame
	var changed := await _picture()
	expect(clock != screen.planning_time and still.get_data() != changed.get_data(),
		"Title animates without user input")
	await tap("settings")
	clock = screen.planning_time
	for i in 10:
		await process_frame
	expect(clock == screen.planning_time, "Overlay freezes clock")
	await tap("motion")
	await tap("back")
	expect(screen.reduced, "Reduced motion active")
	still = await _picture()
	for i in 22:
		await process_frame
	screen.queue_redraw()
	changed = await _picture()
	expect(screen.planning_time == clock and still.get_data() == changed.get_data(),
		"Reduced motion freezes all layers across redraws")
	await tap("settings")
	await tap("motion")
	await tap("back")


func run() -> void:
	if DisplayServer.get_name() == "headless" or not _saves().is_empty():
		push_error("Use a fresh windowed QA profile")
		quit(2)
		return
	_sheet(Art.FENN, Vector2i(106, 84))
	_sheet(Art.RIBBON, Vector2i(216, 32))
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	_buttons(ORDER)
	expect(screen.focus_key == "new", "Initial selection")
	await capture("moonrise")
	if OS.get_cmdline_user_args().has("--capture"):
		await _record()
	await _motion()
	await _press(KEY_UP)
	expect(screen.focus_key == "quit", "Wrap up")
	await _press(KEY_DOWN)
	expect(screen.focus_key == "new", "Wrap down")
	await _press(KEY_TAB)
	expect(screen.focus_key == "tutorial", "Tab order")
	var motion := InputEventMouseMotion.new()
	motion.position = screen.targets.collection.get_center()
	motion.global_position = motion.position
	motion.relative = Vector2(5, 3)
	root.push_input(motion, true)
	await process_frame
	expect(screen.focus_key == "collection", "Mouse and keyboard agree")
	await capture("highlight")
	await _press(KEY_ENTER)
	expect(screen.modal == "collection", "Enter opens hovered guide")
	await _press(KEY_ESCAPE)
	await _press(KEY_J)
	expect(screen.modal == "collection", "J opens guide")
	await tap("back")
	expect(_saves().is_empty(), "Browsing writes no campaign or Lodge")
	var file := Camp.new()
	expect(file.save(file.new_run(), true), "Create Long Watch only in QA profile")
	var saved := _saves()
	change_scene_to_file(TITLE)
	await _scene(TITLE)
	_buttons(["continue"] + ORDER)
	expect(screen.focus_key == "continue", "Returning selection")
	await capture("moonrise_return")
	await _press(KEY_SPACE)
	expect(screen.modal == "continue" and screen.campaign == 1, "Choose readable slot")
	await _press(KEY_ESCAPE)
	expect(_saves() == saved, "Browsing preserves saved bytes")
	print("Moonrise / ", DisplayServer.window_get_size(), " / failures = ", failures)
	if failures:
		quit(1)
		return
	await tap("quit")
	push_error("Quit should close this window")
	quit(1)
