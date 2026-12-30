extends RefCounted
## Shared scaling of enemy HP and hit damage for the arena and the Scout.
## Numbers are percentages of the unmodified bestiary profile. Armor is unchanged.
const Map := preload("res://arena/encounters.gd")
const Route := preload("res://arena/long_route.gd")
const CURRENT := 3  # Unit XP, protection and awakening. Version 2 used untrained profiles.
const LEGACY := 1

# Classic ordinary packs get stronger in chapters two and three. Elite units
# already have their own boost. Boss escorts use their catalog values.
const PACK_HP := [12, 12, 10, 8, 5, 0]
const PACK_HIT := [8, 8, 7, 6, 4, 0]
# One-based bestiary IDs. Each pair is [HP, hit].
const CHIEFS := {
	9: [120, 105], 10: [115, 105], 25: [115, 105],
	50: [94, 95], 63: [85, 90], 75: [78, 90], 77: [86, 90]
}
# The later regions already have higher base stats, armor and more summons.
# Ramp escort strength independently of boss duration.
const LONG_PACK := [[100,100], [175,135], [205,140], [215,145], [215,145], [215,145]]
const LONG_BOSS := [[120,110], [155,125], [165,120], [170,115], [180,125], [190,130]]


static func difficulty(level: int, wave: int) -> int:
	return 100 + 5 * mini(4, wave) if level == 2 else 80 + 20 * level


static func _rates(kind: int, zone: int, n: int, long_mode: bool, elite: bool) -> Array:
	var boss: bool = Map.Book.profile(kind).boss
	if long_mode:
		return LONG_BOSS[zone] if boss else LONG_PACK[zone]
	if zone < 0:
		return [100, 100]
	if boss:
		return CHIEFS.get(kind + 1, [100, 100])
	if elite or n % 4 == 0:
		return [100, 100]
	var chapter := floori((n - 1) / 4.0)
	return [100 + PACK_HP[zone] * chapter, 100 + PACK_HIT[zone] * chapter]


static func profile(kind: int, zone: int, n: int, long_mode: bool, elite: bool,
		level: int, edition := CURRENT) -> Dictionary:
	var info := Map.Book.profile(kind)
	elite = elite and not info.boss
	var hp: int = info.hp
	var hit: float = Map.ATTACK[kind][0]
	if edition == LEGACY:
		# Keep the original multiplication and rounding order on interrupted fights.
		if long_mode:
			hp = Route.health(hp, zone, elite)
			hit = Route.damage(hit, zone, elite)
		elif elite:
			hp = ceili(hp * 1.35)
			hit *= 1.2
	else:
		var rates := _rates(kind, zone, n, long_mode, elite)
		hp = ceili(hp * rates[0] * (135 if elite else 100) / 10000.0)
		hit *= rates[1] * (120 if elite else 100) / 10000.0
	var rate := difficulty(level, n)
	return {"hp": ceili(hp * rate / 100.0), "hit": hit * (rate / 100.0), "elite": elite}
