extends RefCounted
## Ephemeral, read-only catalog view over live definitions. IDs never depend on a filter.
const J := preload("res://arena/journal.gd")
const T := J.Team
const R := T.Rules
const G := T.Kit.Catalog
const TABS := ["FORMS", "BESTIARY", "ITEMS", "CORES", "FATE", "IMPRINTS", "TRAITS", "HONORS"]
const MODES := ["ALL", "FOUND", "MISSING"]
const BRANCH := ["BASE", "A2", "A3", "B2", "B3"]
const HINTS := [
	"FIELD THIS FORM", "MEET THIS FOE", "OWN THIS ITEM", "SOCKET THIS CORE",
	"FINISH THE QUEST", "INHERIT OR STUDY", "LEARN THIS TRAIT"
]
const PAGE := 12
var tab := 0
var state := 0
var grade := ""
var group := ""
var query := ""
var page := 0
var selected := -1
var variant := 0
var rows: Array[Dictionary] = []
var found: Array[int] = []
var grades: Array[String] = []
var groups: Array[String] = []
var unlocked := 0
var awards: Array[Dictionary] = []
var earned := 0
var journal: J


func _init(records: J, hall: J.Lodge) -> void:
	journal = records
	awards = records.honors(hall)
	earned = awards.filter(func(a): return a.earned).size()
	open(0)


func open(category: int) -> void:
	tab = category
	rows.clear()
	grades.assign([""])
	groups.assign([""])
	unlocked = 0
	var total := awards.size() if tab == J.HONORS else int(J.LIMITS[tab])
	for id in total:
		var row := _entry(id)
		row.id = id
		row.known = awards[id].earned if tab == J.HONORS else journal.seen[tab].has(id)
		unlocked += int(row.known)
		if row.grade not in grades:
			grades.append(row.grade)
		if row.group not in groups:
			groups.append(row.group)
		rows.append(row)
	reset()


func _entry(id: int) -> Dictionary:
	match tab:
		J.FORMS:
			var family := floori(id / 5.0)
			var tier := R.grade_of(family)
			var role := R.class_of(family)
			return _row(R.Roster.FAMILIES[family][id % 5], R.Roster.GRADES[tier],
				R.NAMES[role], R.Roster.COLORS[tier])
		J.FOES:
			var enemy := T.Book.profile(id)
			return _row(enemy, "BOSS" if enemy.boss else "REGULAR",
				T.Battle.Map.REGIONS[enemy.region], Color("#f5be67" if enemy.boss else "#89d8c7"))
		J.ITEMS:
			var item: Dictionary = G.CATALOG[id]
			return _row(item, G.RARITIES[item.grade], G.SHELVES[item.shelf], G.INKS[item.grade])
		J.CORES:
			var core: Dictionary = T.Cores.CATALOG[id]
			return _row(core, T.Cores.GRADES[core.grade], T.Cores.FAMILIES[core.family],
				G.INKS[core.grade])
	return _passive_entry(id)


func _passive_entry(id: int) -> Dictionary:
	match tab:
		J.STONES:
			var stone: Dictionary = T.Fate.CATALOG[id]
			return _row(stone, T.Fate.RARITIES[stone.grade], "DUE %02d" % stone.due,
				T.Fate.INKS[stone.grade])
		J.IMPRINTS:
			var mark: Dictionary = R.Seals.CATALOG[id]
			return _row(mark, R.Roster.GRADES[mark.grade], mark.source, R.Roster.COLORS[mark.grade])
		J.TRAITS:
			var badge: Dictionary = T.Traits.CATALOG[id]
			return _row(badge, T.Traits.RARITIES[badge.grade], badge.source, T.Traits.INKS[badge.grade])
	return _row(awards[id], "", "", Color("#ffd97d"))


func _row(data: Dictionary, rarity: String, section: String, color: Color) -> Dictionary:
	return {"name": data.name, "data": data, "grade": rarity, "group": section, "color": color}


static func stone_start(id: int) -> int:
	for chapter in T.Fate.CHAPTER_IDS.size():
		if id in T.Fate.CHAPTER_IDS[chapter]:
			return 1 + chapter * 4
	return -1


func reset() -> void:
	state = 0
	grade = ""
	group = ""
	query = ""
	filter()


func filter() -> void:
	found.clear()
	var term := query.strip_edges()
	for row in rows:
		if (grade != "" and grade != row.grade) or (group != "" and group != row.group):
			continue
		if state != 0 and (state == 1) != row.known:
			continue
		if term.is_empty() or row.name.contains(term):
			found.append(row.id)
	turn(0)


func turn(number: int) -> void:
	page = clampi(number, 0, maxi(0, pages() - 1))
	inspect(-1 if found.is_empty() else found[page * PAGE])


func pages() -> int:
	return ceili(found.size() / float(PAGE))


func inspect(id: int) -> void:
	selected = id
	variant = 0
	if id >= 0 and tab in [J.ITEMS, J.IMPRINTS, J.TRAITS]:
		variant = journal.seen[tab].get(id, 1) - 1


func cycle(key: String) -> void:
	match key:
		"rarity": grade = grades[(grades.find(grade) + 1) % grades.size()]
		"group": group = groups[(groups.find(group) + 1) % groups.size()]
		"found": state = (state + 1) % MODES.size()
	filter()


func branch(form: int) -> void:
	# Allow comparison with siblings even when a search only matches the current form.
	inspect(selected - selected % 5 + form)
	if selected in found:
		page = floori(found.find(selected) / float(PAGE))


func requirement() -> String:
	match selected % 5:
		0: return "BASE FORM / CHOOSE A OR B AT RANK 2."
		1, 3: return "COMBINE TWO BASE ALLIES OF THIS FAMILY."
		_: return "KEEP %s / ADD ANY RANK 2 OF THIS FAMILY." % rows[selected - 1].name
