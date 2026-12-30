extends RefCounted
## A permanent, non-spendable set of awards derived from unique records and best scores.
const SERIES := [
	["forms", "FIELD DISTINCT FORMS", [1, 5, 15, 50, 100, 215],
		["FIRST MUSTER", "CAMPFIRE COMPANY", "FULL ROLL", "PINE BATTALION", "CENTURY", "ALL BANNERS"]],
	["foes", "ENCOUNTER DIFFERENT ENEMIES", [1, 10, 25, 50, 77],
		["FRESH TRACKS", "TRAIL READER", "PATHFINDER", "FIELD SCHOLAR", "BESTIARY COMPLETE"]],
	["bosses", "ENCOUNTER DIFFERENT BOSSES", [1, 3, 9, 18],
		["LONG SHADOW", "THREE GIANTS", "TITAN WATCH", "FACE EVERY FEAR"]],
	["items", "OWN DIFFERENT ITEMS", [1, 5, 15, 32, 63],
		["FIRST KEEPSAKE", "FULL SATCHEL", "QUARTERMASTER", "CURATOR", "ROYAL ARMORY"]],
	["imprints", "INHERIT OR STUDY DISTINCT IMPRINTS", [1, 5, 15, 31],
		["INKLING", "WELL READ", "OLD MEMORIES", "EVERY ECHO"]],
	["traits", "LEARN DIFFERENT TRAITS", [1, 5, 15, 31],
		["FIRST LESSON", "GOOD HABITS", "MANY TALENTS", "MASTER TEACHER"]],
	["cores", "SOCKET DIFFERENT CORES", [1, 8, 24, 48],
		["HEARTWOOD", "BELL KEEPER", "RESONANCE", "FULL CHORUS"]],
	["stones", "COMPLETE DISTINCT FATE OBJECTIVES", [1, 5, 15],
		["WRITTEN IN STONE", "STONE CIRCLE", "STAR CHART"]],
	["regions", "MEET ENEMIES FROM DIFFERENT REGIONS", [2, 4, 6],
		["BEYOND HOME", "FAR HORIZONS", "WORLD WALKER"]],
	["classic", "CLEAR CLASSIC WAVE", [4, 8, 12],
		["HOLD FAST", "RIVER KEEPER", "DAWN PATROL"]],
	["long", "CLEAR LONG WATCH WAVE", [10, 20, 30, 50, 60],
		["FIRST POST", "ECHO CAVERN", "DUNE RUNNER", "KILN WARDEN", "END OF THE VEIL"]],
	["masters", "FIELD DIFFERENT RANK 3 FORMS", [1, 10], ["BRANCH IN BLOOM", "GREAT CANOPY"]],
	["party", "START A BATTLE WITH THIS MANY ALLIES", [5, 8], ["FIVE OAKS", "COMMANDER"]]
]


static func records(scores: Dictionary) -> Array[Dictionary]:
	var awards: Array[Dictionary] = []
	for series in SERIES:
		var score: int = scores.get(series[0], 0)
		for i in series[2].size():
			var target: int = series[2][i]
			awards.append({"name": series[3][i], "task": series[1], "goal": target,
				"count": mini(target, score), "earned": score >= target})
	return awards
