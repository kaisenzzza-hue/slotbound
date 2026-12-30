extends "res://arena/lodge_panel.gd"
## Shared field and Home controls. Audio preferences are independent of both campaigns.
const Sound := preload("res://arena/sound.gd")
var sound: Sound
var audio_return := ""


func _audio_panel() -> void:
	panel(81, 28, 478, 303, PLUM, PAPER)
	cut(90, 37, 460, 43, DARK)
	label("AUDIO", 111, 50, LIGHT, 2)
	var message := "MUTED" if sound.muted or sound.levels[0] == 0 else "BELLWOOD WATCH"
	if sound.unsaved:
		message = "SETTINGS UNSAVED"
	label(message, 191, 54, CORAL if sound.unsaved else GOLD)
	_button("mute", Rect2i(374, 43, 158, 30), "UNMUTE" if sound.muted else "MUTE ALL",
		RUBY if sound.muted else JADE, LIGHT)
	for row in 4:
		var y := 90 + row * 37
		var color: Color = [GOLD, MINT, CORAL, BLUE][row]
		var value: int = sound.levels[row]
		label(["MASTER", "MUSIC", "EFFECTS", "AMBIENCE"][row], 111, y + 10, color)
		_button("less%d" % row, Rect2i(185, y, 34, 29), "-")
		for part in 10:
			var ink := color if value > part * 10 else RIM
			box(230 + part * 20, y + 7, 17, 14, ink)
		_button("more%d" % row, Rect2i(436, y, 34, 29), "+")
		center("%d%%" % value, 503, y + 10, WHITE)
	center("TAB / CHOOSE     LEFT AND RIGHT / ADJUST", 320, 247, MUTED)
	_button("back", Rect2i(107, 275, 137, 36), "< BACK", JADE, MINT)
	_button("listen", Rect2i(251, 275, 137, 36), "TEST BELL", PLUM, GOLD,
		not sound.muted and sound.levels[0] > 0 and sound.levels[2] > 0)
	_button("defaults", Rect2i(395, 275, 137, 36), "DEFAULTS")


func _adjust(row: int, direction: int) -> void:
	sound.set_level(row, sound.levels[row] + 10 * direction)
	sound.cue("tap")
	focus_key = ("less" if direction < 0 else "more") + str(row)
	targets.clear()
	queue_redraw()


func _audio_action(key: String) -> void:
	if key.begins_with("less") or key.begins_with("more"):
		_adjust(key.right(1).to_int(), -1 if key.begins_with("less") else 1)
	elif key == "mute":
		sound.toggle_mute()
		sound.cue("tap")
	elif key == "listen":
		sound.cue("bell")
	elif key == "defaults":
		sound.reset()
		sound.cue("tap")
	targets.clear()
	queue_redraw()
