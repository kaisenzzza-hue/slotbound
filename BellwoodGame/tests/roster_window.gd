extends "res://tests/arena_window.gd"
## Seeded two-ally fixture for imprint replacement and branch tests.
const Team := preload("res://arena/company.gd")
const FIRST := Vector2(346, 160)
const SECOND := Vector2(265, 160)
const THIRD := Vector2(253, 258)


func _seed() -> int:
	for n in 30000:
		var t := Duo.ward_and_bow(n)
		t.pull()
		if t.reserve != [5]:
			continue
		t.place(5, Vector2(360, 258))
		t.wave = 2
		t.select_grade(1)
		t.pull()
		if t.reserve == [6, 6, 6, 6]:
			return n
	return -1


func _catalog() -> void:
	await tap("grades")
	var inspected := 0
	for grade in 8:
		await tap("grade%d" % grade)
		var first: int = [0, 6, 12, 18, 24, 31, 37, 30][grade]
		for family in range(first, first + (1 if grade == 7 else 6)):
			await tap("family%d" % family)
			for form in 5:
				await tap("form%d" % form)
				expect(screen.branch_class == family and screen.branch_form == form, "Catalog page")
				inspected += 1
			await tap("source")
			expect(screen.modal == "source", "Imprint source")
			await tap("back")
		if grade == 6:
			await capture("secret")
		if grade == 7:
			await capture("moth")
		expect(not screen.targets.has("accept"), "Wave 1 grade lock")
	await tap("back")
	print("Browsed ", inspected, " profiles")


func _join(point: Vector2, dest: Vector2, n: int) -> void:
	await drag(point, dest)
	await tap("pick%d" % n)
	await tap("accept")
	if n != 0:
		expect(screen.modal == "traits", "Promotion needs a trait")
		await tap("accept")
		await tap("close_unit")


func run() -> void:
	print("Profile ", OS.get_user_data_dir())
	var seed_id := _seed()
	print("Window seed ", seed_id)
	if seed_id < 0:
		expect(false, "No matching fixture")
		quit(1)
		return
	change_scene_to_file("res://main.tscn")
	await scene_changed
	screen = current_scene
	screen.team = Duo.ward_and_bow(seed_id)
	await capture("roster_start")
	await _catalog()
	if failures:
		quit(1)
		return
	await spin()
	var helper := Vector2(360, 258)
	await deploy(helper)
	await tap("main")
	await tap("speed")
	await wait_report()
	await tap("accept")
	await tap("grades")
	await tap("grade1")
	await tap("form2")
	await capture("advanced")
	await tap("accept")
	await spin()
	expect(screen.team.reserve == [6, 6, 6, 6], "Random Advanced Bow rewards")
	await capture("family_reel")
	await deploy(FIRST)
	await _join(helper, FIRST, 0)
	await deploy(SECOND)
	await drag(SECOND, FIRST)
	await tap("pick1")
	await capture("family_promotion")
	await tap("accept")
	expect(screen.modal == "traits", "First branch trait")
	await tap("accept")
	await tap("close_unit")
	await deploy(SECOND)
	await deploy(THIRD)
	await _join(THIRD, SECOND, 2)
	await _join(SECOND, FIRST, 1)
	var u: Dictionary = screen.team.get_unit(4)
	expect(u.grade == 1 and u.form == 2 and u.rank == 3, "Receiver mastery")
	await _join(Vector2(295, 228), FIRST, 0)
	await click(FIRST)
	await capture("mastery")
	await tap("marks")
	await tap("seal5")
	await capture("multi_imprint")
	await tap("back")
	await tap("close_unit")
	await _join(Vector2(398, 204), FIRST, 0)
	expect(screen.modal == "replace", "Replace one of two seals")
	await tap("seal0")
	await capture("replace")
	await tap("replace_seal")
	await tap("accept")
	expect(u.seals == {5: 1, 2: 1}, "Only selected imprint replaced")
	await tap("undo")
	expect(screen.team.get_unit(4).seals == {5: 1, 0: 1}, "Undo full replacement")
	await tap("main")
	await tap("speed")
	for i in 82:
		await process_frame
	await capture("family_battle")
	await tap("main")
	var tick: int = screen.team.battle.tick
	reload_current_scene()
	await scene_changed
	screen = current_scene
	await process_frame
	await process_frame
	expect(screen.team.battle.paused and screen.team.battle.tick == tick, "Resume exact battle")
	await tap("main")
	await wait_report()
	var ally = screen.team.battle.allies[1]
	expect(ally.family == 6 and ally.casts > 0 and ally.seals.size() == 2, "Live casts and seals")
	await capture("family_report")
	print("Window test failures = ", failures)
	quit(0 if failures == 0 else 1)
