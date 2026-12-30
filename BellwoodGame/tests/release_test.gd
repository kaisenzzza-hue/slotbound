extends SceneTree
## Simulated interruptions, incompatible saves, and bad UI indices in disposable slots.
const Classic := preload("res://arena/run_file.gd")
const Long := preload("res://arena/long_file.gd")
var checks := 0
var failures := 0


func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(reason)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	var base := "user://release-%d" % Time.get_ticks_usec()
	for slot in [Classic.new(base + "-classic"), Long.new(base + "-long")]:
		_recovery(slot)
		_formats(slot)
		_inventory(slot)
	_reels(Classic.new(base + "-reel"))
	print("Release safety / ", checks, " checks / failures = ", failures)
	quit(1 if failures else 0)


func _write(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_var(data)
	file.close()


func _recovery(slot: Classic) -> void:
	var run := slot.new_run()
	var previous := slot.path + ".prev"
	check(slot.save(run, true), "Create plan")
	var first := FileAccess.get_sha256(slot.path)
	run.marks += 1
	check(slot.save(run, true), "Save next plan")
	check(slot.save(run, true) and FileAccess.get_sha256(previous) == first,
		"Repeat flush must keep the distinct recovery point")
	var record := slot._read(slot.path)
	record.plan.market.offers[0] = record.plan.market.offers[1]
	_write(slot.path, record)
	check(slot.preview().get("marks") == run.marks - 1, "Preview uses prior valid stock")
	var copy := slot.resume_run()
	check(copy.marks == run.marks - 1 and not slot.blocked, "Rescue previous generation")
	check(slot.save(copy, true) and slot._read(slot.path).plan == copy.snapshot(), "Repair primary")
	var damaged := slot._read(slot.path)
	var invalid: Dictionary = damaged.plan.duplicate(true)
	invalid.marks = -1
	damaged.undo = [invalid]
	_write(slot.path, damaged)
	check(not slot.resume_run().can_undo(), "Discard invalid undo snapshot")


func _formats(slot: Classic) -> void:
	var newer := slot._read(slot.path)
	newer.combat_version = Classic.Team.Battle.Balance.CURRENT + 1
	_write(slot.path, newer)
	check(slot.preview().get("newer", false), "Protect newer battle rules")
	var future := {"format": Classic.FORMAT + 1, "payload": "preserve"}
	_write(slot.path, future)
	var sha := FileAccess.get_sha256(slot.path)
	check(slot.preview().get("blocked", false), "Future primary beats older fallback")
	var run := slot.resume_run()
	check(slot.blocked and not slot.save(run, true), "No forced downgrade")
	check(FileAccess.get_sha256(slot.path) == sha, "Preserve future bytes")
	_write(slot.path + ".prev", future)
	FileAccess.open(slot.path, FileAccess.WRITE).store_8(0)
	check(slot.preview().get("blocked", false), "Future fallback protected")
	check(FileAccess.get_sha256(slot.path + ".prev") == sha, "Keep future fallback intact")


func _inventory(slot: Classic) -> void:
	var plan := slot.new_run().snapshot()
	plan.market.offers[0] = plan.market.offers[1]
	check(not slot._valid_plan(plan), "Five different offers")
	plan = slot.new_run().snapshot()
	plan.marks = -1
	check(not slot._valid_plan(plan), "No negative marks")
	plan = slot.new_run().snapshot()
	plan.units[0].pos = Vector2(10000, 2)
	check(not slot._valid_plan(plan), "No off-field spawns")


func _reels(slot: Classic) -> void:
	var run := slot.new_run()
	run.grid.assign([0, 0, 0, 1, 1, 1, 2, 2, 2])
	run.lines.assign([0, 1, 2])
	check(slot._valid_plan(run.snapshot()), "Three simultaneous matches")
	for bad in [[-1], [8], [0, 0], ["1"], [3], [0, 1]]:
		var plan := run.snapshot()
		plan.lines = bad
		check(not slot._valid_plan(plan), "Invalid line list " + str(bad))
	var record := {"format": 1, "plan": run.snapshot(), "tick": -1, "speed": 1, "undo": []}
	check(slot.save(run, true) and slot.save(run, true), "Seed fallback")
	record.plan.lines = [999]
	_write(slot.path, record)
	check(slot.resume_run().lines == run.lines, "Reject out-of-bounds line before rendering")
	var invalid := run.snapshot()
	invalid.supplies = -1
	check(not slot._valid_plan(invalid), "No negative supplies")
