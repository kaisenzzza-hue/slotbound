extends "res://arena/roster_panel.gd"
## Browsing other regions never changes the live route until it is confirmed.
const EndlessRoute := preload("res://arena/endless_route.gd")
const Journey := preload("res://arena/long_route.gd")
var scout_region := 0
var scout_kind := 0
var scout_log := false
var scout_index := 0
var scout_actor := 0
var scout_order := -1


func _open_scout() -> void:
	scout_actor = 0
	scout_order = -1
	scout_region = maxi(0, team.region)
	scout_log = false
	scout_index = 0
	scout_kind = team.orders(team.region)[0].kind


func _scout_input(key: String) -> void:
	scout_actor = 0
	scout_order = -1
	if key.begins_with("region"):
		scout_region = key.trim_prefix("region").to_int()
		scout_kind = team.orders(scout_region)[0].kind
		scout_index = 0
	elif key.begins_with("enemy"):
		scout_kind = key.trim_prefix("enemy").get_slice("_", 0).to_int()
		if key.contains("_"):
			scout_order = key.get_slice("_", 1).to_int()
	elif key == "log":
		scout_log = not scout_log
		scout_index = 0
	elif key == "older_pack":
		scout_index = maxi(0, scout_index - 1)
	elif key == "newer_pack":
		scout_index += 1
	queue_redraw()


func _scout() -> void:
	const MAP = Battle.Map
	var route := -1 if team.region < 0 and scout_region == 0 else scout_region
	var orders := team.orders(route)
	var counts := {}
	var times := {}
	var veteran := -1
	for order in orders:
		var kind: int = order.kind
		counts[kind] = counts.get(kind, 0) + 1
		times[kind] = times.get(kind, []) + [str(order.second) + "S"]
		if order.get("elite", false): veteran = kind
	panel(14, 10, 612, 338, PLUM, PAPER)
	label("ENEMY SCOUT", 31, 23, LIGHT, 2)
	var n := team.wave
	if team.last_wave() == Journey.LAST:
		n = scout_region * Journey.LENGTH + Journey.local(team.wave)
	elif team.last_wave() == 0:
		n = EndlessRoute.projected(team.wave, scout_region)
	label("WAVE %02d   /   %d ARRIVALS" % [n, orders.size()], 193, 29, MINT)
	label(Battle.MODES[team.difficulty], 352, 29, BLUE)
	label("ACTIVE / " + MAP.REGIONS[maxi(0, team.region)], 422, 29, GOLD)
	_button("back", Rect2i(546, 18, 64, 26), "< BACK")
	for i in 6:
		var color := MINT if i == maxi(0, team.region) else RIM
		var x := 29 + i * 98
		var tab := Rect2i(x, 47, 94, 38)
		cut(x, 47, 94, 38, WHITE if i == scout_region else color, 2)
		Land.preview(self, i, Rect2i(x + 2, 49, 90, 28))
		box(x + 2, 70, 90, 13, ACTIVE if i == scout_region else DARK)
		var name_color := MINT if i == maxi(0, team.region) and i != scout_region else WHITE
		center(MAP.REGIONS[i], x + 47, 73, name_color)
		_target("region%d" % i, tab)
	_scout_grid(counts, veteran, orders)
	var selected_times: Array = times.get(scout_kind, [])
	if scout_order >= 0 and scout_order < orders.size():
		selected_times = [str(orders[scout_order].second) + "S"]
	_enemy_profile(_elite_selected(orders, veteran), selected_times)
	var choose := not team.battle and team.region != scout_region
	var title: String = "USE " + MAP.REGIONS[scout_region] + " WAVES"
	if not choose:
		title = "LOCKED DURING COMBAT" if team.battle else "CURRENT REGION"
	if team.last_wave() == Journey.LAST:
		title = "LONG WATCH / FIXED ROUTE"
		choose = false
	elif team.last_wave() == 0:
		title = "ENDLESS / FIXED ROUTE"
		choose = false
	_button("accept", Rect2i(284, 303, 326, 30), title, JADE, MINT, choose)


func _elite_selected(orders: Array, veteran: int) -> bool:
	if scout_actor < 0 and team.battle:
		for foe in team.battle.enemies:
			if foe.id == scout_actor:
				return foe.elite
	if scout_order >= 0 and scout_order < orders.size():
		return orders[scout_order].get("elite", false)
	return veteran == scout_kind


func _scout_grid(counts: Dictionary, veteran: int, orders: Array) -> void:
	var units := []
	var chiefs := []
	for id in 77:
		var entry := Book.profile(id)
		if entry.region != scout_region:
			continue
		if entry.boss: chiefs.append(id)
		else: units.append(id)
	label(Battle.Map.NAMES[scout_region], 31, 91, GOLD)
	if scout_log:
		var last := floori((orders.size() - 1) / 5.0)
		scout_index = clampi(scout_index, 0, last)
		for i in 5:
			var n := scout_index * 5 + i
			if n >= orders.size(): break
			var order: Dictionary = orders[n]
			var y := 105 + i * 31
			var special: bool = order.get("elite", false)
			var kind: int = order.kind
			var active := n == scout_order if scout_order >= 0 else kind == scout_kind
			panel(30, y, 240, 31, ACTIVE if active else DARK, RIM)
			_foe(kind, Vector2(48, y + 15), 24)
			label("%2dS" % order.second, 69, y + 11, MINT)
			label(Book.profile(kind).name, 102, y + 11)
			if special: label("ELITE", 225, y + 11, GOLD)
			_target("enemy%d" % kind + "_%d" % n, Rect2i(30, y, 240, 31))
		_button("older_pack", Rect2i(30, 267, 54, 25), "<", PANEL, RIM, scout_index > 0)
		center("%d / %d" % [scout_index + 1, last + 1], 149, 276, MUTED)
		_button("newer_pack", Rect2i(215, 267, 55, 25), ">", PANEL, RIM, scout_index < last)
	else:
		for i in units.size() + 3:
			var boss := i >= units.size()
			var slot := i - units.size() + 12 if boss else i
			var id: int = chiefs[slot - 12] if boss else units[i]
			var x := 30 + slot % 6 * 40
			var y := 106 + floori(slot / 6.0) * 50
			var color := GOLD if boss else MINT if counts.has(id) else RIM
			panel(x, y, 39, 49, ACTIVE if id == scout_kind else DARK, color)
			_foe(id, Vector2(x + 19, y + 18))
			var tag := "X%d" % counts[id] if counts.has(id) else "E%d" % (id + 1)
			center("ELITE" if id == veteran else tag, x + 19, y + 36, color)
			_target("enemy%d" % id, Rect2i(x, y, 39, 49))
		label("GOLD / BOSSES", 158, 216, GOLD)
		label("MINT / IN WAVE", 158, 232, MINT)
		label("PICK A PORTRAIT TO INSPECT", 33, 267, LIGHT)
		label("TILE TIMERS / 0.6S EACH AT FULL PACE", 33, 282, MUTED)
	_button("log", Rect2i(30, 303, 239, 30), "VIEW BESTIARY" if scout_log else "ARRIVAL TIMES >")


func _scout_stats(elite: bool) -> Dictionary:
	if team.last_wave() == 0:
		var projected := EndlessRoute.projected(team.wave, scout_region)
		return EndlessRoute.profile(projected, scout_kind, elite, team.difficulty)
	var long_mode := team.last_wave() == Journey.LAST
	var wave_no := team.wave
	if long_mode:
		wave_no = scout_region * Journey.LENGTH + Journey.local(team.wave)
	var version := team.battle.edition if team.battle else Battle.Balance.CURRENT
	var zone := -1 if team.region < 0 and scout_region == 0 else scout_region
	return Battle.Balance.profile(scout_kind, zone, wave_no, long_mode, elite,
		team.difficulty, version)


func _enemy_profile(elite: bool, times: Array) -> void:
	var id := scout_kind
	var entry := Book.profile(id)
	var stats: Array = Battle.Map.ATTACK[id]
	panel(284, 88, 326, 209, DARK, RIM)
	panel(296, 99, 65, 64, PANEL, GOLD if entry.boss or elite else EDGE)
	_foe(id, Vector2(328, 130), 56)
	label(entry.name, 371, 102, LIGHT, 2)
	var prefix := "BOSS / " if entry.boss else "ELITE / " if elite else ""
	label("E%02d / %s%s" % [id + 1, prefix, entry.role], 372, 124, GOLD)
	var scaled := _scout_stats(elite)
	label("%d HP / %d ARMOR / %.2f SPD" % [scaled.hp, entry.armor, entry.speed], 372, 139, MINT)
	label("%.1f HIT / %.2fS / %d PX" % [scaled.hit, stats[1], stats[2]], 372, 152, BLUE)
	label(entry.skill, 299, 172, GOLD)
	var ratio := roundi(100.0 * scaled.hit / stats[0])
	var tune := "PRIOR RULES" if team.legacy_fight() else "HIT %d%% OF BASE" % ratio
	label(tune, 595 - 6 * tune.length(), 172, MUTED)
	_lines(Battle.Map.rule(id), 299, 186, 49, LIGHT)
	label("COUNTER", 299, 226, MINT)
	_lines(Battle.Map.advice(id), 299, 239, 49, WHITE)
	var note := "WAVES / " + " ".join(entry.waves.map(func(n): return str(n)))
	if team.last_wave() == Journey.LAST:
		note = "WAVES /"
		for i in Journey.LENGTH:
			var n := scout_region * Journey.LENGTH + i
			if id + 1 in Journey.PACKS[n]:
				note += " %d" % (n + 1)
	if team.last_wave() == 0:
		note = "OUTSIDE THIS PACK"
	if times: note = "ARRIVES / " + " ".join(times)
	elif id == 4: note = "ON PODMOTHER DEFEAT"
	if team.battle and scout_actor < 0:
		for foe in team.battle.enemies:
			if foe.id == scout_actor and foe.role == id:
				note = "NOW / %d HP / %d ARMOR / %.1fS ACTIVE" % [
					ceili(foe.hp), maxi(0, foe.armor - Fighter.strongest(foe.breaks)), foe.age]
				break
	label(note, 299, 276, MUTED)
