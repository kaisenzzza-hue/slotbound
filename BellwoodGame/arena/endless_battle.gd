extends "res://arena/long_battle.gd"
## Battle still uses global time, including during checkpoint replay.
const Trail := preload("res://arena/endless_route.gd")


func _orders() -> Array[Dictionary]:
	return Trail.schedule(wave)


func boss_wave() -> bool:
	return wave % Trail.LENGTH == 0


func _enemy_stats(kind: int, elite: bool) -> Dictionary:
	return Trail.profile(wave, kind, elite, difficulty)
