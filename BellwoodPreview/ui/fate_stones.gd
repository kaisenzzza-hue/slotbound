extends RefCounted
## Static Fate Stone examples. IDs 0 through 5 are the original six objectives.
## Each atlas row is one chapter. Sample counters are independent snapshots.

const GRADES := ["C", "B", "A", "S"]
const RARITIES := ["COMMON", "UNCOMMON", "RARE", "LEGENDARY"]
const INKS := [Color("#e3e1df"), Color("#66f49b"), Color("#66c5ff"), Color("#ffbd4c")]
const SAMPLE_WAVES := [2, 6, 9]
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


static func progress_text(stone: Dictionary) -> String:
	return "%d/%d %s" % [stone.sample, stone.goal, stone.metric]


static func time_text(stone: Dictionary, chapter: int) -> String:
	if stone.sample >= stone.goal:
		return "COMPLETE"
	var remaining: int = stone.due - SAMPLE_WAVES[chapter]
	if remaining == 1:
		return "1 WAVE LEFT"
	return "%d WAVES LEFT" % remaining
