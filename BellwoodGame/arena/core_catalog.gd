extends RefCounted
## Core IDs index both the catalogue and its eight-column artwork.
## Keep Preview metadata intact. FIELD describes the live open-field equivalents.

enum Id {
	LONG_BRIDGE, # 1
	LAST_CROSSING, # 2
	OPEN_CHANNEL, # 3
	SECOND_ECHO, # 4
	RELAY, # 5
	QUIET_HOUR, # 6
	MIXED_LINE, # 7
	APPRENTICES, # 8
	COLD_FRONT, # 9
	RIDGE_FIRE, # 10
	TRAIL_LANTERN, # 11
	BRIAR_TURN, # 12
	FORD_STONE, # 13
	TWIN_PINES, # 14
	ARCH_KEEPER, # 15
	TIMBER_RUN, # 16
	RISING_MIST, # 17
	THORN_BEND, # 18
	MILL_WHEEL, # 19
	CLOVER_FORD, # 20
	SUN_CAUSEWAY, # 21
	BRAMBLE_MARCH, # 22
	DOUBLE_CHIME, # 23
	STILL_BRASS, # 24
	REED_SPRING, # 25
	TWIN_HAMMERS, # 26
	AFTERTONE, # 27
	TORCH_SONG, # 28
	ROUNDELAY, # 29
	GILT_NOTE, # 30
	BEACON_WICK, # 31
	IRON_PEAL, # 32
	ASH_CHORUS, # 33
	SHELL_CHOIR, # 34
	CROWN_TOLL, # 35
	MIRROR_BUD, # 36
	SCOUT_PACT, # 37
	ROOT_SCHOOL, # 38
	OLD_OAK, # 39
	SEED_CIRCLE, # 40
	SIXTH_VERSE, # 41
	AMBER_RESERVE, # 42
	SPORESONG, # 43
	FIRST_LIGHT, # 44
	FORGE_PACT, # 45
	WICK_KEEPER, # 46
	SEED_BURST, # 47
	WILD_CONCORD, # 48
}

const FAMILIES := ["ROAD", "BELL", "TEAM"]
const FILTERS := ["ROAD", "BELL", "TEAM", "COMMON", "UNCOMMON", "RARE", "LEGENDARY"]
const BOW := 0
const PIKE := 1
const WARD := 2
const SPARK := 3
const TIDE := 4
const BELL := 5
const CATALOG := [
	{"name": "LONG BRIDGE", "family": 0, "grade": 0, "target": "WEST",
		"stat": "+1 REACH", "trigger": "TOWARD THE GATE",
		"effect": ["WEST POSTS REACH ONE TILE",
			"FARTHER TOWARD THE GATE."]},
	{"name": "LAST CROSSING", "family": 0, "grade": 1, "target": "EAST",
		"stat": "+25% DAMAGE", "trigger": "PAST TILE 9",
		"effect": ["EAST POSTS DEAL 25% MORE DAMAGE",
			"TO ENEMIES BEYOND TILE 9."]},
	{"name": "OPEN CHANNEL", "family": 0, "grade": 0, "target": "ROAD_PAIR",
		"stat": "+15% SPEED", "trigger": "EXACTLY TWO POSTS",
		"effect": ["BOTH UNITS ON A ROAD WITH EXACTLY",
			"TWO DEFENDERS ATTACK 15% FASTER."]},
	{"name": "SECOND ECHO", "family": 1, "grade": 1, "target": "RING",
		"stat": "+30% DAMAGE", "trigger": "LAST 2S OF RING",
		"effect": ["THE RINGING COLUMN DEALS 30% MORE",
			"DAMAGE IN THE FINAL 2S OF THE RING."]},
	{"name": "RELAY", "family": 1, "grade": 2, "target": "RELAY",
		"stat": "2S COVERAGE", "trigger": "AFTER THE RING",
		"effect": ["WHEN A RING ENDS THE NEXT COLUMN EAST",
			"COVERS ALL ROADS FOR 2S. EAST WRAPS WEST."]},
	{"name": "QUIET HOUR", "family": 1, "grade": 0, "target": "ALL",
		"stat": "+10% DAMAGE", "trigger": "BEFORE THE RING",
		"effect": ["ALL UNITS DEAL 10% MORE DAMAGE",
			"UNTIL THE FIRST RING OF THE WAVE."]},
	{"name": "MIXED LINE", "family": 2, "grade": 1, "target": "TRIO",
		"stat": "+15% DAMAGE", "trigger": "THREE CLASSES",
		"effect": ["THREE DIFFERENT CLASSES IN ONE COLUMN",
			"GIVE ALL THREE 15% MORE DAMAGE."]},
	{"name": "APPRENTICES", "family": 2, "grade": 1, "target": "PUPIL",
		"stat": "+25% SPEED", "trigger": "MENTOR IN COLUMN",
		"effect": ["RANK 1 UNITS SHARING A COLUMN",
			"WITH A RANK 3 UNIT ATTACK 25% FASTER."]},
	{"name": "COLD FRONT", "family": 2, "grade": 0, "target": "DRY",
		"stat": "+15% DAMAGE", "trigger": "SLOWED TARGET",
		"effect": ["NON-TIDE UNITS DEAL 15% MORE",
			"DAMAGE TO SLOWED TARGETS."]},
	{"name": "RIDGE FIRE", "family": 0, "grade": 0, "target": "FULL_ROAD",
		"stat": "35% SPLASH", "trigger": "EVERY FOURTH HIT",
		"effect": ["ON A FULL ROAD EVERY FOURTH",
			"HIT SPLASHES 35% WITHIN ONE TILE."]},
	{"name": "TRAIL LANTERN", "family": 0, "grade": 0, "target": "MIDDLE",
		"stat": "3S REVEAL", "trigger": "BURROW HIDES",
		"effect": ["MIDDLE POSTS REVEAL BURROWERS FOR 3S",
			"WHEN THEY FIRST HIDE ON THAT ROAD."]},
	{"name": "BRIAR TURN", "family": 0, "grade": 0, "target": "EAST",
		"stat": "30% SLOW", "trigger": "FIRST RUNNER HIT",
		"effect": ["EAST POSTS SLOW EACH RUNNER",
			"BY 30% FOR 2S ON THEIR FIRST HIT."]},
	{"name": "FORD STONE", "family": 0, "grade": 0, "target": "SOLO",
		"stat": "+12 PIERCE", "trigger": "ALONE ON ROAD",
		"effect": ["A DEFENDER ALONE ON ITS ROAD",
			"IGNORES 12 ARMOR POINTS."]},
	{"name": "TWIN PINES", "family": 0, "grade": 1, "target": "ENDS",
		"stat": "+22% SPEED", "trigger": "BOTH ENDS STAFFED",
		"effect": ["WEST AND EAST POSTS ON THE SAME ROAD",
			"ATTACK 22% FASTER WHEN BOTH ARE HELD."]},
	{"name": "ARCH KEEPER", "family": 0, "grade": 1, "target": "BRACKET",
		"stat": "+1 REACH", "trigger": "BETWEEN ALLIES",
		"effect": ["A MIDDLE POST FLANKED BY TWO ALLIES",
			"GAINS ONE TILE OF REACH BOTH WAYS."]},
	{"name": "TIMBER RUN", "family": 0, "grade": 1, "target": "WEST",
		"stat": "65% PIERCE", "trigger": "AFTER A DEFEAT",
		"effect": ["AFTER A KILL THE NEXT WEST POST",
			"HIT PIERCES TWO TRAILING FOES FOR 65%."]},
	{"name": "RISING MIST", "family": 0, "grade": 1, "target": "OUTER_ROAD",
		"stat": "+18% DAMAGE", "trigger": "NORTH OR SOUTH",
		"effect": ["NORTH AND SOUTH POSTS DEAL 18% MORE",
			"DAMAGE TO TARGETS BELOW HALF HEALTH."]},
	{"name": "THORN BEND", "family": 0, "grade": 2, "target": "CORNER",
		"stat": "1.5S ROOT", "trigger": "CORNER POSTS",
		"effect": ["CORNER POSTS ROOT THE FIRST",
			"RUNNER THEY HIT EVERY 5S FOR 1.5S."]},
	{"name": "MILL WHEEL", "family": 0, "grade": 2, "target": "CENTER",
		"stat": "4S SWEEP", "trigger": "EVERY 9S",
		"effect": ["EVERY 9S THE CENTER POST GAINS 2 TILES",
			"OF REACH AND COVERS ALL ROADS FOR 4S."]},
	{"name": "CLOVER FORD", "family": 0, "grade": 2, "target": "GAP",
		"stat": "+32% DAMAGE", "trigger": "EMPTY MIDDLE",
		"effect": ["WEST AND EAST POSTS GAIN 32% DAMAGE",
			"IF BOTH ARE HELD AND THE MIDDLE IS EMPTY."]},
	{"name": "SUN CAUSEWAY", "family": 0, "grade": 3, "target": "FULL_ROAD",
		"stat": "+40% DAMAGE", "trigger": "EVERY FIFTH HIT",
		"effect": ["EVERY FIFTH HIT ON A FULL ROAD GAINS",
			"40% DAMAGE AND IGNORES ALL ARMOR."]},
	{"name": "BRAMBLE MARCH", "family": 0, "grade": 3, "target": "FRONT_PAIR",
		"stat": "120% BURST", "trigger": "ONCE PER WAVE",
		"effect": ["WHEN FOUR FOES SHARE A ROAD THE WEST",
			"AND MIDDLE UNITS EACH HIT FOUR FOR 120%."]},
	{"name": "DOUBLE CHIME", "family": 1, "grade": 0, "target": "RING",
		"stat": "45% REPEAT", "trigger": "FIRST RING HIT",
		"effect": ["EACH RINGING UNIT REPEATS ITS FIRST",
			"HIT FOR 45% OF BASE DAMAGE."]},
	{"name": "STILL BRASS", "family": 1, "grade": 0, "target": "OUTSIDE",
		"stat": "+12% SPEED", "trigger": "DURING THE RING",
		"effect": ["COLUMNS OUTSIDE THE RING GAIN 12%",
			"ATTACK SPEED UNTIL IT ENDS."]},
	{"name": "REED SPRING", "family": 1, "grade": 0, "target": "RING",
		"stat": "35% SLOW", "trigger": "FIRST RING HIT",
		"effect": ["EACH RINGING UNIT SLOWS ITS",
			"FIRST TARGET BY 35% FOR 2S."]},
	{"name": "TWIN HAMMERS", "family": 1, "grade": 0, "target": "RING_PAIR",
		"stat": "+16% DAMAGE", "trigger": "PAIRED RING",
		"effect": ["IF TWO OR MORE POSTS RING TOGETHER THEY",
			"GAIN 16% DAMAGE DURING THE RING."]},
	{"name": "AFTERTONE", "family": 1, "grade": 1, "target": "RING",
		"stat": "+26% SPEED", "trigger": "AFTER THE RING",
		"effect": ["WHEN THE RING ENDS ITS UNITS",
			"ATTACK 26% FASTER FOR 4S."]},
	{"name": "TORCH SONG", "family": 1, "grade": 1, "target": "RING",
		"stat": "5 BURN/S", "trigger": "FIRST HIT PER FOE",
		"effect": ["EACH FOE FIRST HIT BY THE RINGING COLUMN",
			"BURNS FOR 5 DAMAGE PER SECOND FOR 3S."]},
	{"name": "ROUNDELAY", "family": 1, "grade": 1, "target": "RING_FULL",
		"stat": "+1.5S RING", "trigger": "FULL COLUMN",
		"effect": ["A RING ON A COLUMN WITH THREE",
			"OCCUPIED POSTS LASTS 1.5S LONGER."]},
	{"name": "GILT NOTE", "family": 1, "grade": 1, "target": "RING",
		"stat": "+20% MARK", "trigger": "FIRST HIT",
		"effect": ["EACH RINGING UNIT MARKS ITS FIRST",
			"VICTIM FOR 20% EXTRA DAMAGE FOR 4S."]},
	{"name": "BEACON WICK", "family": 1, "grade": 2, "target": "RING",
		"stat": "5S REVEAL", "trigger": "AT RING START",
		"effect": ["WHEN THE BELL RINGS REVEAL BURROWS",
			"ON ALL THREE ROADS FOR 5S."]},
	{"name": "IRON PEAL", "family": 1, "grade": 2, "target": "RING",
		"stat": "35 ARMOR BREAK", "trigger": "DURING THE RING",
		"effect": ["RINGING HITS BREAK 35 ARMOR FOR 4S.",
			"REPEATED HITS REFRESH THE BREAK."]},
	{"name": "ASH CHORUS", "family": 1, "grade": 2, "target": "RING",
		"stat": "70% SPLASH", "trigger": "BURNING TARGET",
		"effect": ["DURING A RING HITS ON BURNING FOES",
			"SPLASH 70% DAMAGE WITHIN TWO TILES."]},
	{"name": "SHELL CHOIR", "family": 1, "grade": 3, "target": "RING",
		"stat": "3S REPRISE", "trigger": "AFTER THE RING",
		"effect": ["THE CHOSEN COLUMN COVERS ALL ROADS",
			"AGAIN FOR 3S AFTER A 2S PAUSE."]},
	{"name": "CROWN TOLL", "family": 1, "grade": 3, "target": "RING",
		"stat": "+50% SPEED", "trigger": "FIRST 4S",
		"effect": ["FOR THE FIRST 4S OF A RING ITS UNITS",
			"GAIN 50% SPEED AND 20 ARMOR PIERCE."]},
	{"name": "MIRROR BUD", "family": 2, "grade": 0, "target": "REPEAT",
		"stat": "+14% SPEED", "trigger": "SAME CLASS PAIR",
		"effect": ["TWO UNITS OF THE SAME CLASS",
			"ON ONE ROAD BOTH ATTACK 14% FASTER."]},
	{"name": "SCOUT PACT", "family": 2, "grade": 0, "target": "RANK_ONE",
		"stat": "+8% DAMAGE", "trigger": "RANK 1",
		"effect": ["ALL DEPLOYED RANK 1 UNITS",
			"DEAL 8% MORE BASIC DAMAGE."]},
	{"name": "ROOT SCHOOL", "family": 2, "grade": 0, "target": "NEAR_WARD",
		"stat": "+10 PIERCE", "trigger": "WITH A WARD",
		"effect": ["OTHER UNITS ON A ROAD WITH",
			"A WARD IGNORE 10 ARMOR POINTS."]},
	{"name": "OLD OAK", "family": 2, "grade": 0, "target": "MASTER",
		"stat": "+1 REACH", "trigger": "RANK 3",
		"effect": ["RANK 3 DEFENDERS GAIN ONE TILE",
			"OF REACH IN BOTH DIRECTIONS."]},
	{"name": "SEED CIRCLE", "family": 2, "grade": 1, "target": "RAIN",
		"stat": "+18% SPEED", "trigger": "WITH A TIDE",
		"effect": ["OTHER UNITS IN A TIDE COLUMN",
			"ATTACK 18% FASTER AGAINST SLOWED FOES."]},
	{"name": "SIXTH VERSE", "family": 2, "grade": 1, "target": "ALL",
		"stat": "85% REPEAT", "trigger": "EVERY SIXTH HIT",
		"effect": ["EACH UNIT REPEATS EVERY SIXTH BASIC",
			"HIT FOR 85% OF BASE DAMAGE."]},
	{"name": "AMBER RESERVE", "family": 2, "grade": 1, "target": "SOLO_COL",
		"stat": "+24% DAMAGE", "trigger": "ALONE IN COLUMN",
		"effect": ["A UNIT ALONE IN ITS COLUMN DEALS",
			"24% MORE DAMAGE TO ARMORED FOES."]},
	{"name": "SPORESONG", "family": 2, "grade": 1, "target": "SPARK",
		"stat": "60% TRANSFER", "trigger": "BURNING KILL",
		"effect": ["SPARK KILLS TRANSFER 60% OF REMAINING",
			"BURN TO THE NEAREST FOE ON THAT ROAD."]},
	{"name": "FIRST LIGHT", "family": 2, "grade": 2, "target": "ALL",
		"stat": "+45% DAMAGE", "trigger": "WAVE OPENING",
		"effect": ["EACH UNIT GAINS 45% DAMAGE AND 15 PIERCE",
			"ON ITS FIRST HIT OF THE WAVE."]},
	{"name": "FORGE PACT", "family": 2, "grade": 2, "target": "PAIR_ROLES",
		"stat": "+28% DAMAGE", "trigger": "BOW AND PIKE",
		"effect": ["BOW AND PIKE ON THE SAME ROAD DEAL 28%",
			"MORE DAMAGE AGAINST THE SAME TARGET."]},
	{"name": "WICK KEEPER", "family": 2, "grade": 2, "target": "WITH_BELL",
		"stat": "20% REPEAT", "trigger": "WITH A BELL",
		"effect": ["OTHER UNITS IN A BELL COLUMN",
			"REPEAT BASIC HITS FOR 20% DAMAGE."]},
	{"name": "SEED BURST", "family": 2, "grade": 2, "target": "FULL_COL",
		"stat": "90% SPLASH", "trigger": "THIRD DEFEAT",
		"effect": ["EVERY THIRD KILL PER UNIT IN A FULL",
			"COLUMN SPLASHES 90% WITHIN TWO TILES."]},
	{"name": "WILD CONCORD", "family": 2, "grade": 3, "target": "SIX",
		"stat": "+30% DAMAGE", "trigger": "SIX CLASSES",
		"effect": ["WITH ALL SIX CLASSES DEPLOYED EVERY UNIT",
			"GAINS 30% DAMAGE AND 10 PIERCE."]},
]

const FIELD := [
	"WEST STARTERS GAIN 30 PX REACH IN ALL DIRECTIONS.",
	"EAST STARTERS DEAL 25% MORE DAMAGE BEYOND X 460 ON THE ENEMY SIDE.",
	"EXACTLY TWO IN A ROW ATTACK 15% FASTER.",
	"RINGING GROUP DEALS 30% MORE DAMAGE IN THE LAST 2S OF THE RING.",
	"NEXT GROUP EAST GAINS VERTICAL COVERAGE FOR 2S AFTER THE RING. EAST WRAPS WEST.",
	"ALL UNITS DEAL 10% MORE DAMAGE BEFORE THE RING.",
	"THREE DIFFERENT CLASSES IN A GROUP GIVE THAT GROUP 15% MORE DAMAGE.",
	"RANK 1 UNITS IN A RANK 3 ALLYS GROUP ATTACK 25% FASTER.",
	"NON-TIDE UNITS DEAL 15% MORE DAMAGE TO SLOWED FOES.",
	"EACH FOURTH HIT BY A UNIT IN A FULL ROW SPLASHES 35% WITHIN 30 PX.",
	"MIDDLE STARTERS REVEAL BURROWERS IN THEIR ROW FOR 3S ON FIRST HIDE.",
	"EAST STARTERS SLOW EACH RUNNER BY 30% FOR 2S ON FIRST CONTACT.",
	"A LONE UNIT IN A ROW IGNORES 12 ARMOR.",
	"WEST AND EAST STARTERS IN THE SAME ROW ATTACK 22% FASTER.",
	"A MIDDLE STARTER WITH BOTH ENDS OF ITS ROW OCCUPIED GAINS 30 PX REACH.",
	"AFTER A KILL THE NEXT WEST STARTER HIT PIERCES TWO FOES BEHIND FOR 65%.",
	"TOP AND BOTTOM STARTERS DEAL 18% MORE DAMAGE TO FOES BELOW HALF HP.",
	"CORNER STARTERS ROOT THE FIRST RUNNER HIT FOR 1.5S. COOLDOWN 5S.",
	"EVERY 9S CENTRAL STARTERS GAIN 60 PX REACH AND VERTICAL COVERAGE FOR 4S.",
	"WEST AND EAST STARTERS IN ONE ROW DEAL 32% MORE DAMAGE IF THE MIDDLE IS EMPTY.",
	"EACH FIFTH HIT BY A UNIT IN A FULL ROW DEALS 40% MORE AND IGNORES ALL ARMOR.",
	"ONCE PER WAVE WHEN FOUR FOES SHARE A ROW WITH WEST AND MIDDLE " +
		"STARTERS EACH OF THOSE STARTERS HITS FOUR FOR 120%.",
	"EACH RINGING UNIT REPEATS ITS FIRST RING HIT FOR 45%.",
	"UNITS OUTSIDE THE RINGING GROUP ATTACK 12% FASTER DURING THE RING.",
	"EACH RINGING UNIT SLOWS ITS FIRST VICTIM BY 35% FOR 2S.",
	"TWO OR MORE UNITS RINGING TOGETHER DEAL 16% MORE DAMAGE DURING THE RING.",
	"RINGING UNITS ATTACK 26% FASTER FOR 4S AFTER THE RING.",
	"EACH FOE FIRST HIT BY THE RINGING GROUP BURNS FOR 5 DAMAGE PER SECOND FOR 3S.",
	"RING LASTS 1.5S LONGER WITH THREE OR MORE STARTERS IN THE CHOSEN GROUP.",
	"EACH RINGING UNIT MARKS ITS FIRST VICTIM FOR 20% EXTRA DAMAGE FOR 4S.",
	"REVEAL ALL BURROWERS FOR 5S FROM RING START.",
	"RINGING HITS BREAK 35 ARMOR FOR 4S. REPEATED HITS REFRESH IT.",
	"DURING THE RING HITS BY RINGING UNITS ON BURNING FOES SPLASH 70% WITHIN 60 PX.",
	"RINGING GROUP REGAINS VERTICAL COVERAGE FOR 3S AFTER A 2S PAUSE.",
	"FIRST 4S OF RING GIVE RINGING UNITS 50% SPEED AND 20 ARMOR PIERCE.",
	"SAME-CLASS PARTNERS IN ONE ROW ATTACK 14% FASTER.",
	"RANK 1 UNITS DEAL 8% MORE BASIC DAMAGE.",
	"UNITS WITH A WARD ALLY IN THEIR ROW IGNORE 10 ARMOR.",
	"RANK 3 STARTERS GAIN 30 PX REACH.",
	"UNITS WITH A TIDE ALLY IN THEIR GROUP ATTACK 18% FASTER AGAINST SLOWED FOES.",
	"EVERY SIXTH BASIC HIT REPEATS FOR 85%.",
	"A LONE STARTER IN A GROUP DEALS 24% MORE DAMAGE TO ARMORED FOES.",
	"SPARK KILLS TRANSFER 60% OF PENDING BURN DAMAGE TO THE NEAREST FOE IN THE VICTIMS ROW.",
	"EACH UNIT GAINS 45% DAMAGE AND 15 PIERCE ON ITS FIRST HIT OF THE WAVE.",
	"BOW AND PIKE IN ONE ROW DEAL 28% MORE WHEN BOTH FOCUS THE SAME FOE.",
	"UNITS WITH A BELL ALLY IN THEIR GROUP REPEAT BASIC HITS FOR 20%.",
	"EACH THIRD KILL BY A UNIT IN A FULL GROUP SPLASHES 90% WITHIN 60 PX.",
	"WITH ALL SIX CLASSES DEPLOYED EVERY UNIT GAINS 30% DAMAGE AND 10 PIERCE.",
]
const GROUPS := ["WEST", "MID", "EAST"]
const GRADES := ["COMMON", "UNCOMMON", "RARE", "LEGENDARY"]
const OPEN := [3, 7]
const CHANGE := 11
const DEPLOY := preload("res://arena/rules.gd").DEPLOY


static func column(pos: Vector2) -> int:
	return clampi(floori(3 * (pos.x - DEPLOY.position.x) / DEPLOY.size.x), 0, 2)


static func row(pos: Vector2) -> int:
	return clampi(floori(3 * (pos.y - DEPLOY.position.y) / DEPLOY.size.y), 0, 2)


static func count(team: Array, group: int) -> int:
	var total := 0
	for u in team:
		if column(u.pos) == group:
			total += 1
	return total


# Only used for previews and recruitment. In battle the player chooses a group.
static func suggested(team: Array) -> int:
	var best := 1
	for g in [0, 2]:
		if count(team, g) > count(team, best):
			best = g
	return best


static func eligible(id: int, u: Dictionary, team: Array, ring: int) -> bool:
	if id < 0 or id >= CATALOG.size():
		return false
	var x := column(u.pos)
	var y := row(u.pos)
	var across := []
	var ends := []
	var group := []
	var classes := {}
	var distinct := {}
	var mentor := false
	for ally in team:
		if ally.role < 6:
			classes[ally.role] = true
		if row(ally.pos) == y:
			across.append(ally.role)
			ends.append(column(ally.pos))
		if column(ally.pos) == x:
			group.append(ally.role)
			distinct[ally.role] = true
			mentor = mentor or ally.rank == 3
	var paired := ends.has(0) and ends.has(2)
	var allowed := false
	match CATALOG[id].target:
		"WEST": allowed = x == 0
		"EAST": allowed = x == 2
		"MIDDLE": allowed = x == 1
		"ROAD_PAIR": allowed = across.size() == 2
		"RING": allowed = x == ring
		"RELAY": allowed = x == (ring + 1) % 3 and count(team, ring) > 0
		"ALL": allowed = true
		"TRIO": allowed = distinct.size() >= 3
		"PUPIL": allowed = u.rank == 1 and mentor
		"DRY": allowed = u.role != TIDE
		"FULL_ROAD": allowed = across.size() >= 3
		"SOLO": allowed = across.size() == 1
		"ENDS": allowed = x != 1 and paired
		"BRACKET": allowed = x == 1 and paired
		"OUTER_ROAD": allowed = y != 1
		"CORNER": allowed = x != 1 and y != 1
		"CENTER": allowed = x == 1 and y == 1
		"GAP": allowed = paired and not ends.has(1)
		"FRONT_PAIR": allowed = x != 2 and ends.has(0) and ends.has(1)
		"OUTSIDE": allowed = x != ring and count(team, ring) > 0
		"RING_PAIR": allowed = x == ring and group.size() >= 2
		"RING_FULL": allowed = x == ring and group.size() >= 3
		"REPEAT": allowed = across.count(u.role) >= 2
		"RANK_ONE": allowed = u.rank == 1
		"NEAR_WARD": allowed = across.count(WARD) > int(u.role == WARD)
		"MASTER": allowed = u.rank == 3
		"RAIN": allowed = group.count(TIDE) > int(u.role == TIDE)
		"SOLO_COL": allowed = group.size() == 1
		"SPARK": allowed = u.role == SPARK
		"PAIR_ROLES": allowed = u.role in [BOW, PIKE] and across.has(BOW) and across.has(PIKE)
		"WITH_BELL": allowed = group.count(BELL) > int(u.role == BELL)
		"FULL_COL": allowed = group.size() >= 3
		"SIX": allowed = classes.size() == 6
	return allowed


static func coverage(id: int, team: Array, ring: int) -> int:
	var total := 0
	for unit in team:
		if eligible(id, unit, team, ring):
			total += 1
	return total
