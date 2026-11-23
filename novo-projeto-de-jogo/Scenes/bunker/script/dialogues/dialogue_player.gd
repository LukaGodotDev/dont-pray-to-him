class_name DialoguePlayer
extends Node

signal line_started(dialogue_line: DialogueLines, duration: float)
signal clue_found(clue: ClueData)
signal dialogue_finished

var current_dialogue_data: DialogueData
var is_playing: bool = false
var duration_interval_letter: float = 0.03

func play(data: DialogueData) -> void:
	if not data:
		return
	
	if is_playing:
		return
	
	current_dialogue_data = data
	
	
	play_lines(current_dialogue_data.lines)
	

func play_lines(lines: Array[DialogueLines]) -> void:
	if is_playing:
		return
	
	is_playing = true
	
	for falas in lines:
		if falas is DialogueLines:
			var duration: float = falas.text.length() * duration_interval_letter
			line_started.emit(falas, duration)
			if falas.clue:
				clue_found.emit(falas.clue)
			#print(falas.text)
			await get_tree().create_timer(duration + 2.5).timeout
	
	is_playing = false
	dialogue_finished.emit()
	
	
