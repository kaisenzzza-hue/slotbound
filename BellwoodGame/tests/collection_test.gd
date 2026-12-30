extends SceneTree
## Discovery is shared, idempotent, and independent of campaign checkpoints.
const Journal := preload("res://arena/journal.gd")
const Team := preload("res://arena/company.gd")
const Long := preload("res://arena/long_watch.gd")
const Index := preload("res://arena/field_index.gd")
const Lodge := preload("res://arena/lodge.gd")
const Duo := preload("res://tests/formation_fixture.gd")
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	var base := "user://journal-%d" % Time.get_ticks_usec()
	var hall := Lodge.new(base + ".hall")
	var records := Journal.new(base)
	_empty(Index.new(records, hall))
	check(not FileAccess.file_exists(base), "Browsing alone never writes")
	_records(records)
	_search(Index.new(Journal.new(base), hall))
	_recovery(base)
	_complete(Journal.new(base + ".full"), hall)
	print("Field guide / 480 records / 50 honors / filters and recovery / failures = ", failures)
	quit(1 if failures else 0)


func _empty(book: Index) -> void:
	var counts := [215, 77, 63, 48, 15, 31, 31, 50]
	for category in 8:
		book.open(category)
		check(book.rows.size() == counts[category] and not book.unlocked, "Initial pages")
		var total := 0
		for page in book.pages():
			book.turn(page)
			check(book.selected == 12 * page, "Page selection")
			total += mini(12, book.found.size() - 12 * page)
		check(total == counts[category], "Reach final page")
		for row in book.rows:
			check(not row.name.is_empty() and not row.known, "Missing silhouette")
			if category == 0:
				var family := floori(row.id / 5.0)
				var form: int = row.id % 5
				check(row.data == Team.Rules.Roster.FAMILIES[family][form], "Roster definition")
				book.inspect(row.id)
				check(book.requirement().length() <= 48, "Branch text " + book.requirement())
				book.branch(4)
				check(book.selected == family * 5 + 4, "Branch B")
				book.branch(2)
				check(book.selected == family * 5 + 2, "Branch A")
			elif category == 1:
				check(row.data == Team.Book.profile(row.id), "Enemy definition")
			elif category == 2:
				check(row.data.levels.size() == Team.Kit.maximum(row.id), "Item levels")
			elif category == 3:
				check(not Team.Cores.FIELD[row.id].is_empty(), "Core definition")
			elif category == 4:
				check(not Team.Fate.TASK[row.id].is_empty(), "Stone definition")
				var start := Index.stone_start(row.id)
				var t := Team.new(93)
				t.wave = start
				check(t.track(row.id) and start <= row.data.due, "Correct tracking chapter")
			elif category == 5:
				check(row.data.levels.size() == 5, "Imprint levels")
			elif category == 6:
				check(row.data.values.size() in [1, 5], "Trait variants")
		book.cycle("found")
		check(book.found.is_empty() and book.selected == -1, "No search matches")
		book.cycle("found")
		check(book.found.size() == total, "Missing filter")


func _records(records: Journal) -> void:
	var t := Duo.ward_and_bow(68)
	records.observe(t)
	check(records.count() == 2, "Classic companions")
	t._deploy(2, t._free_spot())
	t.combine(3, 1, 1)
	t.combine(2, 1, Team.ABSORB)
	records.observe(t)
	check(records.count() == 5, "New form, imprint, trait")
	t.undo()
	t.undo()
	records.observe(t)
	check(records.count() == 5, "Undo keeps discoveries")
	t.wave = 5
	check(t.choose_core(0, 0) and t.track(3), "Prepare")
	t.levels[0] = 2
	t.pouch.append(0)
	t.start()
	records.observe(t)
	check(records.seen[2][0] == 2 and records.seen[3].has(0) and not records.seen[4],
		"Owned level, active core, unearned stone")
	t.battle._summon(8, Vector2(500, 210))
	t.battle.enemies.clear()
	records.observe(t)
	check(records.seen[1].has(8), "Captured even after removal")
	t.battle.slow_kills = 6
	t.battle.outcome = Team.Battle.WIN
	t.advance()
	records.observe(t)
	check(records.seen[4].has(3), "Earned stone")
	var campaign := Long.new(45)
	campaign.lessons = 1
	check(campaign.study(1, 3), "Study")
	campaign.start()
	campaign.battle._summon(76, Vector2(520, 200))
	var cross := Journal.new(records.path)
	cross.observe(campaign)
	check(cross.seen[1].has_all([8, 76]) and cross.seen[5].has_all([0, 3]), "Across campaigns")
	var sha := FileAccess.get_sha256(records.path)
	cross.observe(campaign, true)
	check(FileAccess.get_sha256(records.path) == sha, "Replay is idempotent")


func _search(book: Index) -> void:
	book.query = "WARD"
	book.filter()
	check(book.selected >= 0 and book.rows[book.selected].name.contains("WARD"), "Search")
	book.reset()
	book.group = "MOTH"
	book.grade = "SPECIAL"
	book.filter()
	check(book.found.size() == 5, "Special column")
	book.open(1)
	book.grade = "BOSS"
	book.filter()
	check(book.found.size() == 18, "All bosses")
	book.cycle("found")
	check(book.found.size() == 2, "Two observed bosses")
	book.open(2)
	check(book.variant == 1, "Best recorded item level")


func _write(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_var(data)
	file.close()


func _recovery(path: String) -> void:
	_write(path, {"format": 1, "seen": [{215: 1}, {}, {}, {}, {}, {}, {}], "largest": 0})
	var recovered := Journal.new(path)
	check(recovered.recovered and recovered.seen[1].has(8), "Previous generation")
	_write(path, {"format": 3})
	var blocked := Journal.new(path)
	var sha := FileAccess.get_sha256(path)
	blocked.observe(Team.new(4), true)
	check(blocked.blocked and sha == FileAccess.get_sha256(path), "Protect newer format")
	_write(path + ".bad", {"format": 1, "seen": [], "largest": 0})
	check(Journal.new(path + ".bad").blocked, "Protect invalid file")


func _complete(records: Journal, hall: Lodge) -> void:
	for category in 7:
		for id in Journal.LIMITS[category]:
			records._note(category, id)
	records.largest = 10
	records.observe(Team.new(5), true)
	hall.record(12, 12)
	hall.record(60, 60)
	var book := Index.new(Journal.new(records.path), hall)
	check(book.journal.count() == 480 and book.earned == 50, "Full archive after reload")
	var unique := {}
	for award in book.awards:
		unique[award.name] = true
		check(award.count == award.goal, "Earned goal")
	check(unique.size() == 50, "Distinct awards")
