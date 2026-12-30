extends "res://ui/road.gd"
## Draw the map or a temporary overlay above it. The March layer handles live sprites.


func _draw() -> void:
	if plan == null:
		return
	_road_screen()
	if plan.dialog not in [Plan.Dialog.NONE, Plan.Dialog.SHOP]:
		_dialog()
	if plan.available(plan.focus):
		var bounds := Rect2(Plan.rect(plan.focus))
		draw_rect(bounds.grow(-1), LIGHT, false, 2 if plan.keyboard else 1)
		draw_rect(bounds.grow(-2), Color("#fff5d616"))


func _dialog() -> void:
	if plan.dialog == Plan.Dialog.RESET:
		_camp_menu()
		return
	box(0, 0, 640, 360, Color("#160f22ca"))
	if plan.dialog == Plan.Dialog.PROMOTE:
		_promotion()
		return
	cut(111, 42, 418, 276, INK, 9)
	panel(113, 43, 414, 271, BASE, PAPER)
	cut(121, 51, 398, 47, DARK, 4)
	for x in [137, 494]:
		star(x, 71)
	center("BELLWOOD  /  " + Book.chapter(model.wave_number), 320, 59, GOLD)
	if plan.dialog == Plan.Dialog.RANK:
		_branches()
	elif plan.dialog == Plan.Dialog.STATS:
		_live_recap(model.wave)
	elif plan.dialog == Plan.Dialog.FORECAST:
		_forecast()
	elif plan.dialog == Plan.Dialog.REPORT:
		_report(model.wave)
	elif plan.dialog in [Plan.Dialog.READY, Plan.Dialog.REVIEW]:
		_summary(plan.dialog == Plan.Dialog.READY)
	elif plan.dialog == Plan.Dialog.RETIRE:
		var unit := model.unit_at(plan.origin)
		center("RETIRE U%02d?" % unit.id, 320, 75, LIGHT, 2)
		var source := Rect2(unit.role * 32, unit.form * 32, 32, 32)
		draw_texture_rect_region(UNITS, Rect2(288, 108, 64, 64), source)
		var title: String = Formation.profile(unit.role, unit.form).name
		center(title + "   /   " + Field.location(plan.origin), 320, 183, LIGHT)
		center("RETURN %d SUPPLIES" % unit.paid, 320, 205, GOLD, 2)
		center("YOU CAN UNDO THIS DURING PLANNING.", 320, 238, MUTED)
		_button(Plan.BACK, "KEEP UNIT")
		_button(Plan.ACCEPT, "RETIRE", RUST, CORAL)


func _promotion() -> void:
	var kept := model.unit_at(plan.destination)
	var mastery: bool = kept.rank == 2
	var base: String = Formation.profile(kept.role).name
	panel(69, 15, 502, 330, BASE, PAPER)
	cut(79, 24, 482, 49, DARK, 5)
	for x in [95, 536]:
		star(x, 39)
	var heading := "MASTER " if mastery else "PROMOTE "
	center(heading + base + "  /  RANK %d" % (kept.rank + 1), 320, 32, GOLD, 2)
	var source := "RECRUIT / 2 SUPPLIES"
	if plan.origin >= 0:
		source = "U%02d / %s" % [model.unit_at(plan.origin).id, Field.location(plan.origin)]
	center("%s   >   KEEP U%02d / %s" % [
		source, kept.id, Field.location(plan.destination)], 320, 56, LIGHT)
	if mastery:
		_mastery_pair(kept)
		_promotion_card(Plan.PATH_B, kept.role, plan.promotion, "RANK 3 / FINAL", true)
	else:
		_promotion_card(Plan.PATH_A, kept.role, FORMS.A2, "1 / PATH A", plan.promotion == FORMS.A2)
		_promotion_card(Plan.PATH_B, kept.role, FORMS.B2, "2 / PATH B", plan.promotion == FORMS.B2)
	_merge_coverage(kept)
	_button(Plan.BACK, "< BACK")
	var confirm := "CHOOSE A PATH"
	if plan.promotion >= 0:
		confirm = "MERGE INTO " + Formation.profile(kept.role, plan.promotion).name
	_button(Plan.ACCEPT, confirm, JADE, MINT)
	if plan.origin >= 0:
		_button(Plan.SWAP, "SWAP INSTEAD", DARK, RIM)
	else:
		center("RECRUIT COST 2  /  %d SUPPLIES LEFT AFTER MERGE" % (
			model.supplies - Formation.COST), 320, 315, GOLD)


func _promotion_card(action: int, role: int, form: int, title: String, chosen: bool) -> void:
	var rect := Plan.rect(action)
	var x := rect.position.x
	var y := rect.position.y
	var info := Formation.profile(role, form)
	var accent := GOLD if chosen else BLUE
	panel(x, y, rect.size.x, rect.size.y, JADE if chosen else PANEL, accent if chosen else RIM)
	cut(x + 9, y + 8, 62, 60, DARK, 6)
	var src := Rect2(role * 32, form * 32, 32, 32)
	draw_texture_rect_region(UNITS, Rect2(x + 8, y + 5, 64, 64), src)
	label(title, x + 80, y + 13, accent)
	if chosen:
		star(x + 207, y + 12)
	label(info.name, x + 80, y + 28, WHITE, 2)
	label(info.skill, x + 80, y + 52, GOLD)
	box(x + 12, y + 71, 205, 1, RIM)
	label(Formation.Roster.stats(info), x + 14, y + 78, LIGHT)
	label(info.effect[0], x + 14, y + 92, WHITE)
	label(info.effect[1], x + 14, y + 103, WHITE)
	if form in [FORMS.A2, FORMS.B2]:
		label("MASTERY  >  " + Formation.profile(role, form + 1).name, x + 14, y + 118, accent)
	else:
		label("FINAL FORM", x + 14, y + 118, accent)


func _mastery_pair(kept: Dictionary) -> void:
	var donor := model.unit_at(plan.origin)
	var lost: String = Formation.profile(donor.role, donor.form).name
	var retained: String = Formation.profile(kept.role, kept.form).name
	panel(85, 79, 230, 137, DARK, RIM)
	center("DESTINATION KEEPS ITS PATH", 200, 92, LIGHT)
	_sprite(kept.role, 105, 106, kept.form)
	_sprite(donor.role, 105, 143, donor.form)
	label("KEEP U%02d / %s" % [kept.id, retained], 147, 119, MINT)
	var verb := "USE" if donor.form == kept.form else "LOSE"
	label("%s U%02d / %s" % [verb, donor.id, lost], 147, 156, CORAL)
	box(99, 181, 202, 1, RIM)
	center("REVERSE THE PAIR TO CHANGE PATH" if donor.form != kept.form else
		"BOTH UNITS SHARE THIS PATH", 200, 193, MUTED)


func _merge_coverage(kept: Dictionary) -> void:
	var coverage := "NO POST REMOVED"
	var warning := false
	if plan.origin >= 0 and plan.origin < Formation.FIELD_SIZE:
		var road := floori(plan.origin / 3.0)
		var span := Formation.reach_tiles(kept.role, plan.origin, plan.form_in_hand())
		warning = model.road_count(road) == 1
		coverage = "%s ROAD OPEN" % Formation.ROADS[road] if warning else "ROAD STILL STAFFED"
		coverage = "%s EMPTIES  /  TILES %d TO %d  /  %s" % [
			Field.location(plan.origin), span.x, span.y, coverage]
	center(coverage, 320, 228, CORAL if warning else MUTED)
	var result := "SELECT A CARD TO PREVIEW REACH"
	if plan.promotion >= 0:
		var span := Formation.reach_tiles(kept.role, plan.destination, plan.promotion)
		result = "BENCHED / NO ROAD COVERAGE" if span.x < 0 else "COVERS TILES %d TO %d" % [
			span.x, span.y]
		var cost: int = Formation.COST if plan.origin < 0 else model.unit_at(plan.origin).paid
		result += "   /   RETIRE FOR %d SUPPLIES" % (kept.paid + cost)
	center(result, 320, 244, MINT)


func _summary(confirmed: bool) -> void:
	center("FORMATION READY" if confirmed else "REVIEW FORMATION", 320, 75, LIGHT, 2)
	for col in 3:
		center(Field.COLUMNS[col], 260 + (2 - col) * 99, 107, MUTED)
	for row in 4:
		var y := 121 + row * 23
		cut(132, y, 376, 21, DARK if row < 3 else INK)
		var staffed := row == 3 or model.road_count(row) > 0
		var road: String = "BENCH" if row == 3 else Formation.ROADS[row]
		label(road, 146, y + 7, MINT if staffed else CORAL)
		for col in 3:
			var unit := model.unit_at(row * 3 + col)
			var text := "-"
			if not unit.is_empty():
				var name_text: String = Formation.profile(unit.role, unit.form).name
				text = "U%02d %s R%d" % [unit.id, name_text, unit.rank]
			center(text, 260 + (2 - col) * 99, y + 7, MUTED if unit.is_empty() else WHITE)
	var exposed := model.open_roads()
	if exposed.is_empty():
		center("ALL THREE ROADS STAFFED", 320, 221, MINT)
	else:
		center("WARNING  /  OPEN  /  " + "  ".join(exposed), 320, 221, CORAL)
	if confirmed:
		center("AUTO ATTACKS  /  RING ONE COLUMN FOR 5 SECONDS", 320, 242, GOLD)
		_button(Plan.BACK, "< EDIT FORMATION", JADE, MINT)
		_button(Plan.ACCEPT, "START WAVE %02d  >" % model.wave_number, JADE, MINT)
	else:
		center("%d SUPPLIES LEFT  /  %d ON BENCH" % [model.supplies, model.bench_count()], 320, 242)
		_button(Plan.BACK, "< EDIT FORMATION")
		_button(Plan.ACCEPT, "CONFIRM PLAN  >", JADE, MINT)


func _forecast() -> void:
	center("WAVE %02d FORECAST" % model.wave_number, 320, 75, LIGHT, 2)
	for row in 3:
		var y := 104 + 41 * row
		cut(124, y, 392, 39, DARK)
		label(Formation.ROADS[row], 133, y + 15, MINT)
		var batches := Book.groups(model.wave_number, row)
		for i in batches.size():
			var group := batches[i]
			var info := Book.profile(group.kind)
			var x := 181 + i * 166
			_portrait(group.kind, x, y + 3)
			var timing := "%dS" % group.second
			if group.count > 1:
				timing = "%d-%dS" % [group.second, group.second + group.count - 1]
			label("%s  %s" % [timing, info.name], x + 34, y + 4, GOLD if info.boss else LIGHT)
			label("%d HP / %d ARMOR" % [info.hp, info.armor], x + 34, y + 15, MUTED)
			label("%s T/S / %s LOSS" % [info.speed, info.loss], x + 34, y + 26, BLUE)
	center(Book.forecast_note(model.wave_number), 320, 233, GOLD)
	var legend := "ENTRY TIMES IN SECONDS / SPEED IN TILES PER SECOND"
	if model.wave_number == Book.LAST:
		legend = "630 AND 315 HP / 2 FLEETFINS PER CALL / 2 PIPLETS PER POD"
	center(legend, 320, 247, MUTED)
	_button(Plan.BACK, "< FORMATION")
	_button(Plan.ACCEPT, "REVIEW PLAN  >", JADE, MINT)


func _camp_menu() -> void:
	stamp(CAMP, 0, 0)
	# Layered lettering and small gold stars form the original wordmark.
	for d in [Vector2i(-4, 0), Vector2i(4, 0), Vector2i(0, -4), Vector2i(0, 8)]:
		glyphs("BELLWOOD", 154 + d.x, 37 + d.y, INK, 7, 4)
	glyphs("BELLWOOD", 154, 42, Color("#7d4250"), 7, 3)
	glyphs("BELLWOOD", 154, 37, Color("#edaf6c"), 7, 3)
	glyphs("BELLWOOD", 154, 37, LIGHT, 7, 1)
	box(184, 111, 63, 4, INK)
	box(393, 111, 63, 4, INK)
	box(185, 111, 61, 2, GOLD)
	box(394, 111, 61, 2, GOLD)
	star(174, 108)
	star(457, 108)
	center("WATCH", 320, 99, GOLD, 4)
	panel(129, 142, 382, 171, Color("#312437ed"), EDGE)
	center("WAVE %02d / %s" % [model.wave_number, Book.chapter(model.wave_number)], 320, 158, GOLD)
	center("%d SUPPLIES   /   %d MARKS   /   %d HEARTS" % [
		model.supplies, model.marks, model.hearts], 320, 178, LIGHT)
	box(152, 197, 336, 1, RIM)
	center("RESET ENTIRE RUN?", 320, 207, WHITE, 2)
	center("RESET CLEARS YOUR ENTIRE TEAM AND RUN HISTORY.", 320, 237, CORAL)
	_button(Plan.BACK, "< RETURN TO ROAD", JADE, MINT)
	_button(Plan.ACCEPT, "RESET RUN", RUST, CORAL)


func _branches() -> void:
	var role := plan.rank_role
	var family := Formation.Roster.family(role, 0)
	center("%s  /  RANK PATHS" % family[0].name, 320, 75, LIGHT, 2)
	for row in 2:
		for col in 2:
			var form := 1 + row * 2 + col
			var info: Dictionary = family[form]
			var x := 122 + col * 199
			var y := 102 + row * 69
			panel(x, y, 196, 66, DARK, RIM)
			_sprite(role, x + 5, y + 3, form)
			label("R%d / %s" % [col + 2, info.name], x + 40, y + 8, GOLD if col else MINT)
			label("%s HIT / %.2fS" % [info.hit, info.interval], x + 40, y + 21, LIGHT)
			label(info.effect[0], x + 10, y + 37, WHITE)
			label(info.effect[1], x + 10, y + 49, WHITE)
	center("PAIR MATCHING RANKS TO PROMOTE DURING PLANNING.", 320, 246, MUTED)
	_button(Plan.BACK, "< ROAD")
	_button(Plan.ACCEPT, "NEXT CLASS >", JADE, MINT)


func _live_recap(wave: Wave) -> void:
	center("WAVE %02d / ROAD WATCH" % wave.number, 320, 75, LIGHT, 2)
	for row in 3:
		var y := 103 + row * 34
		cut(126, y, 388, 32, DARK)
		label(Formation.ROADS[row], 137, y + 12, GOLD)
		var front := wave.leader(row)
		if front == null:
			label("CLEAR", 225, y + 12, MINT)
			continue
		_portrait(front.kind, 184, y)
		var status := "TILE %.1f" % front.tile
		if front.hidden():
			status = "BURROW"
		elif front.wait > 0.0:
			status = "STOP %.1fS" % front.wait
		elif front.root_ticks > 0:
			status = "ROOTED"
		elif front.burn_source >= 0:
			status = "BURNING"
		elif front.mark.remaining > 0:
			status = "MARK +%d" % front.mark.power
		elif front.slow.remaining > 0:
			status = "SLOWED"
		label(Book.profile(front.kind).name, 225, y + 12, WHITE)
		label("%d HP  /  %d ARMOR" % [ceili(front.hp), front.effective_armor()], 315, y + 12, MINT)
		label(status, 442, y + 12, BLUE)
	center("%d QUEUED / %d DEFEATED / %d ESCAPED" % [
		wave.pending(), wave.defeated, wave.escaped], 320, 212, LIGHT)
	center("%d ATTACKS  /  %.1f DAMAGE  /  %.1fS" % [
		wave.combat.shots, wave.combat.damage, wave.elapsed()], 320, 228, GOLD)
	var hint := wave.last_event
	if wave.pending() > 0:
		var next: Dictionary = wave.orders[wave.orders.size() - wave.pending()]
		hint = "NEXT  %s  IN %.1fS" % [Formation.ROADS[next.road], next.second - wave.elapsed()]
	center(hint, 320, 244, MUTED)
	_button(Plan.BACK, "< ROAD")
	var action := "PAUSE WAVE" if wave.state == Wave.State.RUNNING else "RESUME WAVE"
	_button(Plan.ACCEPT, "REPORT" if wave.finished() else action, JADE, MINT)


func _report(wave: Wave) -> void:
	var lost := wave.state == Wave.State.DEFEAT
	var terminal := lost or wave.number == Book.LAST
	var title := "WAVE %02d CLEAR" % wave.number
	if terminal:
		title = "GATE BREACHED" if lost else "WATCH COMPLETE"
	center(title, 320, 75, CORAL if lost else MINT, 2)
	center("WAVE %02d / %05.1fS / %d ATTACKS / %.1f DAMAGE" % [
		wave.number, wave.elapsed(), wave.combat.shots, wave.combat.damage], 320, 111, MUTED)
	for i in 3:
		var x := 135 + 125 * i
		panel(x, 130, 120, 54, DARK, RIM)
		center(["DEFEATED", "ESCAPED", "GATE HEARTS"][i], x + 60, 141, LIGHT)
		var count: int = [wave.defeated, wave.escaped, wave.hearts][i]
		center(str(count), x + 60, 158, [MINT, CORAL, GOLD][i], 2)
	center("%d SCHEDULED / %d EXTRA / %d HEARTS LOST" % [
		wave.orders.size(), wave.extras, wave.initial_hearts - wave.hearts], 320, 192, LIGHT)
	var best := wave.combat.strongest()
	if best != null:
		center("TOP U%02d %s / %.1f DAMAGE / %d DEFEATED" % [
			best.id, Formation.profile(best.role, best.form).name, best.damage, best.kills],
			320, 206, MINT)
	if terminal:
		var reason := "ALL TWELVE WAVES RESOLVED"
		if lost:
			reason = "A BOSS REACHED THE GATE" if wave.escaped_boss else "NO GATE HEARTS LEFT"
		center(reason, 320, 225, GOLD)
		_button(Plan.ACCEPT, "NEW RUN  >", JADE, MINT)
	else:
		var gain := Book.reward(wave.number)
		center("+%d SUPPLIES     +%d MARKS" % [gain.x, gain.y], 320, 220, GOLD)
		center("NEXT / " + Book.chapter(wave.number + 1), 320, 240, LIGHT)
		_button(Plan.ACCEPT, "PLAN WAVE %02d  >" % (wave.number + 1), JADE, MINT)
	_button(Plan.BACK, "< VIEW ROAD")
