class_name BunkerPower
extends Node

## Estado das duas alavancas da parede de Controle (luz e som).
## Quem precisa saber se a luz ou o som estão ligados escuta power_changed
## ou lê light_on / sound_on. Criado pelo BunkerRoom no _ready.

signal power_changed(light_on: bool, sound_on: bool)
## Uma alavanca puxada sozinha (Shift direito na parede de Controle).
signal lever_toggled(lever: Lever, is_on: bool)
## Tudo de uma vez: os dois Shifts (false) ou o começo do dia (true).
## Só é emitido se pelo menos uma alavanca mudou.
signal all_switched(is_on: bool)
## Penalidade de desligar tudo de uma vez: as alavancas travam.
signal lock_started(seconds: float)
signal lock_ended
## Tentou puxar uma alavanca travada.
signal lever_blocked(seconds_left: float)

enum Lever{LIGHT, SOUND}

## Depois dos dois Shifts (desligar tudo), nenhuma alavanca volta por este
## tempo. Serve para o jogador não apagar tudo toda vez sem pensar.
const ALL_OFF_LOCK_SECONDS := 8.0

var lock_time_left: float = 0.0

const EMERGENCY_COLOR := Color(0.9, 0.12, 0.08)
const EMERGENCY_ENERGY_RATIO := 0.12

var light_on: bool = true
var sound_on: bool = true

var lights: Array[Light3D] = []
var _original_energy: Dictionary = {}
var _original_color: Dictionary = {}
var _light_tween: Tween
var _flicker_tween: Tween


## Guarda as luzes da cena e os valores originais delas, para poder voltar.
func setup(scene_lights: Array[Light3D]) -> void:
	lights = scene_lights
	for light in lights:
		_original_energy[light] = light.light_energy
		_original_color[light] = light.light_color


func is_on(lever: Lever) -> bool:
	if lever == Lever.LIGHT:
		return light_on
	return sound_on


func is_locked() -> bool:
	return lock_time_left > 0.0


func _process(delta: float) -> void:
	if lock_time_left <= 0.0:
		return
	lock_time_left -= delta
	if lock_time_left <= 0.0:
		lock_time_left = 0.0
		print("[TESTE] Alavancas destravaram")
		lock_ended.emit()


func toggle(lever: Lever) -> void:
	if is_locked():
		print("[TESTE] Alavanca travada por mais ", snappedf(lock_time_left, 0.1), "s")
		lever_blocked.emit(lock_time_left)
		return
	if lever == Lever.LIGHT:
		set_light(not light_on)
	else:
		set_sound(not sound_on)
	lever_toggled.emit(lever, is_on(lever))


func set_light(value: bool) -> void:
	if light_on == value:
		return
	light_on = value
	_apply_light()
	print("[TESTE] Luz ", "LIGADA" if light_on else "DESLIGADA")
	power_changed.emit(light_on, sound_on)


func set_sound(value: bool) -> void:
	if sound_on == value:
		return
	sound_on = value
	# Regra 6 do GDD: sem som, não dá para ouvir o rádio. Quem silencia o rádio
	# e o gerador no FMOD é o BunkerSounds, escutando power_changed.
	print("[TESTE] Som ", "LIGADO" if sound_on else "DESLIGADO")
	power_changed.emit(light_on, sound_on)


## Os dois Shifts juntos na parede de Controle: apaga tudo de uma vez.
func all_off() -> void:
	var changed := light_on or sound_on
	set_light(false)
	set_sound(false)
	if changed:
		all_switched.emit(false)
		lock_time_left = ALL_OFF_LOCK_SECONDS
		print("[TESTE] Alavancas TRAVADAS por ", ALL_OFF_LOCK_SECONDS, "s")
		lock_started.emit(ALL_OFF_LOCK_SECONDS)


## Começo de cada dia: tudo ligado de novo (e destravado).
func reset() -> void:
	if is_locked():
		lock_time_left = 0.0
		lock_ended.emit()
	var changed := not light_on or not sound_on
	set_light(true)
	set_sound(true)
	if changed:
		all_switched.emit(true)


## Aviso do Vigia: a luz pisca por alguns segundos (só se estiver ligada).
func flicker(duration: float) -> void:
	_stop_flicker()
	if not light_on:
		return
	_flicker_tween = create_tween().set_loops(maxi(1, int(duration / 0.3)))
	for light in lights:
		var base: float = _original_energy[light]
		_flicker_tween.tween_property(light, "light_energy", base * 0.15, 0.06)
		_flicker_tween.tween_property(light, "light_energy", base, 0.08)
		_flicker_tween.tween_interval(randf_range(0.05, 0.2))
	_flicker_tween.finished.connect(_apply_light)


func _stop_flicker() -> void:
	if _flicker_tween and _flicker_tween.is_running():
		_flicker_tween.kill()


func _apply_light() -> void:
	_stop_flicker()
	if _light_tween and _light_tween.is_running():
		_light_tween.kill()
	_light_tween = create_tween().set_parallel(true)
	for light in lights:
		var energy: float = _original_energy[light]
		var color: Color = _original_color[light]
		if not light_on:
			energy *= EMERGENCY_ENERGY_RATIO
			color = EMERGENCY_COLOR
		_light_tween.tween_property(light, "light_energy", energy, 0.15)
		_light_tween.tween_property(light, "light_color", color, 0.15)
