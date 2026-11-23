class_name DialoguePlayer
extends Node

signal line_started(line: String)
signal clue_found(clue: ClueData)
signal dialogue_finished

var current_dialogue_data: DialogueData

func play(data: DialogueData) -> void:
	if not data:
		return
	
	if data != current_dialogue_data and current_dialogue_data:
		return
	
	current_dialogue_data = data
	
	for falas in data.lines:
		if falas is DialogueLines:
			line_started.emit(falas.text)
			if falas.clue:
				clue_found.emit(falas.clue)
			#print(falas.text)
			await get_tree().create_timer(falas.duration).timeout
	
	current_dialogue_data = null
	dialogue_finished.emit()
	
	
	
