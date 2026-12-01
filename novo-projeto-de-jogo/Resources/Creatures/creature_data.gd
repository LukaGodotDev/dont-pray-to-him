class_name CreatureData
extends Resource

## Uma criatura que ronda o bunker. O GD ajusta tudo pelo Inspector.

## O que atrai a criatura. É isso que o jogador precisa DESLIGAR.
## BOTH = ela vê e ouve: luz E som desligados.
enum Attraction{LIGHT, SOUND, BOTH}

@export var attracted_by: Attraction = Attraction.LIGHT
@export var creature_name: String = ""
## Evento do FMOD com os passos e o rugido desta criatura.
@export var sound_event: String = "event:/exterior/monstro1"
## Criatura "maior": aviso com tremor de câmera e texto em vermelho.
@export var is_major: bool = false

@export_group("Aviso")
## Texto que aparece quando ela chega (placeholder do som/efeito).
@export_multiline var warning_text: String = ""
## Segundo do sound_event (timeline do FMOD) onde os passos acabam e o
## RUGIDO começa. Ajuste de ouvido: se os passos são cortados, aumente; se o
## rugido começa antes de ela chegar na porta, diminua.
@export var roar_start_seconds: float = 14.0
## Ligado: o aviso dura os passos do áudio (até roar_start_seconds) e ela
## chega na porta exatamente quando o rugido começa. Desligado: usa warning_time.
@export var warning_matches_sound: bool = true
## Segundos de aviso ANTES dos passos começarem (ela ainda longe: só a luz ou o
## rádio piscando). Aumenta o tempo até a porta sem cortar o áudio.
@export var approach_extra_seconds: float = 4.0
## Segundos de aviso quando warning_matches_sound está desligado.
@export var warning_time: float = 9.0

@export_group("À espreita")
@export_multiline var lurk_text: String = ""
## Ligado: ela fica na porta enquanto o rugido toca e só se afasta quando
## faltam leave_tail_seconds para o áudio acabar.
## Desligado: fica um tempo sorteado entre lurk_time e lurk_time_max.
## Mexer em QUALQUER alavanca nessa fase mata (ela percebe).
@export var lurk_matches_sound: bool = true
## Segundo do sound_event em que ela SAI da porta (0 = usar leave_tail_seconds).
@export var leave_at_seconds: float = 0.0
@export var leave_tail_seconds: float = 3.0
@export var lurk_time: float = 6.0
@export var lurk_time_max: float = 10.0

@export_group("Saída e morte")
@export_multiline var leave_text: String = ""
## Texto da tela de fim se o jogador morrer para ela.
@export_multiline var death_text: String = ""
## Texto se morrer por mexer numa alavanca com ela na porta.
@export_multiline var noticed_text: String = ""


## Quanto tempo o jogador tem até ela chegar na porta.
func get_warning_time() -> float:
	if warning_matches_sound and roar_start_seconds > 0.0:
		return approach_extra_seconds + roar_start_seconds
	return warning_time


## Quanto tempo ela fica na porta.
func get_lurk_time() -> float:
	if lurk_matches_sound and leave_at_seconds > roar_start_seconds:
		return leave_at_seconds - roar_start_seconds
	if lurk_matches_sound and FmodServer.check_event_path(sound_event):
		var length := FmodServer.get_event(sound_event).get_length() / 1000.0
		var roar := length - roar_start_seconds - leave_tail_seconds
		if roar > 1.0:
			return roar
	return randf_range(lurk_time, maxf(lurk_time, lurk_time_max))


func wants_light_off() -> bool:
	return attracted_by == Attraction.LIGHT or attracted_by == Attraction.BOTH


func wants_sound_off() -> bool:
	return attracted_by == Attraction.SOUND or attracted_by == Attraction.BOTH


## O sistema que atrai a criatura está ligado?
func is_attracted(power: BunkerPower) -> bool:
	return (wants_light_off() and power.light_on) or (wants_sound_off() and power.sound_on)
