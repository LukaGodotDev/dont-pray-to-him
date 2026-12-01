extends Node

signal moral_changed(amount: int)
signal day_started(day: int)
## Quantidade de comboios disponíveis mudou (o quadro ao lado do mapa escuta).
signal convoys_changed(amount: int)
signal game_over(amount_moral: int)
signal game_ended(amount_moral: int)
## Morte por criatura (a derrota real do GDD). O texto vem do CreatureData.
signal player_died(death_text: String)

## Níveis de moral do GDD: Ruim (-3 ou menos), Neutro (-2 a 2), Bom (3 ou mais).
enum MoralLevel{BAD, NEUTRAL, GOOD}
const MORAL_GOOD := 3
const MORAL_BAD := -3
## Peso mínimo da quest principal na moral (secundária = moral_weight, padrão 1).
const MAIN_QUEST_MORAL := 2
## Comboios que a Corporação entrega no fim de cada dia (e no começo do dia 1),
## pela moral: Ruim 0, Neutro 1, Bom 2. Começar um dia sem comboio = game over.
const CONVOYS_BY_MORAL := {
	MoralLevel.BAD: 0,
	MoralLevel.NEUTRAL: 1,
	MoralLevel.GOOD: 2,
}

var current_day: int = 0
var moral: int = 0
## Comboios disponíveis para enviar. Cada envio gasta 1.
var convoys: int = 0
var list_days_dialogue_data: Array[DayData] = [preload("res://Resources/DayData/Days/day_1.tres"),
												preload("res://Resources/DayData/Days/day_2.tres"),
												preload("res://Resources/DayData/Days/day_3.tres")
												]
var sent_today: Array[DialogueData] = []
## O cientista (quest final) foi resgatado? Muda o texto do final.
var scientist_saved: bool = false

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
	moral = clampi(moral + amount, MORAL_BAD, MORAL_GOOD)
	moral_changed.emit(moral)
	print("[TESTE] Moral mudou ", amount, " -> agora: ", moral, " (", MoralLevel.keys()[get_moral_level()], ")")

func get_moral_level() -> MoralLevel:
	if moral >= MORAL_GOOD:
		return MoralLevel.GOOD
	if moral <= MORAL_BAD:
		return MoralLevel.BAD
	return MoralLevel.NEUTRAL

func set_convoys(amount: int) -> void:
	convoys = maxi(amount, 0)
	convoys_changed.emit(convoys)
	print("[TESTE] Comboios disponíveis: ", convoys)

## A Corporação entrega os comboios conforme a moral.
func receive_daily_convoys() -> void:
	var amount: int = CONVOYS_BY_MORAL[get_moral_level()]
	print("[TESTE] Corporação entregou ", amount, " comboio(s) (moral ", MoralLevel.keys()[get_moral_level()], ")")
	set_convoys(convoys + amount)

## Zera tudo para uma partida nova (chamado no começo e ao voltar ao menu).
func reset_game() -> void:
	current_day = 0
	moral = 0
	convoys = 0
	scientist_saved = false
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
	receive_daily_convoys()
	day_started.emit(current_day)
	print("[TESTE] ===== JOGO COMEÇOU | dia ", current_day, " | moral ", moral, " | comboios ", convoys, " =====")

## Fim do dia: recebe os comboios da moral. Se mesmo assim o dia seguinte
## começaria sem nenhum comboio, é game over (GDD: regra 10).
func next_day() -> void:
	print("[TESTE] DORMIR | dia ", current_day, " acabou | comboios enviados hoje: ", sent_today.size())
	current_day += 1

	if current_day > list_days_dialogue_data.size():
		print("[TESTE] ===== FINAL: dia virou ", current_day, " (total de dias: ", list_days_dialogue_data.size(), ") | moral ", moral, " | comboios ", convoys, " =====")
		game_ended.emit(moral)
		is_game_running = false
		return

	receive_daily_convoys()
	if convoys <= 0:
		print("[TESTE] ===== GAME OVER: começou o dia ", current_day, " sem comboios | moral ", moral, " =====")
		game_over.emit(moral)
		is_game_running = false
		return

	sent_today.clear()
	day_started.emit(current_day)
	print("[TESTE] ===== NOVO DIA: ", current_day, " | moral ", moral, " | comboios ", convoys, " =====")

## Envia um comboio. Devolve o texto curto para mostrar na tela.
## Envio válido gasta 1 comboio. Acertou (pessoa, local certo) = moral +1;
## era um Filho ou local errado = moral -1.
func send_convoy(data: DialogueData, coordiante: Vector2i) -> String:
	print("[TESTE] ENVIAR COMBOIO para ", coordiante, " | conversa: ", data.resource_path if data else "nenhuma")
	if convoys <= 0:
		print("[TESTE] Envio cancelado: sem comboios")
		return "*No convoys available.*"

	if not data:
		print("[TESTE] Envio cancelado: nenhuma conversa sintonizada")
		return "*No frequency tuned in to send the convoy to.*"

	if sent_today.has(data):
		print("[TESTE] Envio cancelado: já enviou comboio para essa conversa hoje")
		return "*A convoy was already sent to this frequency today.*"

	if not data.has_coordination():
		print("[TESTE] Envio cancelado: conversa sem destino (narrativa)")
		return "*This transmission is not asking for rescue.*"

	set_convoys(convoys - 1)
	save_sent_data(data)

	var weight := get_moral_weight(data)
	if data.is_filho:
		print("[TESTE] Resultado: era um FILHO")
		change_moral(-weight)
	elif coordiante == data.correct_coordinate:
		print("[TESTE] Resultado: ACERTOU o local")
		change_moral(weight)
		if data.is_final_quest:
			scientist_saved = true
			print("[TESTE] ===== CIENTISTA RESGATADO =====")
		if not data.is_main_quest and data.convoy_reward > 0:
			set_convoys(convoys + data.convoy_reward)
	else:
		print("[TESTE] Resultado: ERROU o local | certo era ", data.correct_coordinate)
		change_moral(-weight)
	return "*Convoy sent.*"


## Quest principal vale o dobro da secundária na moral (mínimo 2).
func get_moral_weight(data: DialogueData) -> int:
	if data.is_main_quest:
		return maxi(data.moral_weight, MAIN_QUEST_MORAL)
	return data.moral_weight


func save_sent_data(data: DialogueData) -> void:
	if not sent_today.has(data):
		sent_today.append(data)
