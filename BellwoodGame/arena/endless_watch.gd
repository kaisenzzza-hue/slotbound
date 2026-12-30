extends "res://arena/long_watch.gd"
## One attempt. Records remain in the Endless slot across restarts and difficulty changes.
const Trail := preload("res://arena/endless_route.gd")
const EndlessBattle := preload("res://arena/endless_battle.gd")
var records: Array[int] = [0, 0, 0]


func _init(run_seed := -1) -> void:
	super(run_seed)
	units[0].pos = POSITIONS[0]
	_bring_party()
	arrivals = 0
	notice = "ENDLESS / ONE ATTEMPT / BOSS EVERY FIVE WAVES"


func last_wave() -> int:
	return 0


func capacity() -> int:
	return mini(Trail.FAMILIES.size(), wave + 2)


func _family(seat: int) -> int:
	return Trail.FAMILIES[seat]


func _fight_type() -> GDScript:
	return EndlessBattle


func boss_in(number := 0) -> int:
	return Trail.LENGTH - Trail.step(number if number else wave)


func orders(zone: int) -> Array[Dictionary]:
	return Trail.schedule(Trail.projected(wave, zone))


func _zone(number: int) -> int:
	return Trail.region(number)


func wave_marks() -> int:
	return 5 if boss_in() == 0 else 2


func retry(_regroup := false) -> bool:
	return false


func cleared() -> int:
	return wave - 1 + int(battle != null and battle.outcome == Battle.WIN)


func best() -> int:
	return maxi(records[difficulty], cleared())


func snapshot() -> Dictionary:
	var plan := _field_plan()
	plan.erase("long_watch")
	plan.endless = 1
	plan.records = records.duplicate()
	plan.records[difficulty] = best()
	return plan


func restore(state: Dictionary) -> void:
	super(state)
	records.assign(state.records)
	notice = "ENDLESS / WAVE %d / BEST %d" % [wave, best()]
