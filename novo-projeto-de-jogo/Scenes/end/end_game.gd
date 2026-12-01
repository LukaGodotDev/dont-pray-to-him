class_name EndGameUI
extends Control

@onready var end_text: RichTextLabel = %EndText

const MENU_SCENE := "res://Scenes/menu/main_menu.tscn"
## Espera antes de aceitar o Shift, para um toque nervoso não pular a tela.
const INPUT_DELAY := 1.5

var can_leave: bool = false

func _ready() -> void:
	DayManager.game_ended.connect(on_end_game)
	DayManager.game_over.connect(on_game_over)
	DayManager.player_died.connect(on_player_died)
	

func on_end_game(moral: int) -> void:
	print("[TESTE] Tela de FINAL apareceu")
	# Fala do resultado da quest final (o cientista).
	var story := "Dr. Elias Varen reached the Corporation alive. Somewhere, someone is finally learning what the Children are." if DayManager.scientist_saved \
		else "Dr. Elias Varen was never found. His signal went quiet on the third night."
	end_text.text = "The End. %s\nYour morale was: %s" % [story, moral]
	show_end_screen()

func on_game_over(moral: int) -> void:
	print("[TESTE] Tela de GAME OVER apareceu")
	end_text.text = "You started the day without a single convoy.\nThe Corporation sent you to the rescue front line.\nYour morale was: %s" % moral
	show_end_screen()

func on_player_died(death_text: String) -> void:
	print("[TESTE] Tela de MORTE apareceu")
	end_text.text = "You died.\n%s" % death_text
	show_end_screen()

func show_end_screen() -> void:
	var sound := SoundManager.get_instance()
	sound.stop_music()
	# Som de derrota só quando perde (morte ou linhas de frente), não no final.
	if not end_text.text.begins_with("The End"):
		sound.play(SoundManager.EV_GAME_OVER)
	end_text.text += "\n\n[Right Shift: back to menu]"
	show()
	can_leave = false
	get_tree().create_timer(INPUT_DELAY).timeout.connect(func(): can_leave = true)

## O ShiftTranslator para quando o jogo acaba, então lê o teclado direto.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or not can_leave:
		return
	if event is InputEventKey and event.keycode == KEY_SHIFT and event.pressed and event.location == KEY_LOCATION_RIGHT:
		SoundManager.get_instance().play(SoundManager.EV_HUD_CONFIRM)
		DayManager.reset_game()
		get_tree().change_scene_to_file(MENU_SCENE)
