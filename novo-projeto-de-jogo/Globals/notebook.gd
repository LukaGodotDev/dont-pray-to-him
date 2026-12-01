extends Node

signal clue_added(clue: ClueData)
signal clue_decoded(clue: ClueData)

var clues: Array[ClueData] = []
var decoded_clues: Array[ClueData] = []

func add_clue(clue: ClueData) -> void:
	if clues.has(clue):
		print("It's not possible to add an already included clue")
		return
	
	clues.append(clue)
	clue_added.emit(clue)

func has_clue(clue: ClueData) -> bool:
	return clues.has(clue)

func decode(clue: ClueData) -> void:
	if clues.has(clue) and not decoded_clues.has(clue):
		decoded_clues.append(clue)
		clue_decoded.emit(clue)
	
func is_decoded(clue: ClueData) -> bool:
	if not clue.is_encrypted or decoded_clues.has(clue):
		return true
	
	return false
	
func get_display_text(clue: ClueData) -> String:
	if clues.has(clue) and not clue.is_encrypted:
		return clue.decoded_text
	
	if decoded_clues.has(clue):
		return clue.decoded_text
	
	if clues.has(clue) and not decoded_clues.has(clue):
		return clue.get_encrypted()
	
	return ""
	
	
	
	
	
	
	
