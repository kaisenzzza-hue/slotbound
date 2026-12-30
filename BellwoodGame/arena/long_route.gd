extends RefCounted
## Enemy IDs follow Bellwood's bestiary. Pairs enter together unless noted.
const LAST := 60
const Encounters := preload("res://arena/encounters.gd")
const LENGTH := 10
const CHIEFS := [4, 8, 10]
const PACKS := [
	# Bellwood Watch. The first wave shares Classic's reinforcements.
	[1,1,1,1,1,1], [1,2,1,1,2], [3,12,2,1,2], [9,1,2,1],
	[4,13,2,1,4], [3,7,4,6,2,1], [8,2,2,6,3,1,2], [10,2,3,1,4],
	[14,7,3,13,4,8,6], [11,1,3,4,6,7],
	# Chime Grotto. Build around wing shields and follower buffs.
	[15,17,17,16,15,17,16,18], [19,15,20,16,17,17,18,15],
	[21,18,15,17,22,16,19,20], [25,19,17,17,15,20,16,15],
	[23,17,17,16,21,20,19,18,15], [22,20,23,19,21,16,16,18],
	[24,15,15,16,19,23,21,18,20], [26,19,21,22,16,15,17,17],
	[23,24,15,22,20,19,21,17,17,16], [27,21,23,15,24,15,22,19],
	# Saffron Dunes. Weave tough targets through groups of runners.
	[28,30,31,29,28,28,31,32,29], [32,28,30,29,34,28,31,33],
	[33,29,32,31,30,34,29,28,28], [36,31,28,29,33,32,31,28],
	[35,28,28,31,30,29,32,33,34], [30,34,32,28,28,35,31,33,32],
	[33,32,31,34,30,29,35,28,28,31], [37,30,29,33,34,31,32,28],
	[35,29,33,30,32,28,34,29,32,31], [38,33,28,31,35,29,32,28],
	# Mirror Fen. Rushes, water, fog and a reflection window.
	[39,40,39,43,41,42,40,39,43], [44,39,40,43,45,41,39,43],
	[42,44,41,45,40,43,46,39,47], [49,40,43,44,39,42,41,45],
	[48,44,39,40,39,45,46,43,47], [47,43,41,44,39,48,40,42,39],
	[45,42,43,46,44,39,48,39,41,40], [50,43,39,46,42,45,44,40],
	[48,44,41,46,39,47,45,42,43,39], [51,45,43,43,48,39,44,46],
	# Copper Kiln. Summons, skill locks and heavy guards.
	[52,53,54,52,55,58,53,56], [56,54,55,52,57,53,58,52],
	[57,58,54,52,55,59,56,53], [62,54,52,58,53,55,56],
	[61,52,59,53,60,56,55,54], [59,57,54,60,55,58,53,52,52],
	[60,58,56,55,61,52,57,59], [63,60,55,58,56,59,52],
	[61,57,57,60,52,53,59,55,54], [64,59,56,58,60,53],
	# Aurora Veil. Split targeting and shield pools before the final eclipse.
	[65,66,67,68,65,69,66,70], [67,69,66,65,68,70,72,65],
	[71,68,72,65,67,69,73,66], [75,65,68,70,67,71,66],
	[72,68,66,74,69,65,73,67], [70,72,73,65,68,69,71,66,67],
	[74,72,65,67,71,70,73,69,68], [76,65,65,74,66,71,68],
	[72,71,74,69,73,70,66,67,65,68], [77,70,73,65,66]
]
# These two tables reproduce combat that was already underway before Phase 10.
const HP := [1.0, 1.35, 1.65, 1.85, 1.9, 2.05]
const HIT := [1.0, 1.12, 1.20, 1.28, 1.32, 1.4]
const COLOR := ["#85dfac", "#a2cafe", "#ffce7e", "#6de8e0", "#ff937f", "#d5a4ff"]


static func region(n: int) -> int:
	return floori((n - 1) / 10.0)


static func local(n: int) -> int:
	return posmod(n - 1, LENGTH) + 1


static func until_boss(n: int) -> int:
	for target in CHIEFS:
		if target >= local(n):
			return target - local(n)
	return 0


static func schedule(n: int, legacy := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if n < 1 or n > LAST:
		return out
	for id in PACKS[n - 1]:
		var i := out.size()
		var time := floori(i / 2.0) * 2
		if n == 1:
			time = floori(i / 3.0) * (1 if legacy else Encounters.OPENING_GAP)
		var entry := {"kind": id - 1, "second": time}
		if i == 0 and local(n) in [6, 9]:
			entry.elite = true
		out.append(entry)
	return out


static func reward(n: int) -> int:
	return 0 if n >= LAST else 5 if until_boss(n) == 0 else 2


static func health(base: float, zone: int, elite: bool) -> int:
	return ceili(base * HP[zone] * (1.35 if elite else 1.0))


static func damage(base: float, zone: int, elite: bool) -> float:
	return base * HIT[zone] * (1.2 if elite else 1.0)
