extends SceneTree
## Data, reachability, progression and a deterministic combat pass across all routes.
const Party := preload("res://tests/formation_fixture.gd")
const Team := preload("res://arena/company.gd")
const Save := preload("res://arena/run_file.gd")
const B := Team.Battle
const Map := preload("res://arena/encounters.gd")
var failed := 0
var seen := {}
var wins := 0
var elite := 0
var bosses := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		push_error(message)


func _initialize() -> void:
	_profiles()
	_regions()
	for kind in 77:
		check(seen.has(kind), "Missing " + B.Book.profile(kind).name)
	_restore()
	check(seen.size() == 77 and bosses == 18 and elite == 18, "Count arrivals and bosses")
	check(wins == 72, "All reference teams can win")
	print("Regional encounters ", wins, "/72, enemies ", seen.size(), "/77, bosses ", bosses,
		", elites ", elite, " / failures = ", failed)
	quit(1 if failed else 0)


func _profiles() -> void:
	var csv := FileAccess.open("res://tests/fixtures/preview_enemies.csv", FileAccess.READ)
	csv.get_csv_line()
	for id in 77:
		var fields := csv.get_csv_line()
		var f := B.Fighter.new(-1, id, Vector2(500, 204))
		var d := B.Book.profile(id)
		check(f.name == fields[1].to_upper() and f.max_hp == int(fields[4]), f.name)
		check(f.armor == int(fields[6]) and is_equal_approx(f.speed, float(fields[5]) * 36),
			"Defense and speed " + f.name)
		check(d.role == fields[2].to_upper() and f.boss == (fields[3] == "Boss"), f.name)
		check(d.skill == fields[18].to_upper() and f.skill_name == d.skill, f.name)
		check(f.hit > 0 and f.reach > 0 and f.interval > 0, "Attack " + f.name)
		check(Map.cell(id) == Rect2(int(fields[12]), int(fields[13]), 32, 32), "Sprite " + f.name)
		check(not Map.advice(id).is_empty() and not Map.rule(id).is_empty(), "Scout " + f.name)


func _regions() -> void:
	for region in 6:
		var starter := Team.new(51)
		starter.choose_region(region)
		starter.start()
		starter.battle.advance(91)
		check(starter.battle.outcome == B.WIN, "Solo opening in region %d" % region)
		for wave in range(1, 13):
			var plan := Map.schedule(region, wave)
			var count := 0
			var previous := -1
			for order in plan:
				var unit := B.Book.profile(order.kind)
				check(unit.region == region and wave in unit.waves, "Wrong wave " + unit.name)
				check(order.second >= previous, "Order")
				previous = order.second
				seen[order.kind] = true
				count += int(unit.boss)
				if order.get("elite", false):
					check(not unit.boss and wave in [6, 10, 11], "Elite placement")
					elite += 1
			check(count == int(wave % 4 == 0), "Chapter boss")
			bosses += count
			var team := CompanyForWave.make(wave)
			if region:
				check(team.choose_region(region), "Region selection")
			check(team.start() and not team.choose_region((region + 1) % 6), "Region lock")
			var b := team.battle
			check(b.arrivals == plan, "Scout corresponds to fight")
			if wave in [6, 10, 11]:
				var first := b.enemies[0]
				check(first.elite and first.max_hp == ceilf(1.35 * B.Book.profile(first.role).hp),
					"Elite HP")
				check(is_equal_approx(first.hit, 1.2 * Map.ATTACK[first.role][0]), "Elite hit")
			b.advance(91)
			for foe in b.enemies:
				check(foe.pos.is_finite() and foe.hp >= 0, "No corrupt actor")
			if b.outcome == B.WIN and b.pending() == 0 and b.tick < 2700:
				wins += 1
			else:
				check(false, "Region %d wave %d" % [region, wave])
			if region == 0 and wave == 5 and b.spawned > plan.size():
				seen[4] = true


func _restore() -> void:
	var t := Team.new(11)
	check(not t.choose_region(-1) and not t.choose_region(6), "Invalid region")
	check(t.choose_region(3), "Set region")
	t.undo()
	check(t.region == 0, "Undo region")
	var old := t.snapshot()
	old.erase("region")
	t.restore(old)
	check(t.region == -1 and Map.schedule(-1, 11) == B.Book.schedule(11), "Legacy tables")
	var file := Save.new("user://region-%d.bin" % Time.get_ticks_usec())
	old.region = 17
	check(not file._valid_plan(old), "Invalid saved region")
	t = CompanyForWave.make(12)
	t.choose_region(5)
	t.start()
	t.battle.advance(2)
	check(file.save(t, true), "Save regional fight")
	var copy := file.resume_run()
	check(copy.region == 5 and copy.battle != null, "Restore")
	if not copy.battle:
		return
	copy.battle.paused = false
	for team in [t, copy]:
		team.battle.advance(12)
	check(t.battle.tick == copy.battle.tick and t.battle.defeated == copy.battle.defeated,
		"Same checkpoint result")
	for i in t.units.size():
		check(t.battle.allies[i].hp == copy.battle.allies[i].hp, "Replayed ally HP")


class CompanyForWave:
	static func make(wave: int) -> Team:
		var t := Party.ward_and_bow(51)
		t.wave = wave
		t._deploy(5, Vector2(348, 181))
		t._deploy(3, Vector2(286, 168))
		t._deploy(4, Vector2(249, 242))
		if wave >= 5:
			t._deploy(1, Vector2(405, 160))
		if wave >= 9:
			t._deploy(2, Vector2(404, 249))
		for u in t.units:
			u.form = 0 if wave <= 3 else 1 if wave < 9 else 2
			u.rank = u.form + 1
		return t
