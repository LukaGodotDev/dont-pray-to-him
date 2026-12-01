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
	end_text.text = "Fim de jogo, sua moral foi: %s" % moral
	show_end_screen()

func on_game_over(moral: int) -> void:
	print("[TESTE] Tela de GAME OVER apareceu")
	end_text.text = "Você foi mandado para as linhas de frente, sua moral foi: %s" % moral
	show_end_screen()

func on_player_died(death_text: String) -> void:
	print("[TESTE] Tela de MORTE apareceu")
	end_text.text = "Você morreu.\n%s" % death_text
	show_end_screen()

func show_end_screen() -> void:
	end_text.text += "\n\n[Shift direito: voltar ao menu]"
	show()
	can_leave = false
	get_tree().create_timer(INPUT_DELAY).timeout.connect(func(): can_leave = true)

## O ShiftTranslator para quando o jogo acaba, então lê o teclado direto.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or not can_leave:
		return
	if event is InputEventKey and event.keycode == KEY_SHIFT and event.pressed and event.location == KEY_LOCATION_RIGHT:
		DayManager.reset_game()
		get_tree().change_scene_to_file(MENU_SCENE)
