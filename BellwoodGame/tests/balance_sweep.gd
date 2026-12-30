extends SceneTree
## A reproducible combat-only comparison. Each fight starts from a fresh fixture.
const Team := preload("res://arena/company.gd")
const Long := preload("res://arena/long_watch.gd")
const B := Team.Battle
const SEATS := [2, 0, 5, 3, 4, 1, 2]
const JOINS := [1, 2, 3, 4, 5, 6, 9]
const TRAIN := [4, 6, 8, 9, 10, 11, 12]
const COLUMNS := ["set", "mode", "zone", "wave", "win", "ticks", "size", "alive", "hp",
	"ward", "bow", "bell", "spark", "tide", "pike", "ward2", "healing", "blasts"]
var rows := 0
var errors := 0
var output: FileAccess


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	output = FileAccess.open("user://balance.csv", FileAccess.WRITE)
	if not output:
		quit(2)
		return
	output.store_csv_line(COLUMNS)
	var sets := OS.get_cmdline_user_args()
	if sets.is_empty():
		sets = PackedStringArray(["base", "branch_a", "branch_b", "long"])
	for group in sets:
		if group not in ["base", "branch_a", "branch_b", "long"]:
			quit(2)
			return
		for mode in 3:
			if group == "long":
				for wave in range(1, 61):
					_simulate(group, mode, Long.Route.region(wave), wave)
			else:
				for region in 6:
					for wave in range(1, 13):
						_simulate(group, mode, region, wave)
			output.flush()
			print(group, " ", B.MODES[mode], " / ", rows, " measured")
	output.close()
	print("Combat sweep / ", rows, " fights / failures = ", errors)
	quit(1 if errors else 0)


static func company(group: String, n: int) -> Team:
	var party := Team.new(106)
	party.wave = n
	if n == 1:
		return party
	party.units.clear()
	for i in SEATS.size():
		var arrives: int = Long.JOINS[i] if group == "long" else JOINS[i]
		if n < arrives:
			continue
		party._deploy(SEATS[i], Long.POSITIONS[i])
		var u: Dictionary = party.units.back()
		if group == "long":
			# Two lessons available at wave 3. Advance through the party in seat order.
			u.rank = 1 + int(n >= maxi(3, i + 2)) + int(n >= 9 + i)
			u.form = u.rank - 1
		elif group != "base" and n >= TRAIN[i]:
			u.rank = 2
			u.form = 1 if group == "branch_a" else 3
	return party


func _simulate(group: String, mode: int, region: int, n: int) -> void:
	var t := company(group, n)
	var b: B
	if group == "long":
		b = Long.Fight.new(n, t.units, [], {}, [], {}, region, {}, mode)
	else:
		b = B.new(n, t.units, [], {}, [], {}, region, {}, mode)
	var blasts := 0
	while b.outcome == B.PLAYING and b.tick <= 2700:
		b.advance(B.STEP)
		if not b.motion.blasts.is_empty() and b.motion.blasts.back().tick == b.tick:
			blasts += 1
	var health := 0.0
	var max_health := 0.0
	var healing := 0.0
	var standing := PackedStringArray(["", "", "", "", "", "", ""])
	for i in b.allies.size():
		var a := b.allies[i]
		health += a.hp
		max_health += a.max_hp
		healing += a.healing
		standing[i] = str(int(a.hp > 0))
	if b.outcome == B.PLAYING or not is_finite(health) or b.tick >= 2700:
		errors += 1
	var values := PackedStringArray([group, B.MODES[mode], str(region), str(n),
		str(int(b.outcome == B.WIN)), str(b.tick), str(b.allies.size()), str(b.alive(b.allies)),
		str(roundi(100 * health / max_health))])
	values.append_array(standing)
	values.append(str(roundi(healing)))
	values.append(str(blasts))
	output.store_csv_line(values)
	rows += 1
