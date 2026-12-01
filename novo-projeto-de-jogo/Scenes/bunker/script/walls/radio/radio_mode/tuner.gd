class_name TunerMode
extends RadioMode

signal frequency_changed(main_value: int, decimal_value: int)

const MIN_MAIN = 88
const MAX_MAIN = 108

enum Knob{MAIN, DECIMAL}


var selected_buttom: Knob = Knob.MAIN
var main_value: int = 88
var decimal_value: int = 0

func on_left_tapped() -> void:
	if selected_buttom == Knob.MAIN:
		selected_buttom = Knob.DECIMAL
	else:
		selected_buttom = Knob.MAIN
	
	print("Botão: ", Knob.keys()[selected_buttom])
	_update_highlight()
	
func on_right_tapped() -> void:
	if not bunker_room.power.sound_on:
		print("[TESTE] Sintonizador: som desligado")
		return
	if bunker_room.dialogue_player.is_playing:
		print("[TESTE] Sintonizador travado: conversa tocando")
		return
	if selected_buttom == Knob.DECIMAL:
		decimal_value = posmod(decimal_value + 1, 10)
		bunker_room.radio_3d.rotate_button_request(-1, Knob.DECIMAL)
	else:
		main_value = MIN_MAIN + posmod(main_value - MIN_MAIN + 1, MAX_MAIN - MIN_MAIN + 1)
		bunker_room.radio_3d.rotate_button_request(1, Knob.MAIN)
	print("Frequência: ", main_value, ".", decimal_value)
	frequency_changed.emit(main_value, decimal_value)
	check_frequency()
	
func on_both_tapped() -> void:
	pass

func Enter() -> void:
	_update_highlight()

func Exit() -> void:
	SelectionHighlight.clear(_all_knobs())

## O botão selecionado (MAIN ou DECIMAL) brilha em branco, pulsando.
func _update_highlight() -> void:
	var selected_knob: Node = bunker_room.radio_3d.main_button_radio if selected_buttom == Knob.MAIN else bunker_room.radio_3d.decimal_button_radio
	SelectionHighlight.select_only(_all_knobs(), selected_knob)

func _all_knobs() -> Array:
	return [bunker_room.radio_3d.main_button_radio, bunker_room.radio_3d.decimal_button_radio]
	
func get_frequency() -> int:
	return main_value * 10 + decimal_value

func check_frequency() -> void:
	for data in DayManager.get_today_dialogues():
		if get_frequency() == data.frequency:
			print("[TESTE] Sintonizou conversa: ", data.resource_path)
			bunker_room.dialogue_player.play(data)
			return
	
	bunker_room.dialogue_player.set_dialogue_data_to_null()
	
	
	
	
	
	
	
	
