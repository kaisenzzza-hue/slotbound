extends RefCounted
## Sample data only. Stable IDs map to the 9 by 7 icon sheet in reading order.
## Level records contain a stat value and a short effect for the 21-character shop panel.

const SHELVES := ["FIELD", "WORKSHOP", "ARCHIVE"]
const RARITIES := ["COMMON", "UNCOMMON", "RARE", "LEGENDARY"]
const INKS := [Color("#e3e1df"), Color("#66f49b"), Color("#66c5ff"), Color("#ffbd4c")]
const FILTERS := [
	"FIELD", "WORKSHOP", "ARCHIVE", "COMMON", "UNCOMMON", "RARE", "LEGENDARY", "TRAINING",
]
const OFFERS := 5
const CATALOG := [
	{"name": "JAY FEATHER", "shelf": 0, "grade": 0, "marks": 3,
		"tag": "BOW", "training": false, "stat": "REACH",
		"levels": [
			["1", ["BOW REACH +1 IN EACH", "DIRECTION."]],
			["2", ["BOW REACH +2 IN EACH", "DIRECTION."]],
			["3", ["BOW REACH +3 IN EACH", "DIRECTION."]],
		]},
	{"name": "BRASS BELL", "shelf": 0, "grade": 2, "marks": 7,
		"tag": "COLUMN", "training": false, "stat": "RING TIME",
		"levels": [
			["2S", ["EXTEND THE RING ON", "THIS COLUMN BY 2S."]],
		]},
	{"name": "LEAF GUARD", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "GATE", "training": false, "stat": "BLOCKED",
		"levels": [
			["1", ["ABSORB 1 GATE DAMAGE", "ONCE. SINGLE USE."]],
			["2", ["ABSORB 2 GATE DAMAGE", "ONCE. SINGLE USE."]],
			["3", ["ABSORB 3 GATE DAMAGE", "ONCE. SINGLE USE."]],
		]},
	{"name": "ROSE TONIC", "shelf": 0, "grade": 1, "marks": 4,
		"tag": "PLANNING", "training": false, "stat": "HEARTS",
		"levels": [
			["1", ["HEAL THE GATE BY 1 IN", "PLANNING. SINGLE USE."]],
			["2", ["HEAL THE GATE BY 2 IN", "PLANNING. SINGLE USE."]],
		]},
	{"name": "FIELD NOTES", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "MARK", "training": false, "stat": "DAMAGE",
		"levels": [
			["10%", ["FIRST HIT EACH WAVE", "MARKS FOR +10% DAMAGE", "FOR 3S."]],
			["14%", ["FIRST HIT EACH WAVE", "MARKS FOR +14% DAMAGE", "FOR 3S."]],
			["18%", ["FIRST HIT EACH WAVE", "MARKS FOR +18% DAMAGE", "FOR 3S."]],
		]},
	{"name": "SPLIT SHAFT", "shelf": 1, "grade": 1, "marks": 4,
		"tag": "PIERCE", "training": false, "stat": "POINTS",
		"levels": [
			["10", ["ADD 10 POINTS TO", "SECONDARY HIT", "PERCENTAGES."]],
			["16", ["ADD 16 POINTS TO", "SECONDARY HIT", "PERCENTAGES."]],
		]},
	{"name": "STONE FILE", "shelf": 1, "grade": 0, "marks": 3,
		"tag": "ARMOR", "training": false, "stat": "PIERCE",
		"levels": [
			["15", ["IGNORE 15 ARMOR", "POINTS ON EACH HIT."]],
			["18", ["IGNORE 18 ARMOR", "POINTS ON EACH HIT."]],
			["21", ["IGNORE 21 ARMOR", "POINTS ON EACH HIT."]],
		]},
	{"name": "RIVER GLASS", "shelf": 1, "grade": 1, "marks": 4,
		"tag": "SLOW", "training": false, "stat": "DURATION",
		"levels": [
			["1S", ["SLOWS FROM THIS POST", "LAST 1S LONGER."]],
			["1.5S", ["SLOWS FROM THIS POST", "LAST 1.5S LONGER."]],
		]},
	{"name": "SHORT FUSE", "shelf": 1, "grade": 1, "marks": 5,
		"tag": "ATTACK", "training": false, "stat": "BONUS HIT",
		"levels": [
			["6", ["EVERY FOURTH BASIC", "HIT ADDS 6 BEFORE", "ARMOR."]],
			["10", ["EVERY FOURTH BASIC", "HIT ADDS 10 BEFORE", "ARMOR."]],
		]},
	{"name": "SIGNAL FLAG", "shelf": 1, "grade": 0, "marks": 3,
		"tag": "COLUMN", "training": false, "stat": "SPEED",
		"levels": [
			["25%", ["GAIN 25% ATTACK SPEED", "WHILE THE COLUMN", "RINGS."]],
			["32%", ["GAIN 32% ATTACK SPEED", "WHILE THE COLUMN", "RINGS."]],
			["40%", ["GAIN 40% ATTACK SPEED", "WHILE THE COLUMN", "RINGS."]],
		]},
	{"name": "BRASS COMPASS", "shelf": 2, "grade": 1, "marks": 4,
		"tag": "TARGETING", "training": false, "stat": "TARGET COUNT",
		"levels": [
			["1", ["AIM AT THE FASTEST", "FOE IN REACH."]],
			["2", ["AIM AT THE TWO", "FASTEST FOES. SECOND", "TAKES 40%."]],
		]},
	{"name": "GATE KEY", "shelf": 2, "grade": 1, "marks": 4,
		"tag": "DEFENSE", "training": false, "stat": "DAMAGE",
		"levels": [
			["30%", ["DEAL +30% DAMAGE", "BEYOND TILE 9."]],
			["42%", ["DEAL +42% DAMAGE", "BEYOND TILE 9."]],
		]},
	{"name": "ASH SEAL", "shelf": 2, "grade": 1, "marks": 5,
		"tag": "BURN", "training": false, "stat": "PER TICK",
		"levels": [
			["2", ["EACH BURN TICK DEALS", "2 EXTRA DAMAGE."]],
			["4", ["EACH BURN TICK DEALS", "4 EXTRA DAMAGE."]],
		]},
	{"name": "STILLWATER INK", "shelf": 2, "grade": 1, "marks": 4,
		"tag": "CONTROL", "training": false, "stat": "DAMAGE",
		"levels": [
			["20%", ["DEAL +20% DAMAGE TO", "SLOWED ENEMIES."]],
			["28%", ["DEAL +28% DAMAGE TO", "SLOWED ENEMIES."]],
		]},
	{"name": "DAWN LENS", "shelf": 2, "grade": 2, "marks": 6,
		"tag": "OPENING", "training": false, "stat": "REPEATS",
		"levels": [
			["1", ["REPEAT THE FIRST HIT", "ONCE IF THE FOE", "LIVES."]],
		]},
	{"name": "BARK GLOVE", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "ATTACK", "training": false, "stat": "DAMAGE",
		"levels": [
			["7%", ["BASIC HITS DEAL +7%", "DAMAGE BEFORE ARMOR."]],
			["10%", ["BASIC HITS DEAL +10%", "DAMAGE BEFORE ARMOR."]],
			["13%", ["BASIC HITS DEAL +13%", "DAMAGE BEFORE ARMOR."]],
		]},
	{"name": "HONEY DROP", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "GATE", "training": false, "stat": "THRESHOLD",
		"levels": [
			["2", ["HEAL 1 AFTER A CLEAR", "AT 2 HEARTS OR LESS.", "SPENT."]],
			["3", ["HEAL 1 AFTER A CLEAR", "AT 3 HEARTS OR LESS.", "SPENT."]],
			["4", ["HEAL 1 AFTER A CLEAR", "AT 4 HEARTS OR LESS.", "SPENT."]],
		]},
	{"name": "SHELL BROOCH", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "GATE", "training": false, "stat": "SPEED",
		"levels": [
			["12%", ["GAIN 12% SPEED FOR 5S", "AFTER A HEART IS", "LOST."]],
			["18%", ["GAIN 18% SPEED FOR 5S", "AFTER A HEART IS", "LOST."]],
			["24%", ["GAIN 24% SPEED FOR 5S", "AFTER A HEART IS", "LOST."]],
		]},
	{"name": "FERN VEST", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "WEST POST", "training": false, "stat": "BREAK",
		"levels": [
			["6", ["WEST POST HITS BREAK", "6 ARMOR FOR 2S."]],
			["9", ["WEST POST HITS BREAK", "9 ARMOR FOR 2S."]],
			["12", ["WEST POST HITS BREAK", "12 ARMOR FOR 2S."]],
		]},
	{"name": "MOSS HOOD", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "BURROWS", "training": false, "stat": "REVEAL",
		"levels": [
			["2S", ["FIRST BURROW ON THIS", "ROAD STAYS VISIBLE", "FOR 2S."]],
			["3S", ["FIRST BURROW ON THIS", "ROAD STAYS VISIBLE", "FOR 3S."]],
			["4S", ["FIRST BURROW ON THIS", "ROAD STAYS VISIBLE", "FOR 4S."]],
		]},
	{"name": "CINDER CAP", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "BURN", "training": false, "stat": "TRANSFER",
		"levels": [
			["40%", ["ON KILL PASS 40% OF", "LEFTOVER BURN TO THE", "NEXT FOE."]],
			["60%", ["ON KILL PASS 60% OF", "LEFTOVER BURN TO THE", "NEXT FOE."]],
			["80%", ["ON KILL PASS 80% OF", "LEFTOVER BURN TO THE", "NEXT FOE."]],
		]},
	{"name": "ROOT LOOP", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "CONTROL", "training": false, "stat": "ROOT",
		"levels": [
			["0.5S", ["ROOT EACH RUNNER FOR", "0.5S ON FIRST", "CONTACT."]],
			["0.8S", ["ROOT EACH RUNNER FOR", "0.8S ON FIRST", "CONTACT."]],
			["1S", ["ROOT EACH RUNNER FOR", "1S ON FIRST CONTACT."]],
		]},
	{"name": "ACORN CAIRN", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "CROWDS", "training": false, "stat": "SLOW",
		"levels": [
			["18%", ["AT 4+ FOES SLOW THE", "LAST BY 18% FOR 3S.", "ONCE A WAVE."]],
			["24%", ["AT 4+ FOES SLOW THE", "LAST BY 24% FOR 3S.", "ONCE A WAVE."]],
			["30%", ["AT 4+ FOES SLOW THE", "LAST BY 30% FOR 3S.", "ONCE A WAVE."]],
		]},
	{"name": "SWIFT SCARF", "shelf": 0, "grade": 0, "marks": 2,
		"tag": "GATE", "training": false, "stat": "REACH",
		"levels": [
			["1", ["AT 4 GATE HEARTS OR", "LESS GAIN 1 REACH."]],
			["2", ["AT 4 GATE HEARTS OR", "LESS GAIN 2 REACH."]],
			["3", ["AT 4 GATE HEARTS OR", "LESS GAIN 3 REACH."]],
		]},
	{"name": "BRIAR BUD", "shelf": 0, "grade": 0, "marks": 3,
		"tag": "COUNTER", "training": false, "stat": "DAMAGE",
		"levels": [
			["25%", ["AFTER A FOE HEALS THE", "NEXT HIT GAINS 25%", "DAMAGE."]],
			["35%", ["AFTER A FOE HEALS THE", "NEXT HIT GAINS 35%", "DAMAGE."]],
			["45%", ["AFTER A FOE HEALS THE", "NEXT HIT GAINS 45%", "DAMAGE."]],
		]},
	{"name": "NEST HELM", "shelf": 0, "grade": 1, "marks": 4,
		"tag": "RESCUE", "training": false, "stat": "SPEED",
		"levels": [
			["24%", ["FIRST ESCAPE BOOSTS", "ROAD ATTACK SPEED BY", "24% FOR 6S."]],
			["36%", ["FIRST ESCAPE BOOSTS", "ROAD ATTACK SPEED BY", "36% FOR 6S."]],
		]},
	{"name": "LONE ACORN", "shelf": 0, "grade": 1, "marks": 4,
		"tag": "SOLO POST", "training": false, "stat": "DAMAGE",
		"levels": [
			["18%", ["DEAL +18% DAMAGE WHEN", "ALONE ON THIS ROAD."]],
			["26%", ["DEAL +26% DAMAGE WHEN", "ALONE ON THIS ROAD."]],
		]},
	{"name": "ORCHARD CUP", "shelf": 0, "grade": 2, "marks": 7,
		"tag": "GATE", "training": false, "stat": "BANKED",
		"levels": [
			["2", ["STORE UP TO 2 EXCESS", "HEALING AS GATE", "SHIELDS."]],
		]},
	{"name": "OWL TOTEM", "shelf": 0, "grade": 2, "marks": 7,
		"tag": "EAST POST", "training": false, "stat": "PULSE",
		"levels": [
			["75%", ["EVERY 3S HIT FOES", "PAST TILE 9 FOR 75%", "OF BASE HIT."]],
		]},
	{"name": "FOXFIRE HEART", "shelf": 0, "grade": 3, "marks": 9,
		"tag": "ATTACK", "training": false, "stat": "DAMAGE",
		"levels": [
			["45%", ["BASIC HITS GAIN 45%", "DAMAGE BUT LOSE 1", "REACH."]],
		]},
	{"name": "FORAGER PACK", "shelf": 0, "grade": 3, "marks": 10,
		"tag": "PLANNING", "training": false, "stat": "ECHOES",
		"levels": [
			["2", ["COPY THE FIRST 2", "COMMON POUCH ITEMS AT", "LEVEL 1."]],
		]},
	{"name": "LIME POUCH", "shelf": 1, "grade": 0, "marks": 2,
		"tag": "CONTROL", "training": false, "stat": "BREAK",
		"levels": [
			["8", ["BREAK 8 ARMOR FOR 3S", "ON SLOWED FOES."]],
			["11", ["BREAK 11 ARMOR FOR 3S", "ON SLOWED FOES."]],
			["14", ["BREAK 14 ARMOR FOR 3S", "ON SLOWED FOES."]],
		]},
	{"name": "CLAY PLATE", "shelf": 1, "grade": 0, "marks": 2,
		"tag": "MIDDLE POST", "training": false, "stat": "DAMAGE",
		"levels": [
			["9%", ["MIDDLE POSTS DEAL +9%", "TO ARMORED FOES."]],
			["13%", ["MIDDLE POSTS DEAL", "+13% TO ARMORED FOES."]],
			["17%", ["MIDDLE POSTS DEAL", "+17% TO ARMORED FOES."]],
		]},
	{"name": "MAGNET CLOGS", "shelf": 1, "grade": 0, "marks": 3,
		"tag": "CONTROL", "training": false, "stat": "DURATION",
		"levels": [
			["0.2S", ["ROOTS FROM THIS POST", "LAST 0.2S LONGER."]],
			["0.3S", ["ROOTS FROM THIS POST", "LAST 0.3S LONGER."]],
			["0.4S", ["ROOTS FROM THIS POST", "LAST 0.4S LONGER."]],
		]},
	{"name": "SKIPPING FLINT", "shelf": 1, "grade": 1, "marks": 4,
		"tag": "OVERKILL", "training": false, "stat": "TRANSFER",
		"levels": [
			["45%", ["SEND 45% OF EXCESS", "KILLING DAMAGE TO THE", "NEXT FOE."]],
			["65%", ["SEND 65% OF EXCESS", "KILLING DAMAGE TO THE", "NEXT FOE."]],
		]},
	{"name": "YEW STRING", "shelf": 1, "grade": 1, "marks": 5,
		"tag": "BOW", "training": false, "stat": "DAMAGE",
		"levels": [
			["38%", ["BOW HITS GAIN 38%", "DAMAGE BUT LOSE 20%", "SPEED."]],
			["52%", ["BOW HITS GAIN 52%", "DAMAGE BUT LOSE 20%", "SPEED."]],
		]},
	{"name": "CREST PENNANT", "shelf": 1, "grade": 1, "marks": 4,
		"tag": "FOCUS", "training": false, "stat": "MARK",
		"levels": [
			["14%", ["EVERY 6S MARK THE", "LEADER FOR +14%", "DAMAGE FOR 3S."]],
			["21%", ["EVERY 6S MARK THE", "LEADER FOR +21%", "DAMAGE FOR 3S."]],
		]},
	{"name": "CLOCK RUNE", "shelf": 1, "grade": 1, "marks": 5,
		"tag": "TIMED SKILL", "training": false, "stat": "COOLDOWN",
		"levels": [
			["18%", ["CUT COOLDOWN BY 18%", "BUT LOSE 10% HIT", "DAMAGE."]],
			["26%", ["CUT COOLDOWN BY 26%", "BUT LOSE 10% HIT", "DAMAGE."]],
		]},
	{"name": "TWIN FLARE", "shelf": 1, "grade": 1, "marks": 5,
		"tag": "ASSIST", "training": false, "stat": "ALLY HIT",
		"levels": [
			["65%", ["ON KILL A COLUMN ALLY", "FIRES FOR 65% HIT. 4S", "COOLDOWN."]],
			["90%", ["ON KILL A COLUMN ALLY", "FIRES FOR 90% HIT. 4S", "COOLDOWN."]],
		]},
	{"name": "THORN TARGE", "shelf": 1, "grade": 1, "marks": 4,
		"tag": "HEALING", "training": false, "stat": "REDUCTION",
		"levels": [
			["35%", ["REDUCE ENEMY HEALING", "BY 35% FOR 3S ON HIT."]],
			["55%", ["REDUCE ENEMY HEALING", "BY 55% FOR 3S ON HIT."]],
		]},
	{"name": "WIND BLADE", "shelf": 1, "grade": 1, "marks": 5,
		"tag": "REACH", "training": false, "stat": "DAMAGE",
		"levels": [
			["85%", ["IF IDLE FOR 3S HIT A", "DISTANT FOE FOR 85%", "BASE DAMAGE."]],
			["120%", ["IF IDLE FOR 3S HIT A", "DISTANT FOE FOR 120%", "BASE DAMAGE."]],
		]},
	{"name": "MOLE SPADE", "shelf": 1, "grade": 2, "marks": 7,
		"tag": "AMBUSH", "training": false, "stat": "DAMAGE",
		"levels": [
			["90%", ["FIRST HIT ON A", "REVEALED BURROW DEALS", "+90% DAMAGE."]],
		]},
	{"name": "STAG VISOR", "shelf": 1, "grade": 2, "marks": 7,
		"tag": "HUNT", "training": false, "stat": "DAMAGE",
		"levels": [
			["28%", ["FAVOR THE HIGHEST MAX", "HP FOE. DEAL +28% TO", "IT."]],
		]},
	{"name": "PIPER REED", "shelf": 1, "grade": 2, "marks": 6,
		"tag": "SILENCE", "training": false, "stat": "DURATION",
		"levels": [
			["4S", ["FIRST HIT ON EACH", "HEALER STOPS ITS", "HEALS FOR 4S."]],
		]},
	{"name": "KIN CHAIN", "shelf": 1, "grade": 3, "marks": 9,
		"tag": "TEAM", "training": false, "stat": "PER CLASS",
		"levels": [
			["7%", ["EACH CLASS HITTING A", "FOE ADDS 7% DAMAGE UP", "TO 28%."]],
		]},
	{"name": "GRANITE CUB", "shelf": 1, "grade": 3, "marks": 10,
		"tag": "GATE", "training": false, "stat": "POWER",
		"levels": [
			["110%", ["GATE HEALS CHARGE A", "110% PULSE FOR THE", "NEXT WAVE."]],
		]},
	{"name": "ELK SADDLE", "shelf": 1, "grade": 3, "marks": 9,
		"tag": "MOMENTUM", "training": false, "stat": "SPEED",
		"levels": [
			["35%", ["GAIN 35% SPEED AND 1", "REACH UNTIL THE FIRST", "ESCAPE."]],
		]},
	{"name": "WARD PRIMER", "shelf": 2, "grade": 0, "marks": 3,
		"tag": "WARD", "training": true, "stat": "BREAK",
		"levels": [
			["4", ["WARD HITS BREAK 4", "EXTRA ARMOR FOR 3S."]],
			["7", ["WARD HITS BREAK 7", "EXTRA ARMOR FOR 3S."]],
			["10", ["WARD HITS BREAK 10", "EXTRA ARMOR FOR 3S."]],
		]},
	{"name": "FLIGHT CHARTS", "shelf": 2, "grade": 0, "marks": 3,
		"tag": "BOW", "training": true, "stat": "SPEED",
		"levels": [
			["6%", ["BOW ATTACKS GAIN 6%", "SPEED."]],
			["10%", ["BOW ATTACKS GAIN 10%", "SPEED."]],
			["14%", ["BOW ATTACKS GAIN 14%", "SPEED."]],
		]},
	{"name": "PIKE LEDGER", "shelf": 2, "grade": 0, "marks": 3,
		"tag": "PIKE", "training": true, "stat": "DAMAGE",
		"levels": [
			["8%", ["PIKE DEALS +8% DAMAGE", "AGAINST RUNNERS."]],
			["12%", ["PIKE DEALS +12%", "DAMAGE AGAINST", "RUNNERS."]],
			["16%", ["PIKE DEALS +16%", "DAMAGE AGAINST", "RUNNERS."]],
		]},
	{"name": "EMBER PAGES", "shelf": 2, "grade": 0, "marks": 3,
		"tag": "SPARK", "training": true, "stat": "DAMAGE",
		"levels": [
			["6%", ["SPARK GAINS 6% HIT", "DAMAGE AND +1 PER", "BURN TICK."]],
			["9%", ["SPARK GAINS 9% HIT", "DAMAGE AND +1 PER", "BURN TICK."]],
			["12%", ["SPARK GAINS 12% HIT", "DAMAGE AND +1 PER", "BURN TICK."]],
		]},
	{"name": "TIDE ATLAS", "shelf": 2, "grade": 0, "marks": 3,
		"tag": "TIDE", "training": true, "stat": "DURATION",
		"levels": [
			["0.4S", ["TIDE SLOWS LAST 0.4S", "LONGER AND GAIN 3", "POINTS."]],
			["0.6S", ["TIDE SLOWS LAST 0.6S", "LONGER AND GAIN 3", "POINTS."]],
			["0.8S", ["TIDE SLOWS LAST 0.8S", "LONGER AND GAIN 3", "POINTS."]],
		]},
	{"name": "CHIME SCROLL", "shelf": 2, "grade": 0, "marks": 3,
		"tag": "BELL", "training": true, "stat": "SPEED",
		"levels": [
			["5%", ["BELL GIVES OTHER", "COLUMN ALLIES 5%", "ATTACK SPEED."]],
			["8%", ["BELL GIVES OTHER", "COLUMN ALLIES 8%", "ATTACK SPEED."]],
			["11%", ["BELL GIVES OTHER", "COLUMN ALLIES 11%", "ATTACK SPEED."]],
		]},
	{"name": "STONE CODEX", "shelf": 2, "grade": 1, "marks": 4,
		"tag": "WARD", "training": true, "stat": "PIERCE",
		"levels": [
			["20", ["WARD IGNORES 20 ARMOR", "FOR 6S AFTER FIRST", "CONTACT."]],
			["30", ["WARD IGNORES 30 ARMOR", "FOR 6S AFTER FIRST", "CONTACT."]],
		]},
	{"name": "VOLLEY FOLIO", "shelf": 2, "grade": 1, "marks": 4,
		"tag": "BOW", "training": true, "stat": "SPEED",
		"levels": [
			["60%", ["BOW GAINS 60% SPEED", "FOR 3S THEN RESTS 1S.", "REPEAT."]],
			["85%", ["BOW GAINS 85% SPEED", "FOR 3S THEN RESTS 1S.", "REPEAT."]],
		]},
	{"name": "NIGHT PACT", "shelf": 2, "grade": 1, "marks": 5,
		"tag": "TIMED SKILL", "training": false, "stat": "REFUND",
		"levels": [
			["35%", ["FIRST SKILL REFUNDS", "35% COOLDOWN. NEXT", "HIT IS HALVED."]],
			["50%", ["FIRST SKILL REFUNDS", "50% COOLDOWN. NEXT", "HIT IS HALVED."]],
		]},
	{"name": "SAND DIAL", "shelf": 2, "grade": 2, "marks": 7,
		"tag": "TIMED SKILL", "training": false, "stat": "REFUND",
		"levels": [
			["32%", ["SKILL KILLS REFUND", "32% COOLDOWN. ONCE", "PER 8S."]],
		]},
	{"name": "PEARL PEAR", "shelf": 2, "grade": 2, "marks": 6,
		"tag": "BURROWS", "training": false, "stat": "REVEAL",
		"levels": [
			["5S", ["REVEAL THIS ROAD FOR", "5S WHEN A BURROW", "HIDES. 8S GAP."]],
		]},
	{"name": "DUSK COWL", "shelf": 2, "grade": 2, "marks": 7,
		"tag": "ROADS", "training": false, "stat": "DURATION",
		"levels": [
			["5S", ["ON ROAD CLEAR COVER", "ADJACENT ROADS FOR", "5S."]],
		]},
	{"name": "ECHO STAMP", "shelf": 2, "grade": 3, "marks": 10,
		"tag": "TIMED SKILL", "training": false, "stat": "COOLDOWN",
		"levels": [
			["9S", ["ENEMY HEALING REPEATS", "YOUR LAST SKILL. 9S", "COOLDOWN."]],
		]},
	{"name": "BOG SCEPTER", "shelf": 2, "grade": 3, "marks": 9,
		"tag": "CONTROL", "training": false, "stat": "ROOT",
		"levels": [
			["1.5S", ["TIMED CASTS ROOT 3", "FOES FOR 1.5S. ONCE", "PER 7S."]],
		]},
	{"name": "POD AEGIS", "shelf": 2, "grade": 3, "marks": 8,
		"tag": "SPLITTERS", "training": false, "stat": "DAMAGE",
		"levels": [
			["130%", ["ON A SPLIT HIT BOTH", "FRAGMENTS FOR 130% OF", "BASE HIT."]],
		]},
	{"name": "WAYSTAR", "shelf": 2, "grade": 3, "marks": 10,
		"tag": "ROADS", "training": false, "stat": "DAMAGE",
		"levels": [
			["32%", ["DEAL +32% ACROSS", "ROADS. RINGS GRANT +1", "REACH."]],
		]},
]


static func matches_filter(item: Dictionary, tab: int) -> bool:
	if tab < SHELVES.size():
		return item.shelf == tab
	if tab == FILTERS.size() - 1:
		return item.training
	return item.grade == tab - SHELVES.size()


static func stock_start(stock_page: int) -> int:
	# The last page overlaps by two cards to keep all five spaces filled.
	return mini(stock_page * OFFERS, CATALOG.size() - OFFERS)
