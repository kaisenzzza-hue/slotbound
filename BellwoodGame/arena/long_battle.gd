extends "res://arena/battle.gd"
## One global wave number. Scaling includes conditional reinforcements.
const Route := preload("res://arena/long_route.gd")


func _orders() -> Array[Dictionary]:
	return Route.schedule(wave, edition == Balance.LEGACY)


func boss_wave() -> bool:
	return Route.until_boss(wave) == 0


func long_mode() -> bool:
	return true
