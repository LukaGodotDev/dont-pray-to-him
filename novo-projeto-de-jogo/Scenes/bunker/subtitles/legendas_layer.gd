class_name LegendasLayer
extends Control

@onready var line_text: RichTextLabel = %LineText
@onready var background_panel: Panel = %BackgroundSubtitlesPanel

@onready var dialogue_player: DialoguePlayer = %DialoguePlayer

var typing_tween: Tween
var reading_interval: float = 0.03

func _ready() -> void:
	connect_signals()

func connect_signals() -> void:
	if dialogue_player:
		dialogue_player.line_started.connect(print_line)
		dialogue_player.dialogue_finished.connect(dialogue_finished)


func print_line(dialogue_line: DialogueLines, duration: float) -> void:
	line_text.text = dialogue_line.text
	line_text.visible_ratio = 0.000
	show()
	
	#intervalo entre as letras escritas na tela = total de segundos/total de letras
	var current_interval: float = duration
	
	if typing_tween and typing_tween.is_running():
		typing_tween.kill()
	
	typing_tween = create_tween()
	typing_tween.tween_property(line_text,"visible_ratio", 1.0, current_interval)
	
	

func dialogue_finished() -> void:
	hide()
	line_text.text = ""
	line_text.visible_ratio = 0.000
	
	
	
	
	
	
	
	
