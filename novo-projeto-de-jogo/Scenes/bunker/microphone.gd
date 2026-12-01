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
	
	var clue := get_selected_clue()
	var inquiry := find_inquiry(clue)
	
	var lines: Array[DialogueLines] = []
	if inquiry:
		if not inquiry.requires_decoded or Notebook.is_decoded(clue):
			lines.append(inquiry.question)
			lines.append_array(inquiry.response)
				
		else:
			lines.append_array(inquiry.fallback_response)
	else:
		lines.append_array(dialogue_player.current_dialogue_data.fallback_response)
	
	if lines.size() > 0:
		dialogue_player.play_lines(lines)
			
			
		



	
