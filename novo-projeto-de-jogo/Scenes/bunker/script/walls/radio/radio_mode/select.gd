extends RadioMode

var current_index: int = 0
var list_modes: Array = [Modes.TUNER, Modes.SPECTROGRAM, Modes.NOTEBOOK]

func on_left_tapped() -> void:
	current_index = posmod(current_index - 1, list_modes.size())
	print("[TESTE] Selecionado: ", RadioMode.Modes.keys()[list_modes[current_index]], " (os dois Shifts para entrar)")
	_update_highlight()

func on_right_tapped() -> void:
	current_index = posmod(current_index + 1, list_modes.size())
	print("[TESTE] Selecionado: ", RadioMode.Modes.keys()[list_modes[current_index]], " (os dois Shifts para entrar)")
	_update_highlight()

func on_both_tapped() -> void:
	transition_request.emit(self, get_selected_mode())

func get_selected_mode() -> RadioMode.Modes:
	return list_modes[current_index]

func Enter() -> void:
	_update_highlight()

func Exit() -> void:
	SelectionHighlight.clear(_targets_of(Modes.TUNER) + _targets_of(Modes.SPECTROGRAM) + _targets_of(Modes.NOTEBOOK))

## A opção selecionada brilha em branco, pulsando:
## TUNER = os dois botões do rádio, SPECTROGRAM = a tela do espectrograma,
## NOTEBOOK = o caderno 3D em cima da mesa (Book3D).
func _update_highlight() -> void:
	for mode in list_modes:
		for target in _targets_of(mode):
			SelectionHighlight.set_highlight(target, mode == get_selected_mode())

func _targets_of(mode: Modes) -> Array:
	if mode == Modes.TUNER:
		return [bunker_room.radio_3d.main_button_radio, bunker_room.radio_3d.decimal_button_radio]
	if mode == Modes.NOTEBOOK:
		return [bunker_room.book_3d]
	return [bunker_room.spectrogram_scene]
