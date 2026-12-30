extends RefCounted
## All authored encounter IDs use the Preview's one-based E numbers.
const Book := preload("res://game/wave_book.gd")
const OPENING_GAP := 7
const RULES := {
	4: "RELEASES TWO PIPLETS WHERE IT FALLS.",
	5: "A FAST FRAGMENT RELEASED WHEN A PODMOTHER FALLS.",
	7: "BURROWS FROM 0.7 TO 2.3S. BURN AND REVEAL STILL WORK.",
	9: "AT HALF HP SHEDS ARMOR, RESTS 2S, THEN CHARGES.",
	10: "AT 70% AND 35% HP BLINKS NORTH THEN SOUTH. RESTS 1S.",
	11: "AT 70% AND 35% HP STOPS 2S AND CALLS TWO FLEETFINS.",
	12: "AT TILE 6 GAINS 0.5 SPEED FOR 2S.",
	13: "AT TILE 4 THE NEAREST DEFENDER LOSES 24 PX REACH FOR 3S.",
	14: "AT HALF HP GIVES TWO FOLLOWERS IN ITS ROW 20 ARMOR FOR 3S.",
	19: "IGNORES ITS FIRST DIRECT HIT. SPLASH BYPASSES THE WING.",
	21: "AT TILES 4 AND 8 IT RELEASES A WICKWING WHERE IT STANDS.",
	22: "AT TILE 6 DELAYS THE MIDDLE GROUP BY 0.6S.",
	26: "EVERY 4S THE NEAREST DEFENDER ATTACKS 40% SLOWER FOR 3S.",
	37: "EVERY 6S STUNS THE STRONGEST ALLY FOR 1S. THEIR NEXT HIT HEALS THE SULTAN FOR 18.",
	38: "HEALS 35 HP PER ALLY IN THE EAST, MIDDLE AND WEST GROUPS ON TILES 3, 6 AND 9.",
	39: "HALVES SLOWS ON WATER. TILES 4-7 OR 3-9 DURING FLOOD.",
	42: "AT TILE 5 FOES IN A 90 PX STRIP TO THE WEST TAKE 25% LESS BASIC DAMAGE FOR 2S.",
	45: "EVERY THIRD DIRECT HIT MAKES THE NEAREST ALLY ATTACK 20% SLOWER FOR 2S.",
	48: "AT HALF HP FLOODS TILES 3-9 FOR 5S. BUFFS SKATERS AND GUARDS.",
	49: "AT TILES 4 AND 7 THE MIDDLE GROUP TAKES 0.3S EXTRA PER SHOT FOR 2S.",
	55: "AT TILE 5 THE STRONGEST ALLY FOCUSES THIS FOE FOR 2S IF IN REACH.",
	56: "AT 60% HP LEAPS 45 PX TOWARD THE NEAREST ALLY.",
	58: "AT TILES 4 AND 8 THE CLOSEST ALLY LOSES FORM SKILLS FOR 2S. BASICS CONTINUE.",
	59: "AT HALF HP SUMMONS ONE COAL POP ON THE EAST EDGE OF ITS ROW.",
	64: "AT 65% AND 30% HP SUMMONS ONE COAL POP IN EACH ROW AND GAINS 20 ARMOR FOR 3S.",
	75: "EVERY 3S FLIPS 45% RESISTANCE BETWEEN BASIC AND SKILL DAMAGE.",
	77: "AT TILES 4 AND 8 IT FREEZES ALL BUT THE EASTERNMOST ALLY PER ROW FOR 2S. BURNS CONTINUE.",
}
const ADVICE := {
	9: "STRIP ARMOR EARLY. BURST DURING THE PAUSE.",
	10: "COVER BOTH FLANKS. SPREAD OUT BEFORE EACH BLINK.",
	11: "LEAVE A GUARD FOR THE FLEETFINS ON EACH FLANK.",
	15: "SLOW IT IN FLIGHT. ROOT IT AFTER LANDING.",
	56: "PROTECT YOUR BACK LINE BEFORE ITS LEAP.",
	75: "MIX BASICS, TIMED SKILLS AND BURNS.",
	77: "KEEP ONE RELIABLE ATTACKER EAST IN EACH ROW.",
}
const REGIONS := ["WATCH", "GROTTO", "DUNES", "FEN", "KILN", "VEIL"]
const NAMES := ["BELLWOOD WATCH", "CHIME GROTTO", "SAFFRON DUNES", "MIRROR FEN",
	"COPPER KILN", "AURORA VEIL"]
# Watch keeps its original timing. The other routes send staggered pairs.
const PACKS := [
	[],
	[
		[15, 17], [16, 15, 15], [17, 17, 16, 18], [25, 19, 17],
		[19, 18, 20, 15], [21, 16, 20], [23, 17, 22, 18], [26, 19, 21],
		[24, 15, 16, 20, 22], [23, 19, 24, 15], [22, 24, 17, 20, 15], [27, 21, 23]
	],
	[
		[28, 28], [29, 28, 29], [30, 29, 29], [36, 31, 28],
		[32, 29, 30], [33, 30, 31], [34, 32, 31, 34], [37, 28, 29],
		[35, 31, 33, 34], [35, 30, 32, 30], [34, 32, 35, 32], [38, 33, 28, 28]
	],
	[
		[39, 40], [41, 39], [42, 40, 41], [49, 40, 40],
		[44, 39, 43, 42], [45, 46, 44], [47, 45, 40, 43], [50, 39, 42, 44],
		[48, 39, 43, 44, 46], [42, 45, 39, 44], [48, 44, 47, 46], [51, 45, 43, 43]
	],
	[
		[52, 52], [53, 52], [54, 53, 55], [62, 54, 52],
		[56, 53, 55], [57, 58, 54, 52], [59, 56, 53, 52], [63, 60, 55],
		[61, 52, 58, 59], [60, 58, 56, 55], [61, 57, 57, 60], [64, 59, 56]
	],
	[
		[65, 65], [66, 65], [67, 66], [75, 65, 68],
		[69, 67, 66], [70, 68, 71], [72, 71, 67], [76, 65, 65],
		[72, 68, 66, 74], [69, 67, 71, 73], [72, 71, 74, 69], [77, 70, 73]
	]
]
# Bellwood attacks (hit points, interval in seconds, reach in pixels). No escape costs.
const ATTACK := [
	[6,1.15,28], [5,0.84,27], [10,1.4,30], [6,1.1,28], [3,0.9,27],
	[5,1.6,85], [9,1.1,29], [14,1.5,30], [17,1.4,33], [15,1.2,94], [22,1.25,38],
	[6,0.9,28], [8,1.3,72], [11,1.4,36],
	[4,1.05,32], [6,1.3,72], [5,1.2,29], [7,1.15,30], [6,1.1,47], [8,1.35,82],
	[7,1.5,60], [10,1.5,86], [13,1.35,32], [12,1.25,32],
	[15,1.35,37], [16,1.35,85], [22,1.4,90],
	[5,0.88,28], [7,1.4,100], [9,1.3,32], [8,1.1,30], [11,1.3,31], [13,1.4,33],
	[10,1.2,83], [13,1.4,50], [17,1.3,44], [18,1.45,85], [25,1.5,44],
	[5,1.0,30], [7,1.3,30], [9,1.2,52], [9,1.3,60], [7,0.86,29], [11,1.4,31],
	[14,1.35,33], [9,1.35,78], [12,1.1,32], [15,1.45,64],
	[17,1.4,64], [16,1.15,87], [26,1.35,45],
	[6,1.1,30], [8,1.2,32], [8,1.15,42], [10,1.4,62], [12,1.25,34], [14,1.5,44],
	[13,1.2,34], [10,1.4,74], [13,1.55,86], [16,1.5,40],
	[19,1.4,39], [19,1.3,82], [28,1.55,49],
	[6,1.1,38], [9,1.35,98], [9,1.3,33], [12,1.3,31], [13,1.15,31], [11,1.3,75],
	[13,1.2,36], [16,1.4,34], [12,1.35,80], [16,1.4,48],
	[17,1.3,49], [20,1.4,92], [26,1.4,85]
]


static func schedule(region: int, number: int, legacy := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if region <= 0:
		out = Book.schedule(number)
		if region < 0:
			return out
		if number == 1 and not legacy:
			for arrival in out:
				arrival.second *= OPENING_GAP
		var reserve := {3: 12, 5: 13, 9: 14}
		if number in reserve:
			for entry in out:
				if entry.kind == (Book.POD if number == 9 else Book.PIP):
					entry.kind = reserve[number] - 1
					break
	else:
		for id in PACKS[region][number - 1]:
			out.append({"kind": id - 1, "second": floori(out.size() / 2.0) * 2})
	if number in [6, 10, 11]:
		out[0].elite = true
	return out


static func cell(kind: int) -> Rect2:
	return Rect2((kind % 11) * 32, floori(kind / 11.0) * 32, 32, 32)


static func rule(kind: int) -> String:
	return RULES.get(kind + 1, _adapt(" ".join(Book.profile(kind).rule)))


static func advice(kind: int) -> String:
	return ADVICE.get(kind + 1, _adapt(" ".join(Book.profile(kind).counter)))


static func _adapt(text: String) -> String:
	return text.replace("ROAD", "ROW").replace("POST", "ALLY").replace("ALLYS", "ALLIES").replace(
		"COLUMN", "GROUP").replace("GATE", "TEAM").replace("EXITS", "FLANKS")
