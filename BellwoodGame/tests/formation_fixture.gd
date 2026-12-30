extends RefCounted
## Explicit two-ally setup for combat tests that need a guard and a ranged ally.
const Team := preload("res://arena/company.gd")


static func ward_and_bow(run_seed := -1) -> Team:
	var team := Team.new(run_seed)
	team.get_unit(1).pos = Vector2(398, 204)
	team._deploy(Team.Rules.Role.BOW, Vector2(295, 228))
	return team
