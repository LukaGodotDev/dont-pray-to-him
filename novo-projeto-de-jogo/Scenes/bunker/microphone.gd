class_name Microphone
extends Node

@export var dialogue_player: DialoguePlayer

var selected_index: int = 0

func select_next() -> void:
	if Notebook.clues.is_empty():
		return
	
	selected_index = posmod(selected_index + 1, Notebook.clues.size())
	print("Selecionada: ", get_selected_clue().title)

func select_previous() -> void:
	if Notebook.clues.is_empty():
		return
	
	selected_index = posmod(selected_index - 1, Notebook.clues.size())
	print("Selecionada: ", get_selected_clue().title)

func get_selected_clue() -> ClueData:
	if Notebook.clues.is_empty():
		return null
	
	return Notebook.clues[selected_index]

func find_inquiry(clue: ClueData) -> InquiryData:
	for inquiry in dialogue_player.current_dialogue_data.inquiries:
		if inquiry != null:
			if inquiry.clue == clue:
				return inquiry
	
	return null

func ask() -> void:
	if Notebook.clues.is_empty():
		return
	
	if not dialogue_player.current_dialogue_data:
		return
	
	if dialogue_player.is_playing:
		return
	
	var clue := Notebook.clues[selected_index]
	var inquiry := find_inquiry(clue)
	
	var lines: Array[DialogueLines] = []
	if inquiry:
		if not Notebook.is_decoded(clue) or Notebook.decoded_clues.has(clue):
			lines.append(inquiry.question)
			for responses in inquiry.response:
				lines.append(responses)
		else:
			for responses in inquiry.fallback_response:
				lines.append(responses)
	else:
		lines.append(dialogue_player.current_dialogue_data.fallback_response)
	
	if lines.size() > 0:
		dialogue_player.play_lines(lines)
			
			
		



	
