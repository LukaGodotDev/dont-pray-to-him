class_name HourSceneUI
extends Control

## Relógio digital no canto da tela. Só mostra a hora do DayClock.
## Na última hora (depois das 23:00) o número fica vermelho: hora de dormir.

const LATE_MINUTES := 23 * 60
const LATE_COLOR := "#ff3a3a"

@onready var hour_text: RichTextLabel = %HourText


func setup(clock: DayClock) -> void:
	clock.time_changed.connect(_on_time_changed)
	_on_time_changed(clock.get_total_minutes())


func _on_time_changed(total_minutes: int) -> void:
	var text := DayClock.format_time(total_minutes)
	if total_minutes >= LATE_MINUTES:
		text = "[color=%s]%s[/color]" % [LATE_COLOR, text]
	hour_text.text = text
