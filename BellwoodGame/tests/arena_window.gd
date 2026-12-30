extends SceneTree
## Windowed integration test. Inject viewport input into the actual main scene.
## Optional screenshots go only to the isolated QA profile.

const Duo := preload("res://tests/formation_fixture.gd")
var screen: Control
var failures := 0
var _blurred_id := 0
var _blurred_tick := -1


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		push_error("Use a dedicated Bellwood-QA- profile")
		quit(1)
		return
	Engine.set_meta("test_checkpoint", "user://window-%d.bin" % Time.get_ticks_usec())
	root.focus_exited.connect(_record_blur)
	run.call_deferred()


func _record_blur() -> void:
	if not is_instance_valid(screen) or not ("team" in screen):
		return
	var battle = screen.team.battle
	if battle and not battle.paused and battle.outcome == battle.PLAYING:
		_blurred_id = battle.get_instance_id()
		_blurred_tick = battle.tick
		print("Focus lost on wave ", screen.team.wave, " at tick ", battle.tick)


func expect(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)


func capture(title: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	if OS.get_user_data_dir().contains("Bellwood-QA-"):
		var result := root.get_texture().get_image().save_png("user://" + title + ".png")
		expect(result == OK, "Write frame " + title)
	print(title, " wave ", screen.team.wave, " / ", screen.modal, " / ", screen.team.notice)


func mouse(point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.global_position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(event, true)


func click(point: Vector2) -> void:
	mouse(point, true)
	mouse(point, false)
	await process_frame
	await process_frame


func tap(key: String) -> void:
	if not screen.targets.has(key):
		expect(false, "Missing button " + key)
		return
	await click(screen.targets[key].get_center())


func drag(source: Vector2, dest: Vector2) -> void:
	mouse(source, true)
	for i in range(1, 9):
		var event := InputEventMouseMotion.new()
		event.position = source.lerp(dest, i / 8.0)
		event.global_position = event.position
		event.relative = (dest - source) / 8
		event.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(event, true)
		await process_frame
	mouse(dest, false)
	await process_frame
	await process_frame


func wait_report() -> void:
	for i in 1700:
		if screen.modal == "report":
			return
		var battle = screen.team.battle
		if battle.paused:
			# Only resume an observed focus exit on this exact fight and frame.
			if battle.get_instance_id() != _blurred_id or battle.tick != _blurred_tick or (
					screen.modal != ""):
				expect(false, "Unexpected pause without matching focus exit")
				quit(1)
				return
			_blurred_id = 0
			for frame in 8:
				await process_frame
			expect(battle.paused and battle.tick == _blurred_tick, "Focus freezes simulation")
			print("Verified focus pause at tick ", battle.tick, " / tapping Resume")
			await tap("main")
			expect(not battle.paused, "Controller resumed after focus loss")
		await process_frame
	expect(false, "Wave did not reach report")


func spin() -> void:
	var cash: int = screen.team.supplies
	var cost := 0 if screen.team.discount else 1
	await tap("pull")
	expect(screen.spin_left > 0, "Reels start")
	await click(Vector2(93, 242))
	expect(screen.team.supplies == cash - cost, "Debounce second pull")
	for frame in 65:
		if screen.spin_left <= 0:
			break
		await process_frame
	await process_frame
	await process_frame
	expect(screen.spin_left == 0, "Reels finish")


func deploy(pos: Vector2) -> void:
	await tap("reserve")
	await click(pos)


func run() -> void:
	print("Profile ", OS.get_user_data_dir())
	change_scene_to_file("res://main.tscn")
	await scene_changed
	screen = current_scene
	# These scenarios require a Bow and a Ward. solo_test covers the true new-run roster.
	screen.team = Duo.ward_and_bow(1261)
	await capture("start")
	await tap("cores")
	expect(not screen.targets.has("accept"), "First socket locked")
	await tap("back")
	await spin()
	await capture("miss")
	expect(screen.team.reserve.is_empty() and screen.team.supplies == 3, "No match")
	await tap("nudge0")
	expect(screen.team.nudged and screen.team.supplies == 3, "Free column nudge")
	expect(screen.team.reserve == [5], "Nudge awards the bottom row")
	await capture("nudged")
	await tap("undo")
	expect(screen.team.can_shift and not screen.team.nudged, "Undo nudge")
	await spin()
	await capture("match")
	expect(screen.team.reserve == [5, 0] and screen.team.supplies == 2, "Two lines one cost")
	await tap("newer")
	expect(screen.offer == 0, "Inspect second reward")
	await tap("older")
	expect(screen.offer == 5, "Inspect first reward")
	var bow := Vector2(295, 228)
	var ward := Vector2(435, 189)
	var helper := Vector2(358, 183)
	await drag(Vector2(398, 204), ward)
	expect(screen.team.get_unit(1).pos == ward, "Drag Ward to exact XY")
	await drag(Vector2(90, 323), helper)
	expect(screen.team.units.size() == 3 and screen.team.reserve == [0], "Drag earned Bell")
	await capture("positioned")
	await drag(helper, bow)
	expect(screen.modal == "combine", "Open absorption")
	await tap("pick0")
	await capture("absorb")
	await tap("accept")
	expect(screen.team.get_unit(2).seal == 5, "Drumroll inherited")
	await click(bow)
	await capture("inherited")
	await tap("undo")
	await tap("undo")
	expect(screen.team.reserve == [5, 0], "Undo restores reserve")
	await tap("newer")
	await click(helper)
	await drag(helper, bow)
	await tap("pick2")
	await capture("promote")
	await tap("accept")
	expect(screen.modal == "traits", "Promotion needs a trait")
	await tap("accept")
	expect(screen.team.get_unit(2).form == 3, "Focus promoted")
	await tap("main")
	await tap("speed")
	for i in 94:
		await process_frame
	await capture("battle")
	await tap("main")
	expect(screen.team.battle.paused and screen.modal == "pause", "Pause")
	await tap("back")
	await tap("stats")
	await capture("stats")
	await tap("back")
	await tap("main")
	root.focus_exited.emit()
	var frozen: int = screen.team.battle.tick
	for i in 8:
		await process_frame
	expect(screen.team.battle.paused and screen.team.battle.tick == frozen, "Focus auto-pause")
	await tap("main")
	await wait_report()
	await capture("victory")
	expect(screen.team.battle.outcome == 1, "Clear wave")
	await tap("accept")
	await capture("advance")
	expect(screen.team.wave == 2 and screen.team.supplies == 4, "Advance")
	expect(screen.team.reserve == [5], "Unplaced Bell carries across battle")
	await deploy(helper)
	for pos in [ward, bow]:
		await click(pos)
		await tap("retire")
		await tap("accept")
	await tap("main")
	await tap("speed")
	await wait_report()
	await capture("defeat")
	expect(screen.team.battle.outcome == 2, "Army wipe")
	await _retry_until_last_heart()
	screen.team = Duo.ward_and_bow(21744)
	screen.team.market = preload("res://arena/market.gd").new(1078)
	await tap("fate")
	await capture("fate")
	await tap("track0")
	expect(screen.team.fate.pick == 0, "Track Flint")
	for i in 4:
		if i == 2:
			await tap("cores")
			await tap("filter2")
			await tap("sigil43")
			await capture("cores")
			await tap("accept")
			expect(screen.team.sockets == [43, -1], "Socket First Light")
		if i < 3:
			await spin()
			await deploy([Vector2(348, 181), Vector2(286, 168), Vector2(249, 242)][i])
		if i == 3:
			await capture("capacity")
			expect(not screen.targets.has("pull") and screen.team.units.size() == 5, "Full")
		await tap("main")
		await tap("speed")
		if i == 3:
			for frame in 90:
				await process_frame
			await capture("boss")
		await wait_report()
		expect(screen.team.battle.outcome == 1, "Chapter wave %d" % (i + 1))
		if i == 2:
			expect(screen.team.battle.cores.fired.has(43), "Opening hit triggered")
		await tap("accept")
	await capture("chapter")
	expect(screen.team.fate.awards.has(0), "Flint awarded")
	expect(screen.team.wave == 5 and screen.team.capacity() == 6, "Boss progression")
	await tap("item6")
	await capture("shop")
	expect(screen.item == 6, "Active offer shortcut")
	await tap("stock6")
	await tap("trade_buy")
	await tap("trade_equip")
	expect(screen.team.owner(6) == 1, "Stone File equipped after first boss")
	await tap("stock4")
	await tap("next_unit")
	await tap("trade_buy")
	await tap("trade_equip")
	expect(screen.team.owner(4) == 2 and screen.team.marks == 11, "Field Notes for Bow")
	await tap("trade_upgrade")
	expect(screen.team.level(4) == 2 and screen.team.marks == 9, "Field Notes upgrade")
	await tap("field")
	expect(screen.modal == "", "Back to field")
	await finish_campaign()
	await gift_and_replay()
	print("Window test failures = ", failures)
	quit(0 if failures == 0 else 1)


func _retry_until_last_heart() -> void:
	# The lone Bell cannot clear wave 2. A normal loss spends one heart on regroup.
	var party: Array = screen.team.units.duplicate(true)
	var marks: int = screen.team.marks
	var supplies: int = screen.team.supplies
	for remaining in [4, 3, 2, 1]:
		expect(screen.team.can_recover() and screen.team.hearts == remaining + 1, "Retry offered")
		await tap("accept")
		expect(screen.team.wave == 2 and screen.team.battle == null and (
			screen.team.hearts == remaining), "Regroup on same wave")
		expect(screen.team.units == party and screen.team.marks == marks and (
			screen.team.supplies == supplies), "Keep plan without awarding loot")
		await tap("main")
		await tap("speed")
		await wait_report()
		expect(screen.team.battle.outcome == 2, "Lone Bell defeated on retry")
	expect(not screen.team.can_recover(), "Final heart ends run")
	await capture("last_heart")
	await tap("accept")
	expect(screen.team.wave == 1 and screen.team.units.size() == 1 and (
		screen.team.hearts == 5 and screen.team.units[0].role == 2), "Fresh Ward and five hearts")


func finish_campaign() -> void:
	for number in range(5, 13):
		if number == 5:
			var initial: int = screen.team.supplies
			for roll in 3:
				await spin()
				if roll == 0:
					await capture("discount")
			expect(screen.team.supplies == initial - 2, "Miss grants one free pull")
			expect(screen.team.reserve == [1, 2, 0], "Three lines for last slot")
			await deploy(Vector2(405, 160))
			await capture("overflow")
		if number == 7:
			await tap("cores")
			await tap("filter2")
			await tap("sigil36")
			expect(not screen.targets.has("accept"), "Same family blocked")
			await tap("filter6")
			await tap("sigil34")
			await tap("try0")
			await capture("crown")
			await tap("accept")
			expect(screen.team.sockets == [43, 34], "Socket Crown Toll")
		if number == 9:
			expect(screen.team.reserve == [2, 0], "Reserve persisted after boss")
			expect(screen.team.owner(4) == 2 and screen.team.owner(6) == 1, "Gear persisted")
			await deploy(Vector2(404, 249))
		if number == 11:
			await tap("socket0")
			await tap("filter0")
			await tap("sigil0")
			await tap("accept")
			expect(screen.team.sockets == [0, 34] and screen.team.replaced, "Free swap")
			await capture("swapped")
		await tap("main")
		await tap("speed")
		if number >= 7:
			await tap("ring0")
			expect(screen.team.battle.cores.group == 0, "Ring west")
			if number == 7:
				for frame in 48:
					await process_frame
				await capture("ring")
		if number in [8, 12]:
			for i in 114:
				await process_frame
			await capture("witch" if number == 8 else "hart")
		await wait_report()
		if number >= 7:
			expect(screen.team.battle.cores.fired.has(34), "Crown Toll in combat")
		if screen.team.battle.outcome != 1:
			await capture("failed_campaign")
			expect(false, "Failed on wave %d" % number)
			return
		if number == 12:
			expect(screen.team.battle.allies[1].wears(4), "Gear active in final encounter")
			expect(screen.team.battle.allies[1].amount(4) == 14, "Upgrade in final wave")
			await capture("complete")
		await tap("accept")
	expect(screen.team.wave == 1 and screen.team.battle == null, "Restart after final boss")
	expect(screen.team.sockets == [-1, -1], "Reset cores")
	expect(screen.team.owner(4) == -1 and screen.team.marks == 3, "New stock and funds")


func gift_and_replay() -> void:
	screen.team = Duo.ward_and_bow(21744)
	await tap("fate")
	await tap("track8")
	await spin()
	await deploy(Vector2(348, 181))
	await tap("main")
	for i in 20:
		await process_frame
	await tap("ring1")
	await tap("main")
	var tick: int = screen.team.battle.tick
	var ring: int = screen.team.battle.cores.start
	expect(ring > 0 and screen.team.battle.paused, "Early wave bell and pause")
	await capture("early_ring")
	reload_current_scene()
	await scene_changed
	screen = current_scene
	await capture("restored_ring")
	expect(screen.team.battle.paused and screen.team.battle.tick == tick, "Paused replay")
	expect(screen.team.battle.cores.start == ring and screen.team.battle.cores.group == 1,
		"Ring event replayed")
	await tap("main")
	await tap("speed")
	await wait_report()
	await tap("accept")
	await tap("claim")
	await capture("gift")
	await tap("gift0")
	expect(screen.team.owner(0) == 0 and screen.team.fate.pending.is_empty(), "Free item")
	await tap("undo")
	expect(screen.team.owner(0) == -1 and screen.team.fate.pending == [8], "Undo claim")
