extends Node

signal moral_changed(amount: int)
signal day_started(day: int)
signal credits_changed(amount: int)
signal game_over(amount_moral: int)
signal game_ended(amount_moral: int)
## Morte por criatura (a derrota real do GDD). O texto vem do CreatureData.
signal player_died(death_text: String)

var current_day: int = 0
var moral: int = 0
const START_CREDITS := 5
var credits: int = START_CREDITS
var list_days_dialogue_data: Array[DayData] = [preload("res://Resources/DayData/Days/day_1.tres"),
												preload("res://Resources/DayData/Days/day_2.tres"),
												preload("res://Resources/DayData/Days/day_3.tres")
												]
var sent_today: Array[DialogueData] = []

var is_game_running: bool = false

func get_today_dialogues() -> Array[DialogueData]:
	return list_days_dialogue_data[current_day - 1].dialogues_day

func get_today_creatures() -> Array[CreatureData]:
	return list_days_dialogue_data[current_day - 1].creatures

func die(death_text: String) -> void:
	if not is_game_running:
		return
	is_game_running = false
	player_died.emit(death_text)

func change_moral(amount: int = 1) -> void:
	moral = clampi(moral + amount, -3, 3)
	moral_changed.emit(moral)
	print("[TESTE] Moral mudou ", amount, " -> agora: ", moral)

func change_credits(amount: int = 1) -> void:
	credits = clampi(credits + amount, 0, 999)
	credits_changed.emit(credits)
	print("[TESTE] Créditos mudaram ", amount, " -> agora: ", credits)

## Zera tudo para uma partida nova (chamado no começo e ao voltar ao menu).
func reset_game() -> void:
	current_day = 0
	moral = 0
	credits = START_CREDITS
	sent_today.clear()
	is_game_running = false
	Notebook.clues.clear()
	Notebook.decoded_clues.clear()
	AudioServer.set_bus_mute(0, false)

func get_today() -> DayData:
	return list_days_dialogue_data[current_day - 1]

func start_day_one() -> void:
	reset_game()
	current_day = 1
	sent_today.clear()
	is_game_running = true
	day_started.emit(current_day)
	print("[TESTE] ===== JOGO COMEÇOU | dia ", current_day, " | moral ", moral, " | créditos ", credits, " =====")

func next_day() -> void:
	print("[TESTE] DORMIR | dia ", current_day, " acabou | comboios enviados hoje: ", sent_today.size())
	if sent_today.size() <= 0:
		print("[TESTE] ===== GAME OVER: nenhum comboio enviado no dia ", current_day, " | moral ", moral, " =====")
		game_over.emit(moral)
		is_game_running = false
		return
	
	current_day += 1
	
	if current_day > list_days_dialogue_data.size():
		print("[TESTE] ===== FINAL: dia virou ", current_day, " (total de dias: ", list_days_dialogue_data.size(), ") | moral ", moral, " | créditos ", credits, " =====")
		game_ended.emit(moral)
		is_game_running = false
		return
	
	sent_today.clear()
	day_started.emit(current_day)
	print("[TESTE] ===== NOVO DIA: ", current_day, " | moral ", moral, " | créditos ", credits, " =====")

func send_convoy(data: DialogueData, coordiante: Vector2i) -> void:
	print("[TESTE] ENVIAR COMBOIO para ", coordiante, " | conversa: ", data.resource_path if data else "nenhuma")
	if not data:
		print("[TESTE] Envio cancelado: nenhuma conversa sintonizada")
		return
	
	if sent_today.has(data):
		print("[TESTE] Envio cancelado: já enviou comboio para essa conversa hoje")
		return
	
	if not data.has_coordination():
		print("[TESTE] Envio cancelado: conversa sem destino (narrativa)")
		return
	
	if data.is_filho:
		print("[TESTE] Resultado: era um FILHO")
		change_moral(-1)
		save_sent_data(data)
		return
	
	if coordiante == data.correct_coordinate:
		print("[TESTE] Resultado: ACERTOU o local")
		change_moral(1)
		change_credits(5)
	else:
		print("[TESTE] Resultado: ERROU o local | certo era ", data.correct_coordinate)
	
	save_sent_data(data)
	

func save_sent_data(data: DialogueData) -> void:
	if not sent_today.has(data):
		sent_today.append(data)






	
