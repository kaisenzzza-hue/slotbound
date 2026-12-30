extends RefCounted
## Bellwood Watch section 09. Each lane lists consecutive (enemy, count) pairs.
## Enemy numbers are zero-based positions in the Bellwood atlas and catalogue.

const Catalog := preload("res://game/enemy_catalog.gd")
const PIP := 0
const FIN := 1
const IRON := 2
const POD := 3
const PIPLET := 4
const GLOW := 5
const MOLE := 6
const BOAR := 7
const BARON := 8
const WITCH := 9
const HART := 10
const GATE_TILE := 12
const CHAPTERS := ["FIRST WATCH", "RIVER BEND", "LAST LIGHT"]

const WAVES := [
	[[PIP, 2], [PIP, 2], [PIP, 2]],
	[[FIN, 2], [PIP, 3], [PIP, 2]],
	[[IRON, 1], [PIP, 3], [FIN, 2]],
	[[BARON, 1], [PIP, 2], [FIN, 2]],

	[[POD, 2], [IRON, 1, PIP, 2], [FIN, 3]],
	[[IRON, 1, GLOW, 1], [POD, 2], [MOLE, 1, PIP, 2]],
	[[FIN, 4, PIP, 1], [BOAR, 1], [POD, 2]],
	[[PIP, 2], [WITCH, 1], [FIN, 2, PIP, 1]],

	[[MOLE, 2], [IRON, 2, GLOW, 1], [POD, 3]],
	[[BOAR, 1, FIN, 3], [POD, 2, GLOW, 1], [MOLE, 2, PIP, 2]],
	[[IRON, 2, GLOW, 1], [BOAR, 2], [FIN, 4, POD, 2]],
	[[POD, 2, PIP, 2], [HART, 1], [IRON, 1, FIN, 2]],
]
const LAST := 12


static func profile(kind: int) -> Dictionary:
	return Catalog.CATALOG[kind]


static func chapter(number: int) -> String:
	return CHAPTERS[floori((number - 1) / 4.0)]


static func groups(number: int, road: int) -> Array[Dictionary]:
	var lane: Array = WAVES[number - 1][road]
	var batches: Array[Dictionary] = []
	var second := 0
	for i in range(0, lane.size(), 2):
		var count: int = lane[i + 1]
		batches.append({"kind": lane[i], "count": count, "second": second})
		# Last entry is at second + count - 1. The next group starts 3s later.
		second += count - 1 + 3
	return batches


static func schedule(number: int) -> Array[Dictionary]:
	var orders: Array[Dictionary] = []
	for road in 3:
		for group in groups(number, road):
			for i in group.count:
				orders.append({"second": group.second + i, "road": road, "kind": group.kind})
	orders.sort_custom(_earlier)
	return orders


static func _earlier(a: Dictionary, b: Dictionary) -> bool:
	return a.road < b.road if a.second == b.second else a.second < b.second


static func reward(number: int) -> Vector2i:
	if number >= LAST:
		return Vector2i.ZERO
	return Vector2i(4, 5) if number in [4, 8] else Vector2i(2, 2)


static func forecast_note(number: int) -> String:
	match number:
		4:
			return "TILE 5 / ARMOR OFF / STOP 2S"
		8:
			return "4 NORTH / 8 SOUTH / STOP 1S"
		12:
			return "2 CALLS / UP TO 8 EXTRAS"
		5, 6, 7, 9, 10, 11:
			return "PODMOTHER FALLS / 2 PIPLETS"
	return "ONE SECOND BETWEEN ARRIVALS"
