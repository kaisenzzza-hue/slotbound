extends RefCounted
## Core IDs index both the catalogue and its eight-column artwork.
## Only formation eligibility is evaluated. Timing and damage are display data.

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
const NEEDS := {
	"WEST": "FILL A WEST POST",
	"EAST": "FILL AN EAST POST",
	"ROAD_PAIR": "PUT TWO UNITS ON ONE ROAD",
	"RING": "FILL THE MIDDLE COLUMN",
	"RELAY": "FILL AN EAST POST",
	"ALL": "DEPLOY A UNIT",
	"TRIO": "MIX 3 CLASSES IN ONE COLUMN",
	"PUPIL": "PAIR U1 AND A COLUMN ALLY",
	"DRY": "DEPLOY A NON-TIDE UNIT",
	"FULL_ROAD": "FILL ALL POSTS ON A ROAD",
	"MIDDLE": "FILL A MIDDLE POST",
	"SOLO": "LEAVE ONE UNIT ON A ROAD",
	"ENDS": "FILL BOTH ENDS OF A ROAD",
	"BRACKET": "FILL ALL POSTS ON A ROAD",
	"OUTER_ROAD": "USE A NORTH OR SOUTH POST",
	"CORNER": "PLACE A UNIT IN A CORNER",
	"CENTER": "FILL THE CENTER POST",
	"GAP": "FILL ENDS AND CLEAR MIDDLE",
	"FRONT_PAIR": "FILL WEST AND MIDDLE ON A ROAD",
	"OUTSIDE": "FILL AN OUTER COLUMN",
	"RING_PAIR": "FILL 2 MIDDLE COLUMN POSTS",
	"RING_FULL": "FILL THE MIDDLE COLUMN",
	"REPEAT": "PAIR BOWS OR WARDS ON A ROAD",
	"RANK_ONE": "DEPLOY ANY UNIT EXCEPT U1",
	"NEAR_WARD": "PAIR A WARD AND A ROAD ALLY",
	"MASTER": "DEPLOY U1 FROM THE BENCH",
	"RAIN": "PAIR TIDE AND A COLUMN ALLY",
	"SOLO_COL": "LEAVE ONE UNIT IN A COLUMN",
	"SPARK": "DEPLOY SPARK",
	"PAIR_ROLES": "PAIR BOW AND PIKE ON A ROAD",
	"WITH_BELL": "PAIR BELL AND A COLUMN ALLY",
	"FULL_COL": "FILL A COLUMN",
	"SIX": "DEPLOY ALL 6 CLASSES",
}


static func matches_filter(core: Dictionary, tab: int) -> bool:
	if tab < FAMILIES.size():
		return core.family == tab
	return core.grade == tab - FAMILIES.size()


static func _roles(units: Array, roles: Array) -> Array:
	var found := []
	for unit in units:
		if unit >= 0 and not found.has(roles[unit]):
			found.append(roles[unit])
	return found


static func _count_role(units: Array, roles: Array, which: int) -> int:
	var count := 0
	for unit in units:
		if unit >= 0 and roles[unit] == which:
			count += 1
	return count


# In this fixture only U1 has rank 3. The bell rings in the middle column.
static func benefits(id: int, index: int, seats: Array, roles: Array) -> bool:
	if index < 0 or index >= 9 or seats[index] < 0:
		return false
	var unit: int = seats[index]
	var role: int = roles[unit]
	var col := index % 3
	var road := seats.slice(index - col, index - col + 3)
	var column := [seats[col], seats[col + 3], seats[col + 6]]
	var eligible := false
	match CATALOG[id].target:
		"WEST":
			eligible = col == 0
		"EAST":
			eligible = col == 2
		"ROAD_PAIR":
			eligible = road.count(-1) == 1
		"RING":
			eligible = col == 1
		"RELAY":
			eligible = col == 2
		"ALL":
			eligible = true
		"TRIO":
			eligible = _roles(column, roles).size() == 3
		"PUPIL":
			eligible = column.has(0) and unit != 0
		"DRY":
			eligible = role != TIDE
		"FULL_ROAD":
			eligible = not road.has(-1)
		"MIDDLE":
			eligible = col == 1
		"SOLO":
			eligible = road.count(-1) == 2
		"ENDS":
			eligible = col != 1 and road[0] >= 0 and road[2] >= 0
		"BRACKET":
			eligible = col == 1 and not road.has(-1)
		"OUTER_ROAD":
			eligible = index < 3 or index >= 6
		"CORNER":
			eligible = index in [0, 2, 6, 8]
		"CENTER":
			eligible = index == 4
		"GAP":
			eligible = col != 1 and road[1] < 0 and road.count(-1) == 1
		"FRONT_PAIR":
			eligible = col != 2 and road[0] >= 0 and road[1] >= 0
		"OUTSIDE":
			eligible = col != 1
		"RING_PAIR":
			eligible = col == 1 and column.count(-1) <= 1
		"RING_FULL":
			eligible = col == 1 and not column.has(-1)
		"REPEAT":
			eligible = _count_role(road, roles, role) >= 2
		"RANK_ONE":
			eligible = unit != 0
		"NEAR_WARD":
			eligible = _count_role(road, roles, WARD) > int(role == WARD)
		"MASTER":
			eligible = unit == 0
		"RAIN":
			eligible = _count_role(column, roles, TIDE) > int(role == TIDE)
		"SOLO_COL":
			eligible = column.count(-1) == 2
		"SPARK":
			eligible = role == SPARK
		"PAIR_ROLES":
			eligible = (role in [BOW, PIKE] and _roles(road, roles).has(BOW)
				and _roles(road, roles).has(PIKE))
		"WITH_BELL":
			eligible = _count_role(column, roles, BELL) > int(role == BELL)
		"FULL_COL":
			eligible = not column.has(-1)
		"SIX":
			eligible = _roles(seats.slice(0, 9), roles).size() == 6
	return eligible


static func count_posts(id: int, seats: Array, roles: Array) -> int:
	var count := 0
	for index in 9:
		if benefits(id, index, seats, roles):
			count += 1
	return count
