class_name CreatureDirector
extends Node

## Decide quando as criaturas do dia aparecem e confere se o jogador reagiu.
## Ciclo de cada aparição:
##   WAITING  -> timer aleatório até a próxima criatura
##   WARNING  -> aviso (ela andando até a porta); o jogador tem warning_time
##               segundos para desligar o que atrai a criatura
##   LURKING  -> parada na porta. Morre se:
##                 - o que atrai a criatura estiver ligado, ou
##                 - o jogador mexer em QUALQUER alavanca (ela percebe o barulho)
##   (volta para WAITING, ou IDLE se acabaram as criaturas do dia)
## As criaturas de cada dia vêm do DayData (campo creatures).
## Os efeitos (luz piscando, rádio, tremor) ficam no CreatureTells.

signal creature_warned(data: CreatureData)
signal creature_lurking(data: CreatureData)
signal creature_left(data: CreatureData)
signal player_killed(data: CreatureData)

enum Phase{IDLE, WAITING, WARNING, LURKING}

## Folga do timer de reserva quando a chegada é sincronizada com o rugido.
const ROAR_SYNC_MARGIN := 1.0

## TESTE: true = a primeira criatura vem 1 s depois de fechar o boletim, e as
## seguintes 5 s depois da anterior ir embora. DESLIGAR (false) ANTES DO EXPORT.
const TESTE_CRIATURA_RAPIDA := false

## A criatura precisa ter ido embora pelo menos isto (segundos reais) antes da
## meia-noite. Se não der tempo, ela não vem mais hoje.
const MIDNIGHT_SAFE_MARGIN := 15.0

## Segundos de paz no começo do dia antes da primeira criatura.
@export var first_delay_range := Vector2(30.0, 45.0)
## Intervalo entre uma criatura ir embora e a próxima chegar.
@export var between_delay_range := Vector2(25.0, 45.0)


func _ready() -> void:
	if TESTE_CRIATURA_RAPIDA:
		first_delay_range = Vector2(1.0, 1.0)
		between_delay_range = Vector2(5.0, 5.0)
		push_warning("CreatureDirector: TESTE_CRIATURA_RAPIDA ligado (desligar antes do export)")

var power: BunkerPower
var warning_ui: CreatureWarningUI
var bulletin_ui: BulletinUI
var day_clock: DayClock

var queue: Array[CreatureData] = []
var current: CreatureData
var phase: Phase = Phase.IDLE
var timer: float = 0.0


func setup(bunker_power: BunkerPower, ui: CreatureWarningUI, bulletin: BulletinUI = null, clock: DayClock = null) -> void:
	power = bunker_power
	warning_ui = ui
	bulletin_ui = bulletin
	day_clock = clock
	DayManager.day_started.connect(_on_day_started)
	power.lever_toggled.connect(func(_lever: BunkerPower.Lever, _is_on: bool): _on_lever_touched())
	power.all_switched.connect(func(_is_on: bool): _on_lever_touched())


func _on_day_started(_day: int) -> void:
	start_day(DayManager.get_today_creatures())


func start_day(creatures: Array[CreatureData]) -> void:
	queue = creatures.duplicate()
	current = null
	if warning_ui:
		warning_ui.clear()
	print("[TESTE] Criaturas hoje: ", queue.size())
	_schedule_next(first_delay_range)


func _process(delta: float) -> void:
	if not DayManager.is_game_running or phase == Phase.IDLE:
		return
	# Lendo o boletim: o tempo das criaturas não corre.
	if bulletin_ui and bulletin_ui.is_pausing():
		return
	if day_clock and day_clock.sleeping:
		return

	timer -= delta

	match phase:
		Phase.WAITING:
			if timer <= 0.0:
				_start_warning()
		Phase.WARNING:
			if timer <= 0.0:
				_start_lurking()
		Phase.LURKING:
			if current.is_attracted(power):
				_kill_player(current.death_text)
				return
			if timer <= 0.0:
				_leave()


## Com a criatura na porta, puxar qualquer alavanca faz barulho: ela percebe.
## (Isso impede o jogador de desligar e religar tudo sem pensar.)
func _on_lever_touched() -> void:
	if phase != Phase.LURKING or current == null:
		return
	var text := current.noticed_text if not current.noticed_text.is_empty() else current.death_text
	_kill_player(text)


func _schedule_next(delay_range: Vector2) -> void:
	if queue.is_empty():
		phase = Phase.IDLE
		return
	phase = Phase.WAITING
	timer = randf_range(delay_range.x, delay_range.y)
	print("[TESTE] Próxima criatura em ", snappedf(timer, 0.1), "s")


## Tempo total da visita (andar até a porta + ficar na porta + sair).
func _visit_seconds(data: CreatureData) -> float:
	return data.get_warning_time() + data.get_lurk_time() + data.leave_tail_seconds


## Uma criatura chegando ou na porta?
func is_busy() -> bool:
	return phase == Phase.WARNING or phase == Phase.LURKING


## Hora de dormir: a criatura atual vai embora e não vem mais ninguém hoje.
func cancel_for_sleep() -> void:
	if is_busy() and current:
		warning_ui.clear()
		creature_left.emit(current)
	current = null
	queue.clear()
	phase = Phase.IDLE


func _start_warning() -> void:
	# Perto da meia-noite nenhuma criatura aparece (não dá tempo de ir embora).
	if day_clock and day_clock.get_seconds_left() < _visit_seconds(queue.front()) + MIDNIGHT_SAFE_MARGIN:
		print("[TESTE] Perto da meia-noite: nenhuma criatura vem mais hoje")
		queue.clear()
		phase = Phase.IDLE
		return
	current = queue.pop_front()
	phase = Phase.WARNING
	timer = current.get_warning_time()
	# Sincronizado com o áudio: quem anuncia a chegada é o rugido começando
	# (BunkerSounds chama on_roar_started). O timer fica como reserva, com folga,
	# para o caso de o som não tocar.
	if current.warning_matches_sound:
		timer += ROAR_SYNC_MARGIN
	print("[TESTE] CRIATURA AVISO: ", current.creature_name, " | desligue ", CreatureData.Attraction.keys()[current.attracted_by], " em ", current.get_warning_time(), "s")
	warning_ui.show_text(current.warning_text, current.get_warning_time(), current.is_major)
	creature_warned.emit(current)


## O rugido começou no áudio: ela chegou na porta AGORA.
func on_roar_started() -> void:
	if phase == Phase.WARNING:
		_start_lurking()


func _start_lurking() -> void:
	phase = Phase.LURKING
	timer = current.get_lurk_time()
	print("[TESTE] CRIATURA À ESPREITA: ", current.creature_name, " por ", snappedf(timer, 0.1), "s")
	warning_ui.show_text(current.lurk_text, timer - 1.0, current.is_major)
	creature_lurking.emit(current)


func _leave() -> void:
	print("[TESTE] CRIATURA FOI EMBORA: ", current.creature_name)
	warning_ui.show_text(current.leave_text, 2.5)
	creature_left.emit(current)
	current = null
	_schedule_next(between_delay_range)


func _kill_player(death_text: String) -> void:
	print("[TESTE] ===== MORTE: ", current.creature_name, " =====")
	phase = Phase.IDLE
	warning_ui.clear()
	player_killed.emit(current)
	DayManager.die(death_text)
