extends SceneTree

const Team := preload("res://arena/company.gd")
const FormationFixture := preload("res://tests/formation_fixture.gd")
const Battle := preload("res://arena/battle.gd")
const Rules := preload("res://arena/rules.gd")
const ROLE := Rules.Role
const F := Rules.FORM

var failures := 0


func expect(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)


# Supply a known summon for isolated combat regression cases. The window test uses pulls.
func reinforce(team: Team, role: int, point: Vector2) -> bool:
	team.reserve.append(role)
	return team.place(role, point)


func _initialize() -> void:
	_planning()
	_fight()
	_campaign()
	print("Arena failures = ", failures)
	quit(0 if failures == 0 else 1)


func _planning() -> void:
	var team := FormationFixture.ward_and_bow()
	var point := Vector2(337, 173)
	expect(team.move(1, point) and team.get_unit(1).pos == point, "Free XY placement")
	expect(not team.move(1, Vector2.ZERO), "Out of bounds")
	expect(not team.move(1, team.get_unit(2).pos), "Overlapping units")
	team.undo()
	expect(reinforce(team, ROLE.BELL, point), "Add Bell")
	expect(team.combine(3, 2, Team.ABSORB), "Inherit from a different class")
	expect(team.units.size() == 2 and team.get_unit(2).seal == ROLE.BELL, "Keep receiver")
	team.undo()
	expect(team.get_unit(2).seal == -1 and team.units.size() == 3, "Restore both")
	team.supplies = 10
	expect(reinforce(team, ROLE.BELL, Vector2(307, 150)), "Second Bell")
	expect(reinforce(team, ROLE.BOW, Vector2(455, 265)), "Fifth member")
	expect(not reinforce(team, ROLE.BOW, Vector2(460, 203)) and team.supplies == 10, "No overfill")
	expect(team.reserve.pop_back() == ROLE.BOW, "Blocked placement keeps summon")
	team.combine(3, 2, Team.ABSORB)
	team.combine(4, 2, Team.ABSORB)
	expect(team.get_unit(2).level == 2, "Stack source seal")
	expect(team.combine(5, 2, F.B2), "Promote receiver")
	expect(team.get_unit(2).level == 2 and team.supplies == 10, "Keep seal and supplies")
	reinforce(team, ROLE.BOW, Vector2(337, 150))
	reinforce(team, ROLE.BOW, Vector2(432, 250))
	team.combine(6, 7, F.A2)
	expect(not team.combine(7, 2, F.A3), "Reject wrong mastery")
	expect(team.combine(7, 2, F.B3) and team.get_unit(2).rank == 3, "Destination mastery")
	expect(team.get_unit(2).level == 2 and team.supplies == 10, "Retain imprint")
	team.retire(2)
	expect(team.supplies == 10, "Retirement never creates supplies")


func _fight() -> void:
	var team := FormationFixture.ward_and_bow()
	reinforce(team, ROLE.BELL, Vector2(337, 166))
	var before := team.units.duplicate(true)
	team.start()
	var fight := team.battle
	expect(not team.place(0, Vector2(375, 149)) and not team.can_undo(), "Locked in battle")
	fight.advance(0.5)
	expect(fight.allies[0].pos != team.units[0].pos, "Frontline advances")
	expect(fight.enemies[0].pos.x < Battle.entrance(0).x, "Enemy approaches")
	fight.paused = true
	fight.advance(10)
	expect(fight.tick == 15, "Pause freezes combat")
	fight.paused = false
	fight.speed = 2
	fight.advance(50)
	expect(fight.outcome == Battle.WIN and fight.defeated == 6, "Opening wave clear")
	expect(fight.allies[2].healing > 0, "Support heals in range")
	expect(team.units == before, "Formation survives deployment")
	expect(team.advance() and team.wave == 2 and team.supplies == 6, "Collect reward")
	expect(not team.advance(), "No double reward")
	team.retire(1)
	team.retire(2)
	team.start()
	team.battle.advance(100)
	expect(team.battle.outcome == Battle.LOSS and not team.advance(), "Defeat blocks rewards")


func _campaign() -> void:
	var team := FormationFixture.ward_and_bow()
	var hires := [ROLE.BELL, ROLE.SPARK, ROLE.TIDE, ROLE.PIKE, ROLE.WARD, ROLE.BOW, ROLE.SPARK]
	var points := [Vector2(348, 181), Vector2(286, 168), Vector2(249, 242),
		Vector2(405, 160), Vector2(404, 249), Vector2(327, 257), Vector2(245, 161)]
	for number in range(1, 13):
		while team.units.size() < team.capacity():
			var slot := team.units.size() - 2
			expect(reinforce(team, hires[slot], points[slot]), "Reinforce")
			if team.notice.begins_with("PICK"):
				return
		expect(team.start(), "Start wave")
		var fight := team.battle
		fight.advance(91)
		print("Wave ", number, " / ", fight.defeated, " defeated / ",
			fight.alive(fight.allies), " standing / ", snappedf(fight.tick * Battle.STEP, 0.1), "s")
		if fight.outcome != Battle.WIN:
			expect(false, "Campaign stopped at %d" % number)
			return
		expect(fight.pending() == 0 and fight.enemies.is_empty(), "All threats resolved")
		expect(team.advance() == (number < 12), "Terminal state")
	expect(team.wave == 12 and team.marks == 31, "Final reward boundary")
