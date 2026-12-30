extends SceneTree
## Standalone checks for the wave timeline and planning transitions.

const Book := preload("res://game/wave_book.gd")
const Marcher := preload("res://game/marcher.gd")
const Wave := preload("res://game/wave.gd")
const Formation := preload("res://game/formation.gd")
const Plan := preload("res://ui/plan.gd")
const TOTALS := [6, 7, 6, 5, 8, 7, 8, 6, 8, 11, 11, 8]

var _failures := 0


func _initialize() -> void:
	_schedule()
	_clock()
	_routes()
	_specials()
	_breach()
	_campaign()
	_input()
	if _failures == 0:
		print("Wave checks passed.")
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, reason: String) -> void:
	if not condition:
		_failures += 1
		push_error(reason)


func _wave(number: int) -> Wave:
	var snapshot := Formation.new().deployment()
	snapshot.wave = number
	return Wave.new(snapshot)


func _schedule() -> void:
	_check(Book.LAST == Book.WAVES.size() and Book.LAST == 12, "Campaign length")
	for number in range(1, Book.LAST + 1):
		var queue := Book.schedule(number)
		_check(queue.size() == TOTALS[number - 1], "Wave %d count" % number)
		for lane in 3:
			_check(queue[lane].second == 0 and queue[lane].road == lane, "Opening order")
		for i in range(1, queue.size()):
			_check(queue[i].second >= queue[i - 1].second, "Chronological order")
	_check(Book.groups(5, 1)[1].second == 3, "Three seconds after the first Ironcap")
	_check(Book.groups(7, 0)[1].second == 6, "Four runners, then the gap")
	_check(Book.groups(11, 2)[1].second == 6, "Second pack follows last runner")


func _clock() -> void:
	var wave := _wave(1)
	_check(wave.spawned == 3 and wave.pending() == 3, "Initial spawns are immediate")
	wave.advance(0.5)
	wave.toggle_pause()
	wave.advance(12.0)
	_check(wave.tick == 30 and wave.spawned == 3, "Pause freezes the timeline")
	_check(not wave.ring(0) and not wave.report_hp(1, 0), "Pause blocks changes")
	wave.toggle_speed()
	wave.toggle_pause()
	wave.advance(0.25)
	_check(wave.tick == 60 and wave.spawned == 6, "2x and second arrivals")
	_check(is_equal_approx(wave.enemies[0].tile, 1.0), "First group age")
	_check(wave.enemies[3].tile == 0.0, "No movement before spawning")
	wave.advance(5.5)
	_check(wave.hearts == 7 and wave.escaped == 3, "Gate at twelve seconds")
	wave.advance(0.5)
	_check(wave.hearts == 4 and wave.state == Wave.State.CLEARED, "Survive six escapes")
	var other := _wave(1)
	other.advance(50.0)
	_check(other.tick == wave.tick and other.hearts == wave.hearts, "Stop at the last gate")
	var gap := _wave(11)
	for i in 3:
		var enemy := gap.leader()
		gap.report_hp(enemy.id, 0.0)
	_check(gap.enemies.is_empty() and not gap.finished(), "Wait for pending spawns")
	gap.advance(6.0)
	_check(gap.pending() == 1 and gap.spawned == 10, "Last pair enters a second apart")
	gap.advance(1.0)
	_check(gap.pending() == 0 and gap.spawned == 11, "Never skip late arrivals")


func _routes() -> void:
	var baron := Marcher.new(1, Book.BARON, 0)
	baron.march(5.0 / 0.65 + 1.0)
	_check(baron.tile == 5.0 and baron.armor == 0, "Shed shell and pause")
	baron.march(2.0)
	_check(is_equal_approx(baron.tile, 5.65) and baron.wait == 0.0, "Resume after 2s")
	var witch := Marcher.new(2, Book.WITCH, 1)
	witch.march(4.0 / 0.7 + 0.5)
	_check(witch.tile == 4.0 and witch.road == 1, "First pause before changing road")
	witch.march(0.5)
	_check(witch.road == 0, "First turn north")
	witch.march(4.0 / 0.7 + 1.0)
	_check(witch.road == 2 and witch.tile == 8.0, "Second turn south")
	witch.march(8.0)
	_check(witch.tile == 12.0, "Gate clamps travel")
	var mole := Marcher.new(3, Book.MOLE, 1)
	mole.march(3.0 / 1.1)
	_check(mole.hidden(), "Burrow from tile 3")
	mole.march(4.0 / 1.1)
	_check(not mole.hidden(), "Surface at tile 7")


func _specials() -> void:
	var wave := _wave(5)
	wave.advance(0.5)
	var pod := wave.leader(0)
	_check(wave.report_hp(pod.id, 0.0), "Resolve a Podmother")
	_check(wave.extras == 2 and wave.leader(0).tile == pod.tile, "Spawn at parent position")
	_check(not wave.report_hp(pod.id, 0.0), "No duplicate split")
	var leaks := _wave(5)
	leaks.advance(16.0)
	_check(leaks.extras == 0 and leaks.escaped == 7, "Escapes never split")
	var rush := _wave(7)
	rush.report_hp(rush.leader(1).id, 60.0)
	_check(rush.leader(1).speed == 1.2, "Charge threshold")
	var final := _wave(12)
	var hart := final.leader(1)
	final.report_hp(hart.id, 630.0)
	_check(hart.calls == 1 and hart.wait == 2.0, "First call")
	final.report_hp(hart.id, 630.0)
	_check(final.extras == 2, "Same threshold cannot trigger twice")
	final.report_hp(hart.id, 315.0)
	_check(hart.calls == 2 and final.extras == 4, "Second call")
	final.report_hp(hart.id, 0.0)
	_check(not final.finished() and final.enemies.size() == 6, "Survivors after boss")
	var burst := _wave(12)
	burst.report_hp(burst.leader(1).id, 0.0)
	_check(burst.extras == 4, "One hit crossing both thresholds")


func _breach() -> void:
	var boss := _wave(4)
	boss.advance(25.0)
	_check(boss.state == Wave.State.DEFEAT and boss.escaped_boss, "Boss bypasses hearts")
	var board := Formation.new()
	board.confirm()
	board.start_wave()
	board.wave.advance(14.0)
	_check(board.next_wave() and board.hearts == 4, "Carry actual gate health")
	board.confirm()
	board.start_wave()
	board.wave.advance(30.0)
	_check(board.hearts == 0 and board.wave.state == Wave.State.DEFEAT, "Gate breach")
	_check(not board.next_wave() and board.marks == 5, "No payout for defeat")


func _campaign() -> void:
	var board := Formation.new()
	board.recruit(0, 1)
	board.recruit(3, 9)
	for number in range(1, 13):
		_check(board.wave_number == number and not board.locked, "Plan each wave")
		_check(not board.start_wave(), "No start before confirmation")
		board.confirm()
		_check(board.start_wave() and not board.start_wave(), "Start once")
		board.reopen()
		_check(board.locked and not board.next_wave(), "Cannot edit or skip a march")
		_check(board.wave.deployment.active.size() == 1, "Bench excluded from field")
		for step in 60:
			if board.wave.finished():
				break
			# Isolate chapter transitions from balance. Only this fixture forces kills.
			var front := board.wave.leader()
			if front != null:
				board.wave.report_hp(front.id, 0.0)
			else:
				board.wave.advance(1.0)
		_check(board.wave.state == Wave.State.CLEARED, "Resolve all arrivals")
		_check(board.wave.defeated == board.wave.spawned, "Include reinforcements")
		if number == 12:
			_check(board.wave.spawned == 16 and not board.next_wave(), "No wave 13")
			break
		_check(board.next_wave() and not board.next_wave(), "One payout")
		_check(board.unit_at(1).id == 1 and board.unit_at(9).id == 2, "Keep identities")
		_check(not board.can_undo(), "No undo into previous wave")
	_check(board.supplies == 28 and board.marks == 31, "Budgets less two paid recruits")


func _input() -> void:
	var session := Plan.new()
	session.activate(Plan.FORECAST)
	session.activate(Plan.ACCEPT)
	session.activate(Plan.ACCEPT)
	session.activate(Plan.ACCEPT)
	_check(session.model.wave != null, "Forecast to start")
	_check(not session.available(0) and not session.available(Plan.UNDO), "Block planning")
	session.activate(Plan.RESET)
	session.advance(2.0)
	session.cancel()
	_check(session.model.wave.tick == 0, "Reset dialog freezes simulation")
	session.activate(Plan.PAUSE)
	session.advance(3.0)
	_check(not session.available(Plan.RING) and session.model.wave.tick == 0, "Paused input")
	session.cancel()
	session.advance(13.0)
	_check(session.dialog == Plan.Dialog.REPORT, "Show report")
	session.cancel()
	_check(session.available(Plan.REPORT) and session.model.marks == 3, "Inspect before payout")
	session.activate(Plan.REPORT)
	session.activate(Plan.ACCEPT)
	_check(session.model.wave_number == 2 and session.model.marks == 5, "Return to plan")
	session.activate(Plan.RESET)
	session.activate(Plan.ACCEPT)
	_check(session.model.wave_number == 1 and session.model.hearts == 10, "Start fresh")
