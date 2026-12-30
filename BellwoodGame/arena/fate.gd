extends RefCounted
## Preview records retain their original sample fields. Only live counters drive rewards.
enum Stone { FLINT, AMBER, SLATE, PEARL, GARNET, OPAL, SKYGLASS, TWINSEED, MOSS_EYE,
	MOONSTONE, IRONWOOD, STARFIELD, SUN_CROWN, DUSK_SHARD, NIGHT_ATLAS }
const Cores := preload("res://arena/core_catalog.gd")
const Items := preload("res://ui/item_catalog.gd")
const Book := preload("res://game/wave_book.gd")
const GRADES := ["C", "B", "A", "S"]
const RARITIES := ["COMMON", "UNCOMMON", "RARE", "LEGENDARY"]
const INKS := [Color("#e3e1df"), Color("#66f49b"), Color("#66c5ff"), Color("#ffbd4c")]
const CHAPTER_IDS := [
	[0, 6, 7, 8, 1],
	[2, 9, 10, 3, 11],
	[4, 5, 12, 13, 14],
]
const CATALOG := [
	{"name": "FLINT", "grade": 0, "cell": 0, "due": 4,
		"goal": 2, "sample": 1, "metric": "WAVES", "label": "STAFFED ROADS",
		"quest": ["FINISH TWO WAVES WITH ALL THREE ROADS", "STAFFED AT THE START."],
		"reward": "+2 SHOP MARKS", "stat": "MARKS", "value": 2},
	{"name": "AMBER", "grade": 1, "cell": 4, "due": 4,
		"goal": 2, "sample": 1, "metric": "CLASSES", "label": "RANK 2 CLASSES",
		"quest": ["START A WAVE", "WITH TWO DIFFERENT CLASSES AT RANK 2."],
		"reward": "CHOOSE ONE FREE NORMAL RANK 1 UNIT", "stat": "RANK 1 RECRUITS", "value": 1},
	{"name": "SLATE", "grade": 1, "cell": 5, "due": 8,
		"goal": 2, "sample": 2, "metric": "DEFEATS", "label": "ARMOR BROKEN",
		"quest": ["DEFEAT TWO ARMORED FOES", "AFTER REDUCING THEIR ARMOR."],
		"reward": "+4 SHOP MARKS", "stat": "MARKS", "value": 4},
	{"name": "PEARL", "grade": 2, "cell": 8, "due": 8,
		"goal": 6, "sample": 4, "metric": "DEFEATS", "label": "SLOWED FOES",
		"quest": ["DEFEAT SIX ENEMIES", "WHILE THEY ARE SLOWED."],
		"reward": "HEAL 2 HEARTS OR TAKE 2 MARKS AT FULL HP", "stat": "HEARTS", "value": 2},
	{"name": "GARNET", "grade": 2, "cell": 10, "due": 10,
		"goal": 1, "sample": 0, "metric": "WAVE", "label": "CLEAN CLEAR",
		"quest": ["CLEAR WAVE 9 OR 10", "WITHOUT AN ESCAPE."],
		"reward": "BLOCK 2 POINTS OF ORDINARY GATE DAMAGE", "stat": "SHIELD HEARTS", "value": 2},
	{"name": "OPAL", "grade": 2, "cell": 11, "due": 10,
		"goal": 3, "sample": 2, "metric": "CLASSES", "label": "MIXED COLUMN",
		"quest": ["START WAVE 9 OR 10 WITH THREE", "DIFFERENT CLASSES IN ONE COLUMN."],
		"reward": "+2S ON THE NEXT BELL RING", "stat": "RING SECONDS", "value": 2},
	{"name": "SKYGLASS", "grade": 0, "cell": 1, "due": 4,
		"goal": 3, "sample": 2, "metric": "DEFEATS", "label": "EARLY RUNNERS",
		"quest": ["DEFEAT THREE RUNNERS", "BEFORE THEY PASS TILE 6."],
		"reward": "+20% ATTACK SPEED FOR THE NEXT WAVE", "stat": "ATTACK SPEED %", "value": 20},
	{"name": "TWINSEED", "grade": 0, "cell": 2, "due": 4,
		"goal": 2, "sample": 1, "metric": "ROADS", "label": "MATCHED ROADS",
		"quest": ["START ONE WAVE WITH THE SAME", "CLASS ON TWO DIFFERENT ROADS."],
		"reward": "GAIN TWO FREE NORMAL BOWS AT RANK 1", "stat": "RANK 1 BOWS", "value": 2},
	{"name": "MOSS EYE", "grade": 0, "cell": 3, "due": 4,
		"goal": 3, "sample": 2, "metric": "CLASSES", "label": "THREE CLASSES",
		"quest": ["START A WAVE", "WITH THREE DIFFERENT CLASSES DEPLOYED."],
		"reward": "CHOOSE 1 OF 3 COMMON ITEMS", "stat": "ITEM CHOICES", "value": 3},
	{"name": "MOONSTONE", "grade": 1, "cell": 6, "due": 8,
		"goal": 4, "sample": 3, "metric": "DEFEATS", "label": "FRAGMENTS",
		"quest": ["DEFEAT FOUR FRAGMENTS", "BEFORE THEY REACH TILE 9."],
		"reward": "GAIN ONE SPECIAL MOTH AT RANK 1", "stat": "SPECIAL MOTHS", "value": 1},
	{"name": "IRONWOOD", "grade": 1, "cell": 7, "due": 8,
		"goal": 2, "sample": 1, "metric": "WAVES", "label": "RANK 2 PAIR",
		"quest": ["START TWO WAVES WITH AT LEAST", "TWO RANK 2 UNITS ON THE FIELD."],
		"reward": "CHOOSE A NORMAL RANK 2 UNIT AND BRANCH", "stat": "RECRUIT RANK", "value": 2},
	{"name": "STARFIELD", "grade": 2, "cell": 9, "due": 8,
		"goal": 3, "sample": 2, "metric": "ROADS", "label": "THREE ROADS",
		"quest": ["DEFEAT A FOE ON EACH ROAD", "DURING ONE BELL RING."],
		"reward": "GAIN 3 SUPPLIES AND 3 SHOP MARKS", "stat": "SUPPLIES", "value": 3},
	{"name": "SUN CROWN", "grade": 3, "cell": 12, "due": 11,
		"goal": 2, "sample": 1, "metric": "WAVES", "label": "CLEAN STREAK",
		"quest": ["CLEAR TWO CONSECUTIVE WAVES", "WITHOUT AN ESCAPE BY WAVE 11."],
		"reward": "+30% DAMAGE AGAINST THE FINAL BOSS", "stat": "BOSS DAMAGE %", "value": 30},
	{"name": "DUSK SHARD", "grade": 3, "cell": 13, "due": 10,
		"goal": 3, "sample": 1, "metric": "DEFEATS", "label": "BURROWERS",
		"quest": ["DEFEAT THREE BURROWERS", "BEFORE TILE 9 BY THE END OF WAVE 10."],
		"reward": "ALL POSTS GAIN 2 REACH FOR WAVE 12", "stat": "BONUS REACH", "value": 2},
	{"name": "NIGHT ATLAS", "grade": 3, "cell": 14, "due": 11,
		"goal": 6, "sample": 5, "metric": "CLASSES", "label": "SIX CLASSES",
		"quest": ["START A WAVE WITH ALL SIX", "MAIN CLASSES BEFORE WAVE 12."],
		"reward": "CHOOSE A NORMAL RANK 3 MASTERY", "stat": "RECRUIT RANK", "value": 3},
]
const TASK := [
	"WIN TWICE STARTING WITH ALLIES IN ALL THREE ROWS.",
	"START WITH TWO DIFFERENT RANK 2 CLASSES.",
	"WATCH / KILL TWO IRONCAPS WITH BROKEN ARMOR.",
	"KILL SIX SLOWED ENEMIES.",
	"CLEAR WAVE 9 OR 10 WITH NO ALLIES DOWN.",
	"START WITH THREE CLASSES IN ONE GROUP.",
	"WATCH / KILL THREE FLEETFINS EAST OF MIDFIELD.",
	"START WITH THE SAME CLASS IN TWO DIFFERENT ROWS.",
	"START WITH THREE DIFFERENT CLASSES.",
	"WATCH / KILL FOUR FRAGMENTS EAST OF X 330.",
	"START TWO WAVES WITH AT LEAST TWO RANK 2 UNITS.",
	"KILL A FOE IN EACH ROW DURING ONE BELL RING.",
	"WIN TWO WAVES IN A ROW WITH NO ALLIES DOWN.",
	"WATCH / KILL THREE BURROWERS EAST OF X 330.",
	"START WITH ALL SIX CLASSES DEPLOYED.",
]
const PRIZE := [
	"2 MARKS",
	"CHOOSE A RANK 1 RECRUIT",
	"4 MARKS",
	"2 HEARTS OR 2 MARKS IF FULL",
	"BLOCK TWO ORDINARY HITS NEXT WAVE",
	"NEXT RING LASTS 2S LONGER",
	"20% MORE ATTACK SPEED NEXT WAVE",
	"TWO BOWS JOIN THE FIELD IF SPACE ALLOWS",
	"PICK ONE OF THREE COMMON ITEMS",
	"SPECIAL MOTH JOINS IF ROOM / SCOUT REVEAL",
	"CHOOSE A RANK 2 BRANCH",
	"3 SUPPLIES AND 3 MARKS",
	"30% EXTRA DAMAGE TO THE FINAL BOSS",
	"60 PX MORE REACH IN WAVE 12",
	"CHOOSE A RANK 3 MASTERY",
]

var pick := -1
var progress := 0
var awards := {}
var pending: Array[int] = []
var extended := false


static func chapter(wave: int) -> int:
	return (wave - 1) >> 2


func snapshot() -> Dictionary:
	return {"pick": pick, "progress": progress, "awards": awards.duplicate(),
		"pending": pending.duplicate(), "extended": extended}


func restore(data: Dictionary) -> void:
	pick = data.get("pick", -1)
	progress = data.get("progress", 0)
	awards = data.get("awards", {}).duplicate()
	pending.assign(data.get("pending", []))
	extended = data.get("extended", false)


static func valid(data: Variant, wave: int) -> bool:
	if not data is Dictionary or data.is_empty():
		return data is Dictionary
	if not data.get("pick") is int or not data.get("progress") is int or (
			not data.get("awards") is Dictionary or not data.get("pending") is Array
			or not data.get("extended") is bool):
		return false
	if data.pick != -1 and data.pick not in CHAPTER_IDS[chapter(wave)]:
		return false
	for id in data.awards:
		if not id is int or id not in range(15) or not data.awards[id] is int:
			return false
		var n: int = data.awards[id]
		if n < 1 or n >= wave or id not in CHAPTER_IDS[chapter(n)] or n > CATALOG[id].due:
			return false
	return _valid_claims(data)


static func _valid_claims(data: Dictionary) -> bool:
	for id in data.pending:
		if id not in [1, 8, 10, 14] or not data.awards.has(id) or data.pending.count(id) > 1:
			return false
	return data.progress >= 0 and (data.pick < 0 or data.progress <= CATALOG[data.pick].goal)


func bonus(wave: int) -> Dictionary:
	return {
		"moth": awards.has(Stone.MOONSTONE),
		"guard": 2 if awards.get(Stone.GARNET, -1) == wave - 1 else 0,
		"extra": 60 if awards.has(Stone.OPAL) and not extended else 0,
		"haste": 0.20 if awards.get(Stone.SKYGLASS, -1) == wave - 1 else 0.0,
		"boss": awards.has(Stone.SUN_CROWN) and wave == 12,
		"reach": 60 if awards.has(Stone.DUSK_SHARD) and wave == 12 else 0
	}


func _score(fight) -> int:
	var rows := {}
	var classes := {}
	var ranked := {}
	var count := 0
	var by_role := [{}, {}, {}, {}, {}, {}, {}]
	var groups := [{}, {}, {}]
	var same := 0
	var mixed := 0
	for a in fight.allies:
		rows[a.start_row] = true
		if pick != Stone.NIGHT_ATLAS or a.role < 6:
			classes[a.role] = true
		by_role[a.role][a.start_row] = true
		groups[a.group][a.role] = true
		same = maxi(same, by_role[a.role].size())
		mixed = maxi(mixed, groups[a.group].size())
		if a.rank == 2:
			count += 1
			ranked[a.role] = true
	var clean: bool = fight.alive(fight.allies) == fight.allies.size()
	var result := progress
	match pick:
		Stone.FLINT: result += int(rows.size() == 3)
		Stone.AMBER: result = maxi(progress, ranked.size())
		Stone.SLATE: result += fight.broken_kills
		Stone.PEARL: result += fight.slow_kills
		Stone.GARNET: result = int(clean)
		Stone.OPAL: result = maxi(progress, mixed)
		Stone.SKYGLASS: result += fight.early_runners
		Stone.TWINSEED: result = maxi(progress, same)
		Stone.MOSS_EYE, Stone.NIGHT_ATLAS: result = maxi(progress, classes.size())
		Stone.MOONSTONE: result += fight.early_fragments
		Stone.IRONWOOD: result += int(count >= 2)
		Stone.STARFIELD: result = maxi(progress, fight.ring_rows.size())
		Stone.SUN_CROWN: result = progress + 1 if clean else 0
		Stone.DUSK_SHARD: result += fight.early_moles
	return mini(result, CATALOG[pick].goal)


func score(fight) -> int:
	if pick < 0 or awards.has(pick) or fight.wave > CATALOG[pick].due:
		return progress
	return _score(fight) if fight.outcome == fight.WIN else progress


func resolve(team) -> int:
	var b = team.battle
	if b.outcome != b.WIN:
		return -1
	var earned := -1
	if b.cores.start >= 0 and b.bonus.extra > 0:
		extended = true
	progress = score(b)
	if pick >= 0 and not awards.has(pick) and progress == CATALOG[pick].goal:
		earned = pick
		awards[pick] = b.wave
		match pick:
			Stone.FLINT: team.marks += 2
			Stone.PEARL:
				if team.hearts == team.MAX_HEARTS:
					team.marks += 2
				else:
					team.hearts = mini(team.MAX_HEARTS, team.hearts + 2)
			Stone.SLATE: team.marks += 4
			Stone.STARFIELD:
				team.marks += 3
				team.supplies += 3
			Stone.AMBER, Stone.MOSS_EYE, Stone.IRONWOOD, Stone.NIGHT_ATLAS:
				pending.append(pick)
	if b.wave % 4 == 0:
		pick = -1
		progress = 0
	# The company places free allies after the next wave's command limit is known.
	return earned


func choices(team) -> Array[int]:
	var result: Array[int] = []
	if pending.is_empty():
		return result
	if pending[0] == Stone.MOSS_EYE:
		for id in [0, 6, 4] + range(Items.CATALOG.size()):
			if Items.CATALOG[id].grade == 0 and team.owner(id) == -1 and id not in result:
				result.append(id)
			if result.size() == 3:
				break
	else:
		for i in (6 if pending[0] == Stone.AMBER else 12):
			result.append(i)
	return result


func form(index: int) -> int:
	if pending[0] == Stone.AMBER:
		return 0
	return (1 if pending[0] == Stone.IRONWOOD else 2) + (2 if index >= 6 else 0)
