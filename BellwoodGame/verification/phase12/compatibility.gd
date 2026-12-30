extends SceneTree
## External two-process probe. Run only under a temporary home with an empty profile.
var failures := 0


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)


func _initialize() -> void:
	var home := OS.get_environment("BELLWOOD_TEST_HOME")
	if not home.contains("/Bellwood-QA-") or not OS.get_user_data_dir().begins_with(home + "/"):
		quit(2)
		return
	var create := OS.get_cmdline_user_args().has("create")
	var short = load("res://arena/run_file.gd").new()
	var long_run = load("res://arena/long_file.gd").new()
	var hall = load("res://arena/lodge.gd").new()
	var book = load("res://arena/journal.gd").new()
	if create:
		for slot in [short, long_run, hall, book]:
			if FileAccess.file_exists(slot.path) or FileAccess.file_exists(slot.path + ".prev"):
				quit(2)
				return
		hall.record(12, 6)
		hall.record(60, 9)
		check(hall.select(hall.ITEMS[0]), "Heirloom selected")
		var field = short.new_run(hall, 0)
		check(field.pull(), "Old reel")
		book.observe(field, true)
		check(short.save(field, true), "Write classic")
		var campaign = long_run.new_run(hall, 2)
		check(campaign.start(), "Start old battle")
		campaign.battle.advance(1.0)
		campaign.battle.speed = 2
		book.observe(campaign, true)
		check(long_run.save(campaign, true), "Write story")
	else:
		check(hall.total() == 15 and hall.chosen == hall.ITEMS[0], "Lodge")
		check(book.count() >= 3 and not book.blocked, "Journal")
		var field = short.resume_run(hall)
		var original = field.snapshot()
		check(field.grid.size() == 9 and field.can_undo() and field.difficulty == 0, "Plan")
		check(field.level(hall.chosen) == 2 and field.owner(hall.chosen) == 1, "Gear")
		field.undo()
		check(field.pull() and field.snapshot() == original, "Replay next pull")
		var campaign = long_run.resume_run(hall)
		var fight = campaign.battle
		check(fight != null and campaign.difficulty == 2, "Veteran fight")
		if fight:
			check(fight.paused and fight.tick == 30 and fight.speed == 2, "Exact resume")
			fight.paused = false
			fight.advance(91)
			check(fight.outcome == fight.WIN and campaign.advance(), "Finish old battle")
			check(long_run.save(campaign, true) and long_run.preview().wave == 2, "Write v1")
		check(short.save(field, true) and short.resume_run().snapshot() == original, "Classic v1")
	print("Cross-build ", "create" if create else "load", " / failures = ", failures)
	quit(1 if failures else 0)
