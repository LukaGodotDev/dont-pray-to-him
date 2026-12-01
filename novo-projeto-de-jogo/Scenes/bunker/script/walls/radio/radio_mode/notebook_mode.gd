class_name NotebookMode
extends RadioMode

## Caderno aberto na parede do rádio.
##   Shift direito  = próximas duas páginas
##   Shift esquerdo = duas páginas anteriores
##   os dois Shifts = perguntar ao NPC da frequência atual sobre a pista aberta
##   segurar os dois = fechar (o RadioState volta para o SELECT)
## Cada pista começa numa página nova; texto maior que PAGE_CHAR_LIMIT continua
## na página seguinte. Criado por código no BunkerRoom.

## Limite de caracteres por página (o tamanho do texto de exemplo da cena).
const PAGE_CHAR_LIMIT := 170
const EMPTY_TEXT := "No clues written down yet.\n\nTune in a frequency and listen."

## Cada página: {"text": String, "clue": ClueData}
var pages: Array[Dictionary] = []
## Página da esquerda (sempre par: o caderno mostra duas por vez).
var page_index: int = 0
## Com duas pistas abertas, cada pergunta alterna entre elas.
var ask_turn: int = 0


func _ready() -> void:
	Notebook.clue_added.connect(_on_clue_added)


## Uma resposta pode trazer pista nova: com o caderno aberto, já aparece.
func _on_clue_added(_clue: ClueData) -> void:
	if bunker_room and bunker_room.player_book.is_open:
		_refresh()


func Enter() -> void:
	_refresh()
	bunker_room.player_book.open()
	bunker_room.creature_warning_ui.show_text("*Shifts: turn pages   |   both: ask   |   hold both: close*", 3.0)


func Exit() -> void:
	bunker_room.player_book.close()


func on_right_tapped() -> void:
	if page_index + 2 >= pages.size():
		return
	page_index += 2
	ask_turn = 0
	SoundManager.get_instance().play(SoundManager.EV_HUD_OVER)
	_show_spread()


func on_left_tapped() -> void:
	if page_index <= 0:
		return
	page_index -= 2
	ask_turn = 0
	SoundManager.get_instance().play(SoundManager.EV_HUD_BACK)
	_show_spread()


func on_both_tapped() -> void:
	ask_about_open_clue()


## Pergunta ao NPC sintonizado sobre a pista das páginas abertas.
## Se a conversa tem uma InquiryData para essa pista, toca a pergunta e a
## resposta dela; senão o NPC responde o fallback_response da conversa.
func ask_about_open_clue() -> void:
	var player := bunker_room.dialogue_player
	var data: DialogueData = player.current_dialogue_data
	if not bunker_room.power.sound_on:
		_hint("*No sound: you can't talk on the radio.*")
		return
	if data == null:
		_hint("*Nobody on this frequency to ask.*")
		return
	if player.is_playing:
		_hint("*Wait for them to finish talking.*")
		return
	var clues := get_open_clues()
	if clues.is_empty():
		_hint("*Nothing on these pages to ask about.*")
		return
	var clue: ClueData = clues[ask_turn % clues.size()]
	ask_turn += 1

	var lines: Array[DialogueLines] = []
	var inquiry := _find_inquiry(data, clue)
	if inquiry:
		if inquiry.question:
			lines.append(inquiry.question)
		lines.append_array(inquiry.response)
	else:
		lines.append(_make_question(clue))
		lines.append_array(data.fallback_response)
	print("[TESTE] PERGUNTA sobre '", clue.title, "' para ", data.resource_path, " -> ", "resposta própria" if inquiry else "fallback")
	SoundManager.get_instance().play(SoundManager.EV_HUD_CONFIRM)
	player.play_lines(lines)


## Pistas das duas páginas abertas (sem repetir, esquerda primeiro).
func get_open_clues() -> Array[ClueData]:
	var result: Array[ClueData] = []
	for i in [page_index, page_index + 1]:
		if i < pages.size():
			var clue: ClueData = pages[i]["clue"]
			if clue and not result.has(clue):
				result.append(clue)
	return result


func _find_inquiry(data: DialogueData, clue: ClueData) -> InquiryData:
	for inquiry in data.inquiries:
		if inquiry and inquiry.clue == clue:
			return inquiry
	return null


## Pergunta genérica quando a conversa não tem uma pergunta própria para a pista.
func _make_question(clue: ClueData) -> DialogueLines:
	var line := DialogueLines.new()
	line.speaker = DialogueLines.Speaker.PROTAGONIST
	line.voice = DialogueLines.Voice.NONE
	line.text = "What do you know about \"%s\"?" % clue.title
	return line


func _refresh() -> void:
	pages = build_pages(Notebook.clues)
	page_index = clampi(page_index, 0, maxi(pages.size() - 1, 0))
	page_index -= page_index % 2
	_show_spread()


func _show_spread() -> void:
	var left: String = EMPTY_TEXT if pages.is_empty() else pages[page_index]["text"]
	var right: String = pages[page_index + 1]["text"] if page_index + 1 < pages.size() else ""
	bunker_room.player_book.set_pages(left, right)


## Monta as páginas: título + texto da pista (criptografado se for o caso).
static func build_pages(clues: Array[ClueData]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for clue in clues:
		var text := "%s\n%s" % [clue.title.to_upper(), Notebook.get_display_text(clue)]
		for chunk in split_text(text, PAGE_CHAR_LIMIT):
			result.append({"text": chunk, "clue": clue})
	return result


## Quebra o texto em pedaços de até limit caracteres, sem cortar palavras
## (uma palavra maior que o limite é cortada no meio).
static func split_text(text: String, limit: int) -> PackedStringArray:
	var chunks: PackedStringArray = []
	var current := ""
	for word in text.replace("\n", "\n ").split(" ", false):
		var candidate := word if current.is_empty() else current + ("" if current.ends_with("\n") else " ") + word
		if candidate.length() <= limit:
			current = candidate
			continue
		if not current.is_empty():
			chunks.append(current.strip_edges())
		while word.length() > limit:
			chunks.append(word.substr(0, limit))
			word = word.substr(limit)
		current = word
	if not current.strip_edges().is_empty():
		chunks.append(current.strip_edges())
	return chunks


func _hint(text: String) -> void:
	bunker_room.creature_warning_ui.show_text(text, 2.0)
