extends Control

## FERRAMENTA DE TESTE (não faz parte do jogo).
## Toca os eventos do FMOD mostrando o segundo exato da timeline, para achar
## onde os passos acabam e o rugido começa. Abra esta cena e aperte F6.
##
## Teclas:
##   Cima / Baixo ...... escolher o evento
##   Espaço ............ tocar / parar
##   M ................. marcar o segundo atual (aparece na lista e no console)
##   Esquerda / Direita  voltar / avançar 1 segundo
##   R ................. pular para o roar_start_seconds configurado na criatura
##   C ................. limpar as marcas

const EVENTS: PackedStringArray = [
	"event:/exterior/monstro1",
	"event:/exterior/monstro2",
	"event:/exterior/monstro3",
	"event:/parede_radio/radio",
	"event:/parede_controle/gerador",
	"event:/parede_controle/alavancaLuzOn",
	"event:/parede_controle/alavancaLuzOff",
	"event:/parede_controle/alavancaGenOn",
	"event:/parede_controle/alavancaGenOff",
	"event:/parede_controle/alavancaTudoOn",
	"event:/parede_controle/alavancaTudoOff",
	"event:/parede_radio/radioBtn",
	"event:/parede_quadro/quadroUsar",
	"event:/tracks/menu_soundtrack",
	"event:/tracks/inGame_soundtrack",
]
## Criatura que usa cada evento de monstro (para mostrar o roar_start atual).
const CREATURE_OF_EVENT := {
	"event:/exterior/monstro1": "res://Resources/Creatures/vigia.tres",
	"event:/exterior/monstro2": "res://Resources/Creatures/ouvinte.tres",
	"event:/exterior/monstro3": "res://Resources/Creatures/insone.tres",
}

var selected: int = 0
var event: FmodEvent
var marks: Array[float] = []
var info_label: Label
var time_label: Label
var list_label: Label


func _ready() -> void:
	SoundManager.get_instance()  # carrega os banks
	_build_ui()
	_refresh()


func _process(_delta: float) -> void:
	var seconds := 0.0
	var playing := event != null and event.is_valid() and event.get_playback_state() != FmodServer.FMOD_STUDIO_PLAYBACK_STOPPED
	if playing:
		seconds = event.get_timeline_position() / 1000.0
	time_label.text = "%6.2f s  /  %.2f s   %s" % [seconds, _length(), "TOCANDO" if playing else "parado"]


func _unhandled_input(input: InputEvent) -> void:
	if not (input is InputEventKey and input.pressed and not input.echo):
		return
	match input.keycode:
		KEY_UP:
			_select(selected - 1)
		KEY_DOWN:
			_select(selected + 1)
		KEY_SPACE:
			_toggle_play()
		KEY_M:
			_mark()
		KEY_LEFT:
			_seek(-1.0)
		KEY_RIGHT:
			_seek(1.0)
		KEY_R:
			_jump_to_roar()
		KEY_C:
			marks.clear()
			_refresh()


func _select(index: int) -> void:
	_stop()
	selected = posmod(index, EVENTS.size())
	marks.clear()
	_refresh()


func _toggle_play() -> void:
	if event and event.is_valid() and event.get_playback_state() != FmodServer.FMOD_STUDIO_PLAYBACK_STOPPED:
		_stop()
		return
	_stop()
	event = FmodServer.create_event_instance(EVENTS[selected])
	if event:
		event.start()


func _stop() -> void:
	if event and event.is_valid():
		event.stop(FmodServer.FMOD_STUDIO_STOP_IMMEDIATE)
		event.release()
	event = null


func _seek(delta_seconds: float) -> void:
	if event == null or not event.is_valid():
		return
	var target := clampf(event.get_timeline_position() / 1000.0 + delta_seconds, 0.0, _length())
	event.set_timeline_position(int(target * 1000.0))


func _jump_to_roar() -> void:
	var roar := _configured_roar()
	if roar < 0.0:
		return
	if event == null or not event.is_valid():
		_toggle_play()
	event.set_timeline_position(int(roar * 1000.0))


func _mark() -> void:
	if event == null or not event.is_valid():
		return
	var seconds := event.get_timeline_position() / 1000.0
	marks.append(seconds)
	print("[AUDIO] ", EVENTS[selected], " marca em ", snappedf(seconds, 0.01), " s")
	_refresh()


func _length() -> float:
	var description = FmodServer.get_event(EVENTS[selected])
	return description.get_length() / 1000.0 if description else 0.0


func _configured_roar() -> float:
	var path: String = CREATURE_OF_EVENT.get(EVENTS[selected], "")
	if path.is_empty():
		return -1.0
	var creature: CreatureData = load(path)
	return creature.roar_start_seconds


func _refresh() -> void:
	var roar := _configured_roar()
	var creature_line := ""
	if roar >= 0.0:
		var creature: CreatureData = load(CREATURE_OF_EVENT[EVENTS[selected]])
		creature_line = "\nCriatura: %s | roar_start_seconds configurado: %.2f s (tecla R pula para ele)" % [creature.creature_name, roar]
	info_label.text = "Evento %d/%d:  %s%s" % [selected + 1, EVENTS.size(), EVENTS[selected], creature_line]
	var lines: PackedStringArray = []
	for i in marks.size():
		lines.append("Marca %d:  %.2f s" % [i + 1, marks[i]])
	list_label.text = "\n".join(lines) if not lines.is_empty() else "(sem marcas: aperte M enquanto toca)"


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.06, 0.06, 0.08)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 40
	column.offset_top = 30
	column.add_theme_constant_override("separation", 18)
	add_child(column)
	var help := Label.new()
	help.text = "FERRAMENTA DE ÁUDIO   Cima/Baixo: evento   Espaço: tocar/parar   M: marcar   Esq/Dir: -1/+1 s   R: ir ao rugido configurado   C: limpar"
	help.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	column.add_child(help)
	info_label = Label.new()
	info_label.add_theme_font_size_override("font_size", 22)
	column.add_child(info_label)
	time_label = Label.new()
	time_label.add_theme_font_size_override("font_size", 64)
	time_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	column.add_child(time_label)
	list_label = Label.new()
	list_label.add_theme_font_size_override("font_size", 22)
	column.add_child(list_label)
