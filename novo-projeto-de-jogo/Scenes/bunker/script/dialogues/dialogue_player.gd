class_name DialoguePlayer
extends Node

signal line_started(dialogue_line: DialogueLines, duration: float)
signal clue_found(clue: ClueData)
signal dialogue_finished
## A conversa sintonizada mudou (null = nenhuma). O espectrograma escuta isto.
signal dialogue_changed(data: DialogueData)

var current_dialogue_data: DialogueData
var is_playing: bool = false
var duration_interval_letter: float = 0.03

func play(data: DialogueData) -> void:
	if not data:
		return
	
	if is_playing:
		return
	
	current_dialogue_data = data
	dialogue_changed.emit(data)
	
	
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
	
	finish_dialogue()

func finish_dialogue() -> void:
	is_playing = false
	dialogue_finished.emit()

func set_dialogue_data_to_null() -> void:
	if not is_playing and current_dialogue_data != null:
		current_dialogue_data = null
		dialogue_changed.emit(null)
	
