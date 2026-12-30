extends "res://arena/trait_panel.gd"
## Shared, read-only inspection until the player chooses the next run's heirloom.
const Lodge := preload("res://arena/lodge.gd")
var lodge: Lodge
var showcase := 0
var lodge_return := ""


func _lodge_link() -> String:
	if lodge.blocked:
		return "LODGE / PROFILE UNREADABLE"
	if lodge.dirty:
		return "LODGE / UNSAVED - RETRY"
	var text := "H / WATCH LODGE     %d RENOWN" % lodge.total()
	if lodge.chosen >= 0:
		text += "     NEXT / " + Gear.CATALOG[lodge.chosen].name
	return text


func _lodge_report() -> void:
	var text := _lodge_link()
	var highlight := false
	if not lodge.blocked and not lodge.dirty and lodge.unlocked >= 0:
		highlight = true
		text = "HEIRLOOM UNLOCKED / %s    > WATCH LODGE" % Gear.CATALOG[lodge.unlocked].name
	_button("lodge", Rect2i(93, 333, 454, 24), text, JADE if highlight else PLUM, GOLD)


func _lodge_panel() -> void:
	panel(12, 8, 616, 342, PLUM, PAPER)
	star(31, 28)
	label("WATCH LODGE", 49, 24, GOLD, 2)
	label("RANK / " + lodge.title(), 205, 28, LIGHT)
	_button("back", Rect2i(516, 18, 95, 27), "< BACK")
	_lodge_meter()
	label("HEIRLOOMS  %02d / %d" % [lodge.count_open(), Lodge.ITEMS.size()], 30, 114, PAPER)
	label("CLASSIC COMMAND %d / 8  +1 AT 4 / 8 / 12 RENOWN" % lodge.command_limit(),
		307, 114, MINT)
	for i in Lodge.ITEMS.size():
		_keepsake(i)
	_detail_card()
	_loadout_bar()


func _lodge_meter() -> void:
	cut(27, 53, 586, 51, DARK)
	label("RENOWN  %02d / 72" % lodge.total(), 40, 63, GOLD)
	var width := 212
	box(40, 82, width, 7, RIM)
	var filled := roundi(width * lodge.total() / 72.0)
	if filled > 0:
		box(40, 82, filled, 7, GOLD)
		box(40, 82, filled, 2, PAPER)
	for n in [12, 30]:
		box(40 + roundi(width * n / 72.0), 80, 2, 11, LIGHT)
	label("BEST CLEARS    CLASSIC %02d/12  +  LONG WATCH %02d/60" % [
		lodge.classic, lodge.long_watch], 280, 63, MINT)
	var text := "START LV 1    /    LV 2 AT 12 RENOWN"
	if lodge.total() >= 12:
		text = "START UP TO LV 2    /    LV 3 AT 30 RENOWN"
	if lodge.total() >= 30:
		text = "ALL HEIRLOOMS START AT MAX LEVEL"
	label(text, 280, 83, MUTED)


func _keepsake(i: int) -> void:
	var id: int = Lodge.ITEMS[i]
	var x := 28 + i % 5 * 61
	var y := 129 + floori(i / 5.0) * 55
	var open := lodge.available(id)
	var active := id == lodge.chosen
	var color: Color = Gear.INKS[Gear.CATALOG[id].grade] if open else RIM
	var fill := JADE if active else PANEL if open else DARK
	panel(x, y, 57, 52, ACTIVE if i == showcase else fill, GOLD if i == showcase else color)
	if open or i == showcase:
		cell(ITEMS, id, x + 12, y + 4, 2)
	else:
		var source := Rect2(id % 9 * 16, floori(id / 9.0) * 16, 16, 16)
		draw_texture_rect_region(ITEMS, Rect2(x + 12, y + 4, 32, 32), source, Color("#957d96"))
	if active:
		star(x + 41, y + 6)
	var line := "LV %d" % lodge.level(id) if open else "%d REN" % Lodge.THRESHOLDS[i]
	center("NEXT" if active else line, x + 28, y + 38, GOLD if active else LIGHT if open else MUTED)
	_target("heir%d" % i, Rect2i(x, y, 57, 52))


func _detail_card() -> void:
	var id: int = Lodge.ITEMS[showcase]
	var entry: Dictionary = Gear.CATALOG[id]
	var color: Color = Gear.INKS[entry.grade]
	var threshold: int = Lodge.THRESHOLDS[showcase]
	var lv := lodge.level(id)
	panel(341, 111, 271, 179, DARK, color)
	panel(353, 122, 60, 59, PLUM, RIM)
	cell(ITEMS, id, 359, 127, 3)
	label(entry.name, 424, 127, LIGHT, 2)
	label("%s / LV %d OF %d" % [Gear.RARITIES[entry.grade], lv, Kit.maximum(id)],
		425, 151, color)
	var open := lodge.available(id)
	var state := "UNLOCKED" if open else "OPENS AT %d RENOWN" % threshold
	label(state, 425, 167, MINT if open else GOLD)
	_lines(Kit.effect(id, lv), 357, 194, 39, LIGHT)
	var action := "USE ON NEXT RUN"
	if lodge.chosen == id:
		action = "SELECTED FOR NEW RUNS"
	elif not open:
		action = "NEED %d MORE RENOWN" % maxi(0, threshold - lodge.total())
	if lodge.blocked:
		action = "PROFILE UNAVAILABLE"
	_button("adopt", Rect2i(354, 244, 245, 34), action, JADE, MINT,
		open and lodge.chosen != id and not lodge.dirty)


func _loadout_bar() -> void:
	cut(27, 299, 586, 38, DARK)
	if lodge.blocked:
		label("PROFILE UNREADABLE / FILES PRESERVED. CHECK THE BACKUP BEFORE RESTARTING.", 39, 314, CORAL)
		return
	if lodge.dirty:
		label("LODGE SAVE FAILED / LAST CHOICE KEPT", 39, 314, CORAL)
		_button("retry_save", Rect2i(501, 303, 107, 31), "RETRY SAVE")
		return
	var pick := "NO HEIRLOOM"
	if lodge.chosen >= 0:
		pick = "%s LV %d" % [Gear.CATALOG[lodge.chosen].name, lodge.level(lodge.chosen)]
	label("NEXT RUN / " + pick, 39, 306, GOLD)
	var detail := "ONE FREE ITEM ON YOUR NEW WARD. CURRENT RUNS STAY AS THEY ARE."
	if lodge.recovered:
		detail = "RECOVERED FROM THE PREVIOUS LODGE SAVE."
	label(detail, 39, 321, MUTED)
	_button("clear_pick", Rect2i(495, 303, 112, 31), "CLEAR CHOICE",
		PANEL, RIM, lodge.chosen >= 0)
