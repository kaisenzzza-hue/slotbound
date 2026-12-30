extends RefCounted
## IDs follow the Bellwood art atlas and original price list in reading order.
enum Id {
	JAY_FEATHER,
	BRASS_BELL,
	LEAF_GUARD,
	ROSE_TONIC,
	FIELD_NOTES,
	SPLIT_SHAFT,
	STONE_FILE,
	RIVER_GLASS,
	SHORT_FUSE,
	SIGNAL_FLAG,
	BRASS_COMPASS,
	GATE_KEY,
	ASH_SEAL,
	STILLWATER_INK,
	DAWN_LENS,
	BARK_GLOVE,
	HONEY_DROP,
	SHELL_BROOCH,
	FERN_VEST,
	MOSS_HOOD,
	CINDER_CAP,
	ROOT_LOOP,
	ACORN_CAIRN,
	SWIFT_SCARF,
	BRIAR_BUD,
	NEST_HELM,
	LONE_ACORN,
	ORCHARD_CUP,
	OWL_TOTEM,
	FOXFIRE_HEART,
	FORAGER_PACK,
	LIME_POUCH,
	CLAY_PLATE,
	MAGNET_CLOGS,
	SKIPPING_FLINT,
	YEW_STRING,
	CREST_PENNANT,
	CLOCK_RUNE,
	TWIN_FLARE,
	THORN_TARGE,
	WIND_BLADE,
	MOLE_SPADE,
	STAG_VISOR,
	PIPER_REED,
	KIN_CHAIN,
	GRANITE_CUB,
	ELK_SADDLE,
	WARD_PRIMER,
	FLIGHT_CHARTS,
	PIKE_LEDGER,
	EMBER_PAGES,
	TIDE_ATLAS,
	CHIME_SCROLL,
	STONE_CODEX,
	VOLLEY_FOLIO,
	NIGHT_PACT,
	SAND_DIAL,
	PEARL_PEAR,
	DUSK_COWL,
	ECHO_STAMP,
	BOG_SCEPTER,
	POD_AEGIS,
	WAYSTAR,
}
const Catalog := preload("res://ui/item_catalog.gd")
const Rules := preload("res://arena/rules.gd")
const ROLE := Rules.Role
const POUCH := 8
const SLOTS := 3

const CLASSES := {
	Id.JAY_FEATHER: ROLE.BOW, Id.YEW_STRING: ROLE.BOW, Id.WARD_PRIMER: ROLE.WARD,
	Id.FLIGHT_CHARTS: ROLE.BOW, Id.PIKE_LEDGER: ROLE.PIKE, Id.EMBER_PAGES: ROLE.SPARK,
	Id.TIDE_ATLAS: ROLE.TIDE, Id.CHIME_SCROLL: ROLE.BELL, Id.STONE_CODEX: ROLE.WARD,
	Id.VOLLEY_FOLIO: ROLE.BOW
}
const SINGLE_USE := [Id.LEAF_GUARD, Id.ROSE_TONIC, Id.HONEY_DROP]
# Terrain, timing and support effects that need a field-specific explanation.
const ARENA := {
	Id.JAY_FEATHER: "BOW GAINS @ REACH (@PX PX).",
	Id.BRASS_BELL: "NEARBY ALLIES GAIN 15% SPEED FOR 4S PLUS @.",
	Id.LEAF_GUARD: "BLOCK @ HITS THIS WAVE. SPENT ON FIRST BLOCK.",
	Id.ROSE_TONIC: "HEAL @HP HP AT HALF HEALTH OR LESS. SINGLE USE.",
	Id.RIVER_GLASS: "SLOWS FROM THIS WEARER LAST @ LONGER.",
	Id.SIGNAL_FLAG: "GAIN @ SPEED NEAR AN ALLY WITHIN 86 PX.",
	Id.GATE_KEY: "DEAL @ MORE TO ENEMIES PAST X 460.",
	Id.HONEY_DROP: "HEAL 26 HP AT @LIMIT% HP OR LESS. SINGLE USE.",
	Id.SHELL_BROOCH: "TAKING DAMAGE GIVES @ ATTACK SPEED FOR 5S.",
	Id.FERN_VEST: "HITS BREAK @ ARMOR FOR 2S.",
	Id.MOSS_HOOD: "FIRST BURROW REVEALS ALL MOLES FOR @.",
	Id.SWIFT_SCARF: "GAIN @ REACH (@PX PX) AT 40% HP OR LESS.",
	Id.NEST_HELM: "FIRST ALLY DOWN GIVES THE TEAM @ SPEED FOR 6S.",
	Id.LONE_ACORN: "DEAL @ MORE WITH NO ALLY WITHIN 86 PX.",
	Id.ORCHARD_CUP: "BANK OVERHEAL AS A SHIELD UP TO @ BANKS OF 12 HP.",
	Id.OWL_TOTEM: "EVERY 3S HIT ALL FOES PAST X 460 FOR @ OF BASE HIT.",
	Id.FORAGER_PACK: "COPY FIRST @ USABLE COMMON POUCH ITEMS AT LV 1.",
	Id.CLAY_PLATE: "DEAL @ MORE TO ARMORED FOES.",
	Id.MAGNET_CLOGS: "YOUR ROOTS LAST @ LONGER.",
	Id.CREST_PENNANT: "EVERY 6S MARK TOUGHEST FOE FOR @ MORE DAMAGE FOR 3S.",
	Id.CLOCK_RUNE: "CUT ATTACK INTERVAL BY @. LOSE 10% HIT DAMAGE.",
	Id.TWIN_FLARE: "ON KILL A NEARBY ALLY FIRES A @ HIT. 4S COOLDOWN.",
	Id.GRANITE_CUB: "ALLIED HEALING TRIGGERS A @ HIT. 4S COOLDOWN.",
	Id.ELK_SADDLE: "GAIN @ SPEED AND 24 PX REACH UNTIL AN ALLY FALLS.",
	Id.CHIME_SCROLL: "BELL GRANTS @ EXTRA ATTACK SPEED TO NEARBY ALLIES.",
	Id.NIGHT_PACT: "FIRST ATTACK REFUNDS @ COOLDOWN. NEXT HIT HALVED.",
	Id.SAND_DIAL: "KILLS REFUND @ ATTACK COOLDOWN. ONCE PER 8S.",
	Id.PEARL_PEAR: "REVEAL ALL MOLES FOR @ WHEN ONE HIDES. 8S COOLDOWN.",
	Id.DUSK_COWL: "ON KILL GAIN 48 PX REACH FOR @.",
	Id.ECHO_STAMP: "ENEMY HEALING ECHOES YOUR LAST ATTACK. @ COOLDOWN.",
	Id.BOG_SCEPTER: "ON HIT ROOT 3 NON-BOSS FOES FOR @. 7S COOLDOWN.",
	Id.WAYSTAR: "GAIN 24 PX REACH. HITS FROM 86 PX OR MORE GAIN @.",
}


static func maximum(id: int) -> int:
	return Catalog.CATALOG[id].levels.size()


static func stat(id: int, level: int) -> String:
	return Catalog.CATALOG[id].levels[level - 1][0]


static func value(id: int, level: int) -> float:
	return stat(id, level).trim_suffix("S").trim_suffix("%").to_float()


static func effect(id: int, level: int) -> String:
	if not ARENA.has(id):
		return " ".join(Catalog.CATALOG[id].levels[level - 1][1])
	var text: String = ARENA[id]
	var n := int(value(id, level))
	text = text.replace("@PX", str(n * 24)).replace("@HP", str(n * 35))
	text = text.replace("@LIMIT", str(n * 10)).replace("@", stat(id, level))
	return text.replace("1 HITS", "1 HIT")


static func valid(id: int) -> bool:
	return id >= 0 and id < Catalog.CATALOG.size()


static func allowed(id: int, role: int) -> bool:
	return valid(id) and CLASSES.get(id, role) == role


static func cross_training(id: int, unit: Dictionary) -> bool:
	const Traits := preload("res://arena/traits.gd")
	return id >= Id.WARD_PRIMER and id <= Id.CHIME_SCROLL and (
		Traits.values(unit).has(Traits.Id.CRAFTS))


static func cost(id: int) -> int:
	return Catalog.CATALOG[id].marks


static func resolve(gear: Array, pouch: Array, role: int) -> Array:
	var result := gear.duplicate()
	if result.has(Id.FORAGER_PACK):
		for id in pouch:
			if result.size() >= gear.size() + int(value(Id.FORAGER_PACK, 1)):
				break
			if Catalog.CATALOG[id].grade == 0 and allowed(id, role):
				result.append(id)
	return result
