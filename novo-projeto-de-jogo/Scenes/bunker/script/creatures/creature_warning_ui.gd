class_name CreatureWarningUI
extends CanvasLayer

## Texto em itálico no topo da tela, placeholder dos avisos sonoros e visuais
## das criaturas (até a música mandar os sons). Criado pelo BunkerRoom.

var label: Label
var fade_tween: Tween


func _ready() -> void:
	layer = 11  # acima do boletim (10): o aviso de criatura aparece mesmo com o boletim do Tab aberto
	label = Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 40
	label.offset_bottom = 120
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.modulate.a = 0.0
	add_child(label)


const NORMAL_COLOR := Color(0.95, 0.85, 0.6)
const URGENT_COLOR := Color(1.0, 0.25, 0.2)


## urgent = criatura "maior": texto vermelho e maior.
func show_text(text: String, hold: float = 3.0, urgent: bool = false) -> void:
	if text.is_empty():
		return
	label.text = text
	label.add_theme_color_override("font_color", URGENT_COLOR if urgent else NORMAL_COLOR)
	label.add_theme_font_size_override("font_size", 34 if urgent else 28)
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()
	fade_tween = create_tween()
	fade_tween.tween_property(label, "modulate:a", 1.0, 0.3)
	fade_tween.tween_interval(hold)
	fade_tween.tween_property(label, "modulate:a", 0.0, 0.8)


func clear() -> void:
	if fade_tween and fade_tween.is_running():
		fade_tween.kill()
	label.modulate.a = 0.0
