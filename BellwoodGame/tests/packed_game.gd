extends SceneTree
## Run as an external script beside a real PCK. No dependency on project test files.
var screen: Control
var failures := 0
var checks := 0


func _initialize() -> void:
	var home := OS.get_environment("BELLWOOD_TEST_HOME")
	if not home.contains("/Bellwood-QA-") or not OS.get_user_data_dir().begins_with(home + "/"):
		push_error("Use a disposable home for the pack test")
		quit(2)
		return
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _scene(file: String) -> void:
	for i in 90:
		await process_frame
		if current_scene and current_scene.scene_file_path == "res://" + file + ".tscn":
			screen = current_scene
			await RenderingServer.frame_post_draw
			return
	_check(false, "Scene " + file)
	quit(1)


func _click(key: String) -> void:
	if not screen.targets.has(key):
		_check(false, "Missing " + key)
		quit(1)
		await process_frame
		return
	var point: Vector2 = screen.targets[key].get_center()
	_check(screen.hit(point) == key, "Covered " + key)
	for down in [true, false]:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.pressed = down
		button.position = point
		root.push_input(button, true)
	await process_frame
	await process_frame


func _capture(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.save_png("user://packed_" + tag + ".png") == OK, tag)


func _run() -> void:
	_check(ProjectSettings.get_setting("application/config/name") == "Bellwood Watch", "Identity")
	_check(not ResourceLoader.exists("res://tests/entry_window.gd"), "No QA scripts")
	var manifest := FileAccess.open(OS.get_environment("BELLWOOD_MANIFEST"), FileAccess.READ)
	if not manifest:
		quit(2)
		return
	for file in manifest.get_as_text().split("\n", false):
		if file != "project.godot":
			_check(ResourceLoader.load("res://" + file) != null, "Packed " + file)
	change_scene_to_file("res://title.tscn")
	await _scene("title")
	var resume := OS.get_cmdline_user_args().has("resume")
	if resume:
		await _resume()
	else:
		await _fresh()
	print("Pack ", "resume" if resume else "first", " / ", checks, " checks / failures = ", failures)
	if failures or not screen.targets.has("quit"):
		quit(1)
		return
	await _click("quit")
	_check(false, "Title quit did not exit")
	quit(1)


func _fresh() -> void:
	_check(not screen.targets.has("continue"), "Fresh profile")
	await _capture("title")
	await _click("collection")
	await _click("category1")
	await _click("back")
	await _click("tutorial")
	await _scene("tutorial")
	await _click("meet")
	await _click("exit")
	await _scene("title")
	await _click("new")
	await _click("level0")
	await _click("go")
	await _scene("main")
	_check(screen.team.units.size() == 1, "Solo Ward")
	await _click("pull")
	for i in 80:
		await process_frame
		if screen.spin_left <= 0:
			break
	await RenderingServer.frame_post_draw
	_check(screen.team.grid.size() == 9 and screen.team.supplies == 3, "Paid reel")
	await _capture("field")
	await _click("shop")
	_check(screen.team.market.offers.size() == 5, "Offers")
	await _click("field")
	await _click("main")
	await _click("speed")
	for i in 1200:
		await process_frame
		if screen.modal == "report":
			break
		if screen.team.battle.paused and screen.modal.is_empty():
			await _click("main")
	_check(screen.modal == "report" and screen.team.battle.outcome == 1, "Classic win")
	await _capture("win")
	await _click("accept")
	_check(screen.team.wave == 2, "Next wave")
	await _click("home")
	await _click("title")
	await _scene("title")


func _resume() -> void:
	await _click("continue")
	await _click("go")
	await _scene("main")
	_check(screen.team.wave == 2 and screen.team.difficulty == 0, "Relaunch Classic")
	await _click("home")
	await _click("long_watch")
	await _scene("long_watch")
	await _click("main")
	await _click("main")
	_check(screen.modal == "pause", "Long Watch pause")
	await _click("title")
	await _scene("title")
	await _click("continue")
	await _click("slot1")
	await _capture("saves")
	await _click("go")
	await _scene("long_watch")
	_check(screen.team.battle.paused, "Long Watch resumes paused")
	await _click("home")
	await _click("title")
	await _scene("title")
