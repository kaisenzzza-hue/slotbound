extends RefCounted
## Independent immutable export from BellwoodPreview/source-art/items.csv.
var rows: Array[PackedStringArray] = []


func _init() -> void:
	var file := FileAccess.open("res://tests/fixtures/preview_items.csv", FileAccess.READ)
	file.get_csv_line()
	while file.get_position() < file.get_length():
		var row := file.get_csv_line()
		if row.size() >= 15:
			rows.append(row)


func price(id: int) -> int:
	return rows[id][5].to_int()


func count(id: int) -> int:
	return rows[id][8].to_int()


func stat(id: int, lv: int) -> String:
	return rows[id][7 + lv * 2].to_upper()


func effect(id: int, lv: int) -> String:
	return rows[id][8 + lv * 2].to_upper()


func magnitude(id: int, lv: int) -> float:
	return stat(id, lv).replace("%", "").replace("S", "").to_float()
