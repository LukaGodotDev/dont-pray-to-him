class_name DayClock
extends Node

## Relógio do dia: 6 minutos reais vão das 06:00 AM até a meia-noite.
## Para quando o boletim está aberto, quando o jogador está dormindo e quando
## o jogo acabou. Na meia-noite avisa (midnight_reached) e o BunkerRoom
## obriga o jogador a dormir.
## Criado por código no BunkerRoom.

## Avisa só quando o minuto mostrado muda (o relógio da tela escuta isto).
signal time_changed(total_minutes: int)
signal midnight_reached

## Duração do dia em segundos reais.
const DAY_SECONDS := 360.0
const START_HOUR := 6
const END_HOUR := 24

## TESTE: true = o dia dura 60 s, para testar a meia-noite rápido.
## DESLIGAR (false) ANTES DO EXPORT.
const TESTE_DIA_CURTO := false

var bulletin_ui: BulletinUI
var elapsed: float = 0.0
## Ligado durante o efeito de dormir (piscadas + olhos fechados).
var sleeping: bool = false
var midnight_sent: bool = false
var last_minute: int = -1


func setup(bulletin: BulletinUI) -> void:
	bulletin_ui = bulletin
	DayManager.day_started.connect(func(_day: int): start_day())


func start_day() -> void:
	elapsed = 0.0
	sleeping = false
	midnight_sent = false
	last_minute = -1
	_emit_time()


func get_day_seconds() -> float:
	return 60.0 if TESTE_DIA_CURTO else DAY_SECONDS


## Segundos reais que faltam para a meia-noite.
func get_seconds_left() -> float:
	return maxf(get_day_seconds() - elapsed, 0.0)


## Minutos desde 00:00 (06:00 = 360, meia-noite = 1440).
func get_total_minutes() -> int:
	var progress := clampf(elapsed / get_day_seconds(), 0.0, 1.0)
	return START_HOUR * 60 + int(progress * (END_HOUR - START_HOUR) * 60)


func is_running() -> bool:
	if sleeping or not DayManager.is_game_running:
		return false
	return not (bulletin_ui and bulletin_ui.is_pausing())


func _process(delta: float) -> void:
	if not is_running() or midnight_sent:
		return
	elapsed += delta
	_emit_time()
	if elapsed >= get_day_seconds():
		midnight_sent = true
		print("[TESTE] MEIA-NOITE: hora de dormir")
		midnight_reached.emit()


func _emit_time() -> void:
	var minutes := get_total_minutes()
	if minutes != last_minute:
		last_minute = minutes
		time_changed.emit(minutes)


## 06:00 AM, 11:59 PM, 12:00 AM (meia-noite)...
static func format_time(total_minutes: int) -> String:
	var hour_24 := (total_minutes / 60) % 24
	var minute := total_minutes % 60
	var suffix := "AM" if hour_24 < 12 else "PM"
	var hour_12 := hour_24 % 12
	if hour_12 == 0:
		hour_12 = 12
	return "%02d:%02d %s" % [hour_12, minute, suffix]
