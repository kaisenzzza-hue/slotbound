extends "res://arena/collection_panel.gd"
## Dialogs register a new input layer. Underlying field clicks cannot pass through.
const Fate := preload("res://arena/fate.gd")
const STONES := preload("res://art/fate-stones.png")


func _draw() -> void:
	targets.clear()
	_chrome()
	_frame()
	if modal == "shop":
		_inventory()
	elif team.battle != null:
		_live_team()
	elif selected > 0 and not team.get_unit(selected).is_empty():
		_unit_card(team.get_unit(selected))
	else:
		_recruitment()
	if modal == "shop":
		_shop()
		_strip()
		_tabs()
	else:
		_ribbon()
		if team.battle == null:
			_setup_field()
			_core_strip()
			_fate_tab()
		else:
			_battlefield()
			_live_cores()
		_tabs()
		_strip()
		if not modal.is_empty():
			targets.clear()
			box(0, 0, 640, 360, Color("#171022bf"))
			_overlay()
	if save_error:
		cut(228, 0, 350, 24, RUBY)
		center("SAVE UNAVAILABLE / CHECK RUN FILE", 403, 8, WHITE)
	_hint_line()
	_focus_trim()


func _overlay() -> void:
	match modal:
		"growth": _growth_screen()
		"collection": _book_panel()
		"settings": _settings_panel()
		"pause": _pause_menu()
		"reset": _restart_prompt()
		"details": _details()
		"audio":
			_audio_panel()
		"lodge":
			_lodge_panel()
		"traits":
			_traits_panel()
		"marks", "replace", "source":
			_marks_panel()
		"fate":
			_fate_panel()
		"claim":
			_prize()
		"cores":
			_core_panel()
		"combine":
			_combine()
		"report":
			_report()
			_lodge_report()
			_button("collection", Rect2i(561, 124, 78, 36), "J / GUIDE", PANEL, GOLD)
			if journal:
				cut(561, 101, 78, 20, DARK)
				center("%d/480" % journal.count(), 600, 107, MINT)
			_button("details", Rect2i(561, 166, 78, 36), "DETAILS >", JADE, MINT)
			_button("title", Rect2i(561, 207, 78, 34), "TITLE", PANEL, GOLD, not save_error)
		"intel":
			_scout()
		"rank":
			_rank()
		"stats":
			_stats()
		"retire", "home":
			_confirm()


func _stone(id: int, x: int, y: int, size_px := 32) -> void:
	var n: int = Fate.CATALOG[id].cell
	draw_texture_rect_region(STONES, Rect2(x, y, size_px, size_px),
		Rect2(n % 5 * 32, floori(n / 5.0) * 32, 32, 32))


func _fate_tab() -> void:
	var f := team.fate
	var active := f.pick >= 0
	var ready := team.wave in [1, 5, 9] and not active
	panel(180, 53, 29, 65, JADE if ready else PANEL, GOLD if ready else EDGE)
	_stone(f.pick if active else Fate.CHAPTER_IDS[Fate.chapter(team.wave)][0], 182, 58, 24)
	center("FATE", 194, 86, LIGHT)
	var note := "PICK" if ready else "-"
	if active:
		note = "%d/%d" % [f.progress, Fate.CATALOG[f.pick].goal]
	center(note, 194, 100, GOLD)
	_target("fate", Rect2i(180, 53, 29, 65))
	if not f.pending.is_empty():
		_button("claim", Rect2i(180, 125, 29, 34), "GIFT", JADE, GOLD)


func _fate_panel() -> void:
	var f := team.fate
	var chapter := Fate.chapter(team.wave)
	var open := team.wave in [1, 5, 9]
	var title := "PICK ONE BEFORE FIGHT / OPTIONAL" if open else "CHOICE LOCKED FOR THIS CHAPTER"
	_window("FATE / " + Book.chapter(team.wave), title)
	for i in 5:
		var id: int = Fate.CHAPTER_IDS[chapter][i]
		var data: Dictionary = Fate.CATALOG[id]
		var active := id == f.pick
		var y := 90 + i * 36
		panel(94, y, 452, 35, JADE if active else DARK, GOLD if active else RIM)
		_stone(id, 98, y + 2)
		label(data.name, 133, y + 7, Fate.INKS[data.grade])
		var text := "BY W%d" % data.due
		if active:
			text = "%d/%d W%d" % [f.progress, data.goal, data.due]
			if f.awards.has(id):
				text = "EARNED"
			elif team.wave > data.due:
				text = "EXPIRED"
		label(text, 133, y + 21, MINT if active else MUTED)
		label(Fate.TASK[id], 207, y + 7, WHITE)
		label(Fate.PRIZE[id], 207, y + 21, GOLD)
		if open:
			_target("track%d" % id, Rect2i(94, y, 452, 35))
	_button("back", Rect2i(105, 279, 188, 35), "< FIELD")
	if not f.pending.is_empty():
		_button("claim", Rect2i(303, 279, 232, 35), "COLLECT GIFT", JADE, GOLD)
	else:
		_button("skip", Rect2i(303, 279, 232, 35), "SKIP" if open else "LOCKED", PANEL, RIM,
			open and f.pick >= 0)


func _prize() -> void:
	var id := team.fate.pending[0]
	var is_item := id == Fate.Stone.MOSS_EYE
	var full := team.pouch.size() >= Kit.POUCH if is_item else team.fate_spaces() == 0
	var hint: String = "MAKE SPACE FIRST / GIFT WILL WAIT" if full else Fate.PRIZE[id]
	if not is_item and not full:
		hint += " / FIELD %d/%d" % [team.units.size(), team.field_limit()]
		if team.units.size() >= team.field_limit():
			hint += " / GUEST %d OF %d" % [Company.GUESTS + 1 - team.fate_spaces(), Company.GUESTS]
	_window("GIFT / " + Fate.CATALOG[id].name, hint)
	var picks := team.fate.choices(team)
	if picks.is_empty():
		center("ALL COMMON ITEMS OWNED", 320, 185, MINT)
	for i in picks.size():
		var n := picks[i]
		var x := 100 + (145 * i if is_item else 73 * (i % 6))
		var y := 136 if is_item else 100 + (i / 6) * 83
		var width := 140 if is_item else 70
		var mid := x + (width >> 1)
		panel(x, y, width, 80, DARK if full else PANEL, RIM if full else MINT)
		if is_item:
			cell(ITEMS, n, mid - 16, y + 11, 2)
			center(Gear.CATALOG[n].name, mid, y + 53, LIGHT)
		else:
			var form := team.fate.form(n)
			_portrait(n % 6, form, Vector2(mid, y + 22))
			center(Rules.NAMES[n % 6], mid, y + 45, TINT[n % 6])
			center(Rules.profile(n % 6, form).name, mid, y + 61, LIGHT)
		if not full:
			_target("gift%d" % n, Rect2i(x, y, width, 80))
	_button("back", Rect2i(104, 279, 431, 35), "KEEP FOR LATER")


func _window(title: String, subtitle: String) -> void:
	panel(81, 28, 478, 303, PLUM, PAPER)
	var tint := GOLD
	if title in ["WATCH COMPLETE", "LONG WATCH COMPLETE", "WAVE CLEARED", "REGION CLEARED"]:
		tint = FOAM
	elif title in ["ARMY DEFEATED", "RESTART CAMPAIGN?", "RETIRE UNIT?"]:
		tint = CORAL
	cut(90, 37, 460, 48, NIGHT)
	box(100, 84, 440, 1, tint.darkened(0.35))
	_filigree(320, 51, 205, title.length() * 6 + 17, tint)
	center(title, 320, 44, tint if tint != GOLD else LIGHT, 2)
	center(subtitle, 320, 68, IVORY)


func _footer(title: String, enabled := true) -> void:
	_button("back", Rect2i(107, 280, 181, 34), "< BACK")
	_button("accept", Rect2i(303, 280, 230, 34), title, JADE, MINT, enabled)


func _combine() -> void:
	var a := team.get_unit(donor)
	var b := team.get_unit(recipient)
	var options := team.choices(donor, recipient)
	var from: String = Rules.card(a).name
	var to: String = Rules.card(b).name
	_window("JOIN FORCES", "U%02d %s LV%d   >   KEEP U%02d %s LV%d" % [
		a.id, from, Growth.level(a), b.id, to, Growth.level(b)])
	_portrait(Rules.family_of(a), a.form, Vector2(124, 106))
	_portrait(Rules.family_of(b), b.form, Vector2(513, 106))
	center(_return_note(a, "DONOR LEAVES / RECEIVER KEEPS XP AND GEAR"), 320, 102,
		LIGHT if team.can_pack(a) else CORAL)
	var width := 142 if options.size() == 3 else 214
	var start := 320 - ((width + 6) * options.size() >> 1) + 3
	for i in options.size():
		var pick := options[i]
		var chosen := choice == pick
		var x := start + (width + 6) * i
		var mid := x + (width >> 1)
		panel(x, 127, width, 120, JADE if chosen else PANEL, GOLD if chosen else RIM)
		cut(x + 4, 131, width - 8, 17, NIGHT)
		center(str(i + 1), x + 15, 136, WHITE)
		if chosen:
			_diamond(x + width - 14, 139, GOLD)
		if pick == Company.ABSORB:
			center("ABSORB", mid, 136, GOLD)
			var id := Rules.source(a)
			_seal(id, mid - 12, 149)
			var level: int = Rules.inherited(b).get(id, 0) + 1
			center(Rules.Seals.CATALOG[id].name + " " + Rules.LEVELS[level], mid, 176, MINT)
			_lines(Rules.seal_info(id, level), x + 9, 189, (width - 16) / 6, LIGHT)
		else:
			var info := Rules.profile(b.role, pick, b.grade)
			center("PROMOTE / R%d" % (b.rank + 1), mid, 136, BLUE)
			_portrait(Rules.family_of(b), pick, Vector2(mid, 159))
			center(info.name, mid, 178, GOLD)
			_lines(Rules.effect(b.role, pick, b.grade), x + 9, 190, (width - 16) / 6, LIGHT)
		_target("pick%d" % i, Rect2i(x, 127, width, 120))
	var detail := "SELECT AN OUTCOME. NOTHING IS SPENT UNTIL CONFIRMED."
	if choice == Company.ABSORB:
		detail = "KEEPS RANK / DONOR SPENT / %d IMPRINT SLOTS" % Rules.capacity(b)
		if Rules.needs_replace(a, b):
			detail = "CHOOSE AN IMPRINT TO REPLACE"
			if Rules.capacity(b) == 1:
				detail = "REPLACES " + Rules.seal_name(b) + " ON THE RECEIVER"
			elif replacing >= 0:
				detail = "REPLACES " + Rules.Seals.CATALOG[replacing].name
	elif choice >= 0:
		detail = "BASE AT LV %02d   /   " % Growth.level(b) + _stat_change(b, choice)
	center(detail, 320, 254, MINT)
	var preview := Badges.consume(team.trait_bank.duplicate(), a, b.duplicate(true))
	if not preview.is_empty():
		center(preview, 320, 266, GOLD)
	var verb := "CONFIRM ABSORB" if choice == Company.ABSORB else "CHOOSE TRAIT >"
	if choice == Company.ABSORB and Rules.needs_replace(a, b) and (
			Rules.capacity(b) > 1 and replacing < 0):
		verb = "CHOOSE SLOT >"
	_footer(verb, choice != -2 and team.can_pack(a))


func _result_metric(x: int, y: int, index: int, number: String) -> void:
	var color: Color = [GOLD, FOAM, BLUE][index]
	panel(x, y, 137, 63, NIGHT.lerp(color, 0.08), STROKE)
	center(["FOES DOWN", "STANDING", "DURATION"][index], x + 68, y + 11, LILAC)
	box(x + 18, y + 24, 101, 1, color.darkened(0.5))
	_diamond(x + 68, y + 24, color)
	center(number, x + 68, y + 36, color, 2)


func _report() -> void:
	var fight := team.battle
	var won := fight.outcome == Battle.WIN
	var final := team.wave == Book.LAST
	var title := "WAVE CLEARED" if won else "ARMY DEFEATED"
	if won and final:
		title = "WATCH COMPLETE"
	var heading := "WAVE %02d / %s" % [team.wave, Book.chapter(team.wave)]
	_window(title, heading)
	var alive := fight.alive(fight.allies)
	for i in 3:
		var x := 108 + i * 143
		var number: String = [str(fight.defeated), "%d/%d" % [alive, team.units.size()],
			"%.1fS" % (fight.tick * Battle.STEP)][i]
		_result_metric(x, 91 if won else 100, i, number)
	if won:
		_growth_report()
	var best := fight.allies[0]
	for unit in fight.allies:
		if unit.damage > best.damage:
			best = unit
	cut(108, 171, 423, 35, NIGHT)
	_symbol("crown", 126, 188, GOLD)
	_portrait(best.family, best.form, Vector2(157, 187))
	center("U%02d %s  /  %.1f DAMAGE  /  %d KILL%s" % [
		best.id, best.name, best.damage, best.kills, "" if best.kills == 1 else "S"], 340, 188, WHITE)
	var detail := "ALL ALLIES FELL" if alive == 0 else "TIME LIMIT REACHED"
	var next := "NEW RUN"
	if team.can_recover():
		detail += " / RETRY COST 1 HEART / %d LEFT" % (team.hearts - 1)
		next = "REGROUP / RETRY WAVE %02d" % team.wave
	elif not won:
		detail += " / BOSS LOSS ENDS WATCH" if team.boss_in() == 0 else " / FINAL HEART"
	if won:
		detail = "ALL TWELVE WAVES CLEARED"
		if not final:
			var gain := Book.reward(team.wave)
			detail = "+%d SUPPLIES   /   +%d MARKS   /   TEAM RESTORED" % [gain.x, gain.y]
			next = "PREPARE WAVE %02d >" % (team.wave + 1)
		else:
			var leader := fight.scheduled_boss()
			if leader >= 0:
				detail = Book.profile(leader).name + " HAS FALLEN"
	center(detail, 320, 227, MINT if won else CORAL)
	if won and not final and fight.traits.reward(fight) > 0:
		center("TRAITS / +%d EXTRA MARKS" % fight.traits.reward(fight), 320, 238, GOLD)
	if won and not fight.spent.is_empty():
		var used := PackedStringArray()
		for id in fight.spent:
			used.append(Gear.CATALOG[id].name)
		center("USED / " + " / ".join(used), 320, 208, GOLD)
	if won and team.wave in [4, 8, 12]:
		center("BOSS DEFEATED / CLASSIC COMMAND %d OF 8" % lodge.command_limit(), 320, 249, GOLD)
	elif won and team.wave in [2, 6, 10]:
		center("FREE CORE SWAP" if team.wave == 10 else "NEW CORE SOCKET", 320, 249, GOLD)
	elif won and not fight.cores.slots.is_empty():
		center("%d OF %d CORES TRIGGERED" % [
			fight.cores.fired.size(), fight.cores.slots.size()], 320, 249, BLUE)
	elif not won:
		var tip := "FULL TEAM AND GEAR RETURN / NO REWARDS" if team.can_recover() else (
			"LODGE PROGRESS CARRIES OVER")
		center(tip, 320, 249, MUTED)
	var quest := team.fate.pick
	if won and quest >= 0 and team.wave <= Fate.CATALOG[quest].due and (
			not team.fate.awards.has(quest)):
		var score := team.fate.score(fight)
		var goal: int = Fate.CATALOG[quest].goal
		var result: String = Fate.PRIZE[quest] if score >= goal else "%d/%d" % [score, goal]
		center(Fate.CATALOG[quest].name + " / " + result, 320, 265, GOLD)
	_button("back", Rect2i(107, 280, 181, 34), "VIEW FIELD")
	_button("accept", Rect2i(303, 280, 230, 34), next, JADE, MINT)


func _stats() -> void:
	_window("WATCH REPORT", "UNIT             DAMAGE             HEALING             KILLS")
	for i in team.battle.allies.size():
		var actor := team.battle.allies[i]
		var stride := mini(25, floori(183.0 / team.battle.allies.size()))
		var y := 93 + i * stride
		cut(102, y, 436, stride - 2, DARK)
		label("U%02d %s" % [actor.id, actor.name], 115, y + 8, TINT[actor.role])
		center("%.1f" % actor.damage, 285, y + 8, GOLD)
		center("%.1f" % actor.healing, 383, y + 8, MINT)
		center(str(actor.kills), 480, y + 8, WHITE)
	_footer("RETURN TO FIELD")


func _confirm() -> void:
	if modal == "home":
		stamp(CAMP, 0, 0)
		_window("BELLWOOD WATCH", "WAVE %02d  /  %s" % [team.wave, Book.chapter(team.wave)])
		_button("lodge", Rect2i(107, 94, 426, 32), _lodge_link(), PLUM, GOLD)
		_button("long_watch", Rect2i(107, 131, 426, 32),
			"LONG WATCH  /  60 WAVES  /  SEPARATE SAVE", JADE, GOLD)
		_button("motion", Rect2i(107, 168, 240, 32), _motion_label(), PANEL, BLUE)
		_button("audio", Rect2i(355, 168, 178, 32), "A / AUDIO", PLUM, GOLD)
		_button("settings", Rect2i(107, 205, 209, 32), "ALL SETTINGS")
		_button("title", Rect2i(324, 205, 209, 32), "SAVE AND TITLE", PANEL, GOLD, not save_error)
		_button("collection", Rect2i(107, 242, 209, 30), "J / FIELD GUIDE", DARK, GOLD)
		center("DIFFICULTY / " + Battle.MODES[team.difficulty], 428, 253, MINT)
		_button("back", Rect2i(107, 278, 209, 34), "< BACK")
		_button("reset", Rect2i(324, 278, 209, 34), "RESTART...", RUBY, CORAL, not save_error)
	else:
		var unit := team.get_unit(selected)
		_window("RETIRE UNIT?", "U%02d / %s" % [unit.id, Rules.card(unit).name])
		_portrait(Rules.family_of(unit), unit.form, Vector2(320, 138), 2)
		center("FREE A SLOT / NO REFUND", 320, 190, GOLD, 2)
		center(_return_note(unit, "THE UNIT LEAVES WITH ITS XP AND IMPRINTS."), 320, 232,
			MUTED if team.can_pack(unit) else CORAL)
		_footer("RETIRE", team.can_pack(unit))


func _return_note(unit: Dictionary, empty_note: String) -> String:
	if not team.can_pack(unit):
		return "POUCH FULL / FREE %d SPACE FIRST" % (
			team.pouch.size() + unit.gear.size() - Kit.POUCH)
	if unit.gear.is_empty():
		return empty_note
	return "%d ITEMS TO POUCH / %d OF 8 AFTER" % [
		unit.gear.size(), team.pouch.size() + unit.gear.size()]


func _inventory() -> void:
	var unit := team.get_unit(wearer)
	if unit.is_empty():
		return
	_button("prior_unit", Rect2i(17, 50, 24, 31), "<")
	_button("next_unit", Rect2i(144, 50, 24, 31), ">")
	_portrait(Rules.family_of(unit), unit.form, Vector2(58, 65))
	center("U%02d / R%d" % [wearer, unit.rank], 108, 54, LILAC)
	center(Rules.card(unit).name, 108, 68, TINT[unit.role])
	for i in Kit.SLOTS:
		var id: int = unit.gear[i] if i < unit.gear.size() else -1
		_gear_slot(id, Rect2i(23 + i * 48, 88, 44, 44))
	_filigree(93, 153, 68, 41, BRASS)
	center("POUCH  %d / 8" % team.pouch.size(), 93, 150, IVORY)
	for i in Kit.POUCH:
		var id := team.pouch[i] if i < team.pouch.size() else -1
		_gear_slot(id, Rect2i(20 + (i % 4) * 37, 167 + (i >> 2) * 38, 35, 35))
	center("BATTLE LOCK" if team.battle != null else "SELECT TO MANAGE", 93, 249, MUTED)
	var owner := team.owner(item)
	var verb := "buy" if owner == -1 else ("remove" if owner == wearer else "equip")
	var block := team.trade_block(verb, item, wearer)
	var title := "BUY / %d MARKS" % Kit.cost(item)
	if owner == wearer:
		title = "TO POUCH"
	elif owner >= 0:
		title = ("EQUIP" if owner == 0 else "MOVE") + " ON U%02d" % wearer
	_button("trade_" + verb, Rect2i(16, 285, 154, 30), title if block.is_empty() else block,
		JADE, MINT, block.is_empty())
	if owner >= 0:
		var sell := ("CONFIRM SELL" if selling else "SELL") + " +%d" % (Kit.cost(item) >> 1)
		_button("trade_sell", Rect2i(16, 318, 154, 28), sell, RUBY, COPPER, team.battle == null)
	else:
		center("SEND TO POUCH", 93, 329, MUTED)


func _shop() -> void:
	stamp(STALL, 218, 32)
	# Short canvas valance above the Bell merchant. Keep the stock and its
	# inspection card clear of the illustrated shelves.
	for i in 7:
		var tone := WINE.lightened(0.18) if i % 2 == 0 else PAPER
		var x := 219 + 16 * i
		box(x, 32, 16, 10, tone)
		cut(x, 38, 16, 10, NIGHT)
		cut(x, 36, 16, 10, tone.darkened(0.17))
		box(x + 1, 37, 13, 2, tone)
	for x in [245, 306]:
		box(x, 42, 3, 12, BRASS)
	panel(232, 49, 91, 25, NIGHT, BRASS)
	center("SHOP", 277, 54, IVORY, 2)
	_stud(240, 60)
	_stud(314, 60)
	_portrait(ROLE.BELL, FORM.BASE, Vector2(275, 107), 2)
	panel(224, 140, 106, 25, DARK, COPPER)
	var kind := "ANY UNIT"
	if Kit.CLASSES.has(item):
		kind = Rules.NAMES[Kit.CLASSES[item]] + " ONLY"
		if Kit.cross_training(item, team.get_unit(wearer)):
			kind = "MANY CRAFTS"
	center(kind, 277, 148, GOLD)
	_detail()
	panel(229, 172, 358, 91, SLATE, COPPER)
	for i in Gear.OFFERS:
		var id: int = team.market.offers[i]
		_stock_card(id, 240 + i * 68)
	var restock := team.wave + Company.Market.PERIOD - (team.wave - 1) % Company.Market.PERIOD
	var timing := "FREE RESTOCK WAVE %02d" % restock if team.has_wave(restock) else "FINAL STOCK"
	cut(234, 268, 184, 19, NIGHT)
	center(timing, 326, 274, LIGHT)
	_button("refresh", Rect2i(430, 266, 145, 24), "REFRESH / 1 MARK", PANEL,
		GOLD, team.battle == null and team.marks >= Company.Market.PRICE)


func _stock_card(id: int, x: int) -> void:
	var entry: Dictionary = Gear.CATALOG[id]
	var owned := team.owner(id) >= 0
	var active := id == item
	var color: Color = Gear.INKS[entry.grade]
	var base := NIGHT.lerp(color, 0.13)
	panel(x, 180, 64, 74, TEAL if active else base, GOLD if active else color.darkened(0.18))
	cut(x + 6, 185, 52, 40, NIGHT if not active else SLATE)
	cell(ITEMS, id, x + 16, 188, 2)
	for i in entry.grade + 1:
		_diamond(x + 32 - entry.grade * 5 + i * 10, 224, color)
	if owned:
		center("LV %d" % team.level(id), x + 32, 235, FOAM)
	else:
		_symbol("coin", x + 21, 239, GOLD)
		center(str(entry.marks), x + 41, 232, IVORY if team.marks >= entry.marks else CORAL, 2)
	if active:
		_corners(Rect2i(x, 180, 64, 73), WHITE)
		_diamond(x + 32, 180, GOLD)
	_target("stock%d" % id, Rect2i(x, 180, 64, 74))


func _detail() -> void:
	var data: Dictionary = Gear.CATALOG[item]
	var owner := team.owner(item)
	var level := team.level(item)
	var limit := Kit.maximum(item)
	var status := "ON SALE" if owner < 0 else ("POUCH" if not owner else "U%02d" % owner)
	if team.battle != null and team.battle.spent.has(item):
		status = "SPENT"
	var ink: Color = Gear.INKS[data.grade]
	panel(333, 37, 259, 130, SLATE, ink)
	cut(337, 41, 251, 32, NIGHT)
	cell(ITEMS, item, 340, 41, 2)
	label(data.name, 378, 46, LIGHT)
	label("%s / %d MARKS" % [Gear.RARITIES[data.grade], data.marks], 378, 60, ink)
	cut(523, 45, 61, 23, TEAL if owner >= 0 else WINE)
	center(status, 553, 53, LIGHT)
	for i in 2:
		var y := 78 + i * 42
		var lv := level + i
		if i == 1:
			box(341, y - 5, 241, 1, RIM)
		if lv > limit:
			center("MAX LEVEL", 462, y + 9, MUTED)
			break
		var stat: String = data.stat
		if item == Kit.Id.ROSE_TONIC:
			stat = "HEAL UNITS"
		var prefix := "LV" if i == 0 else "NEXT LV"
		var line := "%s %d/%d / %s %s" % [prefix, lv, limit, stat, Kit.stat(item, lv)]
		label(line, 345, y, GOLD if i == 0 else MINT)
		_lines(Kit.effect(item, lv), 345, y + 11, 39, LIGHT if i == 0 else WHITE)


func _pause_menu() -> void:
	_window("PAUSED", "WAVE %02d / %s / %.1fS" % [
		team.wave, Battle.MODES[team.difficulty], team.battle.tick * Battle.STEP])
	_button("resume", Rect2i(111, 99, 418, 42), "RESUME", JADE, MINT, true, 2)
	_button("settings", Rect2i(111, 149, 204, 35), "SETTINGS")
	_button("details", Rect2i(325, 149, 204, 35), "PARTY STATS")
	_button("back", Rect2i(111, 193, 204, 35), "VIEW PAUSED FIELD")
	_button("title", Rect2i(325, 193, 204, 35), "SAVE AND TITLE", PLUM, GOLD, not save_error)
	_button("collection", Rect2i(111, 237, 204, 35), "J / FIELD GUIDE", DARK, GOLD)
	_button("reset", Rect2i(325, 237, 204, 35), "RESTART CAMPAIGN...", RUBY, CORAL, not save_error)
	center("P TO RESUME  /  ESC TO INSPECT THE FIELD", 320, 294, LIGHT)


func _restart_prompt() -> void:
	_window("RESTART CAMPAIGN?", "%s  /  WAVE %02d OF %d" % [
		Battle.MODES[team.difficulty], team.wave, team.last_wave()])
	_portrait(2, 0, Vector2(320, 133), 2)
	center("REPLACE THIS RUN WITH A NEW WAVE 1 PARTY?", 320, 186, GOLD)
	center("OTHER RUNS AND YOUR LODGE PROGRESS STAY.", 320, 212, MINT)
	center("THE DIFFICULTY STAYS THE SAME.", 320, 235, LIGHT)
	_footer("RESTART", not save_error)


func _details() -> void:
	var b := team.battle
	var total := 0.0
	var healing := 0.0
	for actor in b.allies:
		total += actor.damage
		healing += actor.healing
	panel(39, 18, 562, 324, PLUM, PAPER)
	label("PARTY STATS", 58, 33, GOLD, 2)
	label("WAVE %02d / %s" % [team.wave, Battle.MODES[team.difficulty]], 221, 37, LIGHT)
	_button("back", Rect2i(481, 27, 102, 28), "< BACK")
	label("UNIT", 69, 68, MUTED)
	center("LEVEL", 223, 68, MUTED)
	var cols := [285, 351, 414, 474, 546]
	for i in cols.size():
		center(["DAMAGE", "HEAL", "KILLS", "CASTS", "HP"][i], cols[i], 68, MUTED)
	for i in b.allies.size():
		var a := b.allies[i]
		var stride := mini(26, floori(188.0 / b.allies.size()))
		var y := 82 + i * stride
		cut(54, y, 531, stride - 2, DARK)
		draw_texture_rect_region(UNITS, Rect2(62, y, stride - 2, stride - 2),
			Rect2(a.family * 32, a.form * 32, 32, 32))
		label("U%02d / %s" % [a.id, a.name], 95, y + 8, TINT[a.role])
		var lv := b.result_xp(a) + 1
		var level_note := "%d>%d" % [a.xp + 1, lv] if lv > a.xp + 1 else str(lv)
		center(level_note, 223, y + 8, GOLD if lv == 10 and a.rank == 3 else FOAM)
		var stats := ["%.1f" % a.damage, "%.1f" % a.healing, str(a.kills), str(a.casts),
			"%d/%d" % [maxi(0, ceili(a.hp)), ceili(a.max_hp)]]
		for j in cols.size():
			center(stats[j], cols[j], y + 8, [GOLD, MINT, CORAL, BLUE, LIGHT][j])
	center("TOTAL   /   %.1f DAMAGE    %.1f HEALING    %d FOES DOWN" % [
		total, healing, b.defeated], 320, 278, WHITE)
	center("CORES TRIGGERED %d/%d    /    ITEMS USED %d    /    RENOWN %d/72" % [
		b.cores.fired.size(), b.cores.slots.size(), b.spent.size(), lodge.total()], 320, 300, GOLD)
	center("BEST CLEARS   /   CLASSIC %02d OF 12    LONG WATCH %02d OF 60" % [
		lodge.classic, lodge.long_watch], 320, 317, MINT)
