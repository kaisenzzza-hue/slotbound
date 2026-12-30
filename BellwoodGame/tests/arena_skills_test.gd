extends SceneTree
## Exercise the live arena damage and support rules with controlled distances.

const Team := preload("res://arena/company.gd")
const FormationFixture := preload("res://tests/formation_fixture.gd")
const Battle := preload("res://arena/battle.gd")
const Rules := preload("res://arena/rules.gd")
const ROLE := Rules.Role

var failures := 0


func check(value: bool, note: String) -> void:
	if not value:
		failures += 1
		push_error(note)


# Supply a known summon for isolated combat regression cases. The window test uses pulls.
func reinforce(team: Team, role: int, point: Vector2) -> bool:
	team.reserve.append(role)
	return team.place(role, point)


func _initialize() -> void:
	_protection()
	for role in Rules.NAMES.size():
		_inherit(role)
	_cap()
	_time_limit()
	print("Arena support, targeting and imprints failures = ", failures)
	quit(0 if failures == 0 else 1)


func _protection() -> void:
	var company := FormationFixture.ward_and_bow()
	reinforce(company, ROLE.BELL, Vector2(336, 162))
	company.start()
	var fight := company.battle
	var guard := fight.allies[0]
	var bow := fight.allies[1]
	var bell := fight.allies[2]
	var foe := fight.enemies[0]
	foe.pos = Vector2(442, 209)
	bow.pos = Vector2(410, 210)
	guard.pos = Vector2(415, 173)
	check(fight._target(foe) == guard, "A nearby Ward attracts an attacker")
	guard.pos = Vector2(250, 208)
	check(fight._target(foe) == bow, "A distant Ward cannot protect the Bow")
	bow.hp -= 20.0
	bell.age = 2.1
	bell.pos = bow.pos - Vector2(Rules.AURA + 1, 0)
	fight._heal(bell)
	check(bell.healing == 0 and fight._haste(bow) == 0, "Outside Bell radius")
	bell.age = 4.1
	bell.pos.x += 1
	fight._heal(bell)
	check(bell.healing == 8 and is_equal_approx(fight._haste(bow), 0.1), "At aura edge")
	bell.hp = 0
	check(fight._haste(bow) == 0, "Fallen supporters do not buff the team")


func _inherit(role: int) -> void:
	var team := FormationFixture.ward_and_bow()
	reinforce(team, role, Vector2(320, 157))
	team.combine(3, 2, Team.ABSORB)
	team.start()
	var fight := team.battle
	var archer := fight.allies[1]
	var target := fight.enemies[0]
	var neighbor := fight.enemies[1]
	archer.pos = Vector2(348, 200)
	target.pos = Vector2(415, 200)
	neighbor.pos = Vector2(448, 200)
	fight.enemies[2].pos = Vector2(294, 147)
	check(archer.seal == role, "Transfer imprint to combat")
	if role == ROLE.TIDE:
		target.hp = 1
	archer.begin_attack(target, 0.0)
	fight._attack(archer, target)
	match role:
		ROLE.PIKE:
			check(is_equal_approx(neighbor.hp, neighbor.max_hp - 2), "Pierce")
		ROLE.SPARK:
			check(is_equal_approx(neighbor.hp, neighbor.max_hp - 1.44), "Chain")
		ROLE.BELL:
			check(is_equal_approx(archer.cooldown, archer.interval / 1.03), "Haste")
		ROLE.TIDE:
			check(archer.charged, "Charge on kill")
			archer.begin_attack(neighbor, 0.0)
			fight._attack(archer, neighbor)
			check(neighbor.hp == neighbor.max_hp - 12 and not archer.charged, "Spend charge")
		ROLE.WARD:
			archer.begin_attack(target, 0.0)
			fight._attack(archer, target)
			check(is_equal_approx(archer.damage, 17.6), "Second strike on one target")
		ROLE.BOW:
			target.hp = 70.0
			for i in 2:
				archer.begin_attack(target, 0.0)
				fight._attack(archer, target)
			check(is_equal_approx(archer.damage, 26.4), "Echo on third shot")


func _cap() -> void:
	var team := FormationFixture.ward_and_bow()
	team.supplies = 14
	for id in range(3, 8):
		reinforce(team, ROLE.PIKE, Vector2(336, 156))
		team.combine(id, 2, Team.ABSORB)
	reinforce(team, ROLE.PIKE, Vector2(336, 156))
	check(not team.combine(8, 2, Team.ABSORB) and team.units.size() == 3, "V limit")
	reinforce(team, ROLE.SPARK, Vector2(382, 156))
	check(team.combine(9, 2, Team.ABSORB) and team.get_unit(2).level == 1, "Replace seal")
	team.undo()
	check(team.get_unit(2).seal == ROLE.PIKE and team.get_unit(2).level == 5, "Restore V")


func _time_limit() -> void:
	var team := FormationFixture.ward_and_bow()
	team.start()
	var fight := team.battle
	for actor in fight.allies + fight.enemies:
		actor.speed = 0.0
		actor.hit = 0.0
	fight.arrivals.resize(fight.spawned)
	fight.advance(95)
	check(fight.outcome == Battle.LOSS and fight.alive(fight.allies) == 2, "Stalemate loss")
	check(fight.tick == 30 * Battle.LIMIT, "Exact time limit")
