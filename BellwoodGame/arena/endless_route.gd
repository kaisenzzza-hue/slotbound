extends RefCounted
## Endless wave numbers never reset. Only encounter selection cycles.
const Route := preload("res://arena/long_route.gd")
const Balance := preload("res://arena/balance.gd")
const LENGTH := 5
const CIRCUIT := LENGTH * 6
const PACKS := [[1, 2, 3, 6, 4], [5, 6, 7, 9, 8], [3, 5, 7, 9, 10]]
const FAMILIES := [2, 0, 5, 3, 4, 1, 30]


static func stage(wave: int) -> int:
	return (wave - 1) / LENGTH


static func region(wave: int) -> int:
	return stage(wave) % 6


static func lap(wave: int) -> int:
	return (wave - 1) / CIRCUIT + 1


static func step(wave: int) -> int:
	return (wave - 1) % LENGTH + 1


static func projected(wave: int, zone: int) -> int:
	return (lap(wave) - 1) * CIRCUIT + zone * LENGTH + step(wave)


static func source(wave: int) -> int:
	var pattern: Array = PACKS[(lap(wave) - 1) % PACKS.size()]
	return region(wave) * Route.LENGTH + pattern[step(wave) - 1]


static func schedule(wave: int) -> Array[Dictionary]:
	return Route.schedule(source(wave))


static func boss(wave: int) -> int:
	return Route.PACKS[source(wave + LENGTH - step(wave)) - 1][0] - 1


static func health_pct(wave: int) -> int:
	return 100 + 6 * stage(wave)


static func hit_pct(wave: int) -> int:
	return 100 + 3 * stage(wave)


static func profile(wave: int, kind: int, elite: bool, difficulty: int) -> Dictionary:
	# One source for scout previews, combat spawns and conditional reinforcements.
	var stats := Balance.profile(kind, region(wave), wave, true, elite, difficulty)
	stats.hp = ceili(stats.hp * health_pct(wave) / 100.0)
	stats.hit *= hit_pct(wave) / 100.0
	return stats
