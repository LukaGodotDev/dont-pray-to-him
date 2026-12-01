class_name MainMenu
extends Control

## Menu inicial (placeholder, sem arte ainda).
## Shift esquerdo troca a opção, Shift direito confirma.
## Lê os Shifts direto do teclado: o ShiftTranslator só funciona com o jogo rodando.

const GAME_SCENE := "res://Scenes/bunker/bunker_room.tscn"
const EV_MUSIC := "event:/tracks/menu_soundtrack"

var options: PackedStringArray = ["Play", "Quit"]
var selected: int = 0
var option_labels: Array[Label] = []
var pulse_tween: Tween


func _ready() -> void:
	DayManager.reset_game()
	SoundManager.get_instance().play_music(EV_MUSIC)
	_build_ui()
	_update_selection()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.keycode == KEY_SHIFT and event.pressed and not event.echo):
		return
	if event.location == KEY_LOCATION_LEFT:
		selected = posmod(selected + 1, options.size())
		_update_selection()
		SoundManager.get_instance().play(SoundManager.EV_HUD_OVER)
	elif event.location == KEY_LOCATION_RIGHT:
		SoundManager.get_instance().play(SoundManager.EV_HUD_CONFIRM)
		_confirm()


func _confirm() -> void:
	match options[selected]:
		"Play":
			get_tree().change_scene_to_file(GAME_SCENE)
		"Quit":
			get_tree().quit()


## A opção selecionada pulsa em branco, como os objetos selecionados no jogo.
func _update_selection() -> void:
	if pulse_tween and pulse_tween.is_valid():
		pulse_tween.kill()
	for i in option_labels.size():
		var label := option_labels[i]
		label.text = ("> %s <" if i == selected else "%s") % options[i]
		label.modulate = Color(1, 1, 1) if i == selected else Color(0.55, 0.55, 0.55)
	var current := option_labels[selected]
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property(current, "modulate", Color(1.6, 1.6, 1.6), 0.45).set_trans(Tween.TRANS_SINE)
	pulse_tween.tween_property(current, "modulate", Color(1, 1, 1), 0.45).set_trans(Tween.TRANS_SINE)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.03, 0.03, 0.04)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_CENTER)
	column.offset_left = -300
	column.offset_right = 300
	column.offset_top = -180
	column.offset_bottom = 180
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 22)
	add_child(column)

	var title := Label.new()
	title.text = "DON'T PRAY TO HIM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color(0.75, 0.1, 0.1))
	column.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	column.add_child(spacer)

	for option in options:
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 32)
		column.add_child(label)
		option_labels.append(label)

	var hint := Label.new()
	hint.text = "Left Shift: switch    Right Shift: confirm"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	column.add_child(hint)
