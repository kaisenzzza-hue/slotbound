extends "res://tests/entry_window.gd"
## A fixed four-ally formation. Earn Twinseed in actual combat and manage both guests.
const Team := preload("res://arena/company.gd")


func run() -> void:
	if DisplayServer.get_name() == "headless" or not _saves().is_empty():
		push_error("Use a fresh QA window profile")
		quit(2)
		return
	change_scene_to_file(SHORT)
	await _scene(SHORT)
	var team: Team = screen.team
	expect(team.units.size() == 1 and team.units[0].role == 2, "One Ward")
	team._deploy(2, Vector2(420, 155))
	team._deploy(5, Vector2(362, 198))
	team._deploy(0, Vector2(295, 228))
	var formation := team.units.duplicate(true)
	await tap("fate")
	await tap("track7")
	expect(team.fate.pick == Team.Fate.Stone.TWINSEED, "Track Twinseed")
	await tap("main")
	await tap("speed")
	await wait_report()
	if screen.modal != "report" or team.battle.outcome != Team.Battle.WIN:
		push_error("Expected a real first-wave victory")
		quit(1)
		return
	await tap("accept")
	await capture("twins")
	for veteran in formation:
		veteran.xp = 1
	expect(team.units.slice(0, 4) == formation, "Only XP changes for the original four")
	for newcomer in team.units.slice(4):
		expect(newcomer.get("xp", 0) == 0, "New arrival starts at level one")
	if team.units.size() != 6 or team.field_limit() != 5:
		push_error("Expected six allies at command five")
		quit(1)
		return
	var arrived := team.snapshot()
	var dest := Vector2(358, 252)
	await drag(team.units[4].pos, dest)
	expect(team.units[4].pos == dest and team.arrivals == 0, "Drag guest")
	await drag(dest, team.units[0].pos)
	await tap("pick0")
	await tap("accept")
	expect(team.units.size() == 5 and team.units[0].seal == 0, "Transfer Bow imprint")
	await tap("undo")
	expect(team.units.size() == 6 and team.units[4].pos == dest, "Restore moved guest")
	await tap("undo")
	expect(team.snapshot() == arrived and not screen.save_error, "Undo to arrival state")
	await tap("home")
	await tap("title")
	await _scene(TITLE)
	change_scene_to_file(SHORT)
	await _scene(SHORT)
	expect(screen.team.snapshot() == arrived and screen.team.arrivals == 0, "Resume once")
	await capture("guests_resumed")
	await tap("main")
	expect(screen.team.battle and screen.team.battle.allies.size() == 6, "All six fight")
	await capture("guests_fighting")
	await tap("speed")
	await wait_report()
	await tap("accept")
	expect(screen.team.wave == 3 and screen.team.units.size() == 6, "No repeat Twinseed grant")
	await tap("cores")
	await tap("accept")
	expect(screen.targets.has("socket0") and screen.targets.has("socket1"), "Core strip")
	await capture("guests_cores")
	print("Arrival window / failures = ", failures)
	quit(1 if failures else 0)
