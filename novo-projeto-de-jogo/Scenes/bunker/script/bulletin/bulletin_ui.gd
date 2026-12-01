class_name BulletinUI
extends CanvasLayer

## Boletim da Corporação, aberto no começo de cada dia (GDD 6.2 "Boletins").
## O texto vem do DayData (bulletin_title e bulletin_text). Páginas são
## separadas por uma linha com "---".
## Shift direito: próxima página (na última, fecha). Shift esquerdo: volta.
## Enquanto está aberto, a sala não recebe input e as criaturas não contam tempo.
## Criado por código pelo BunkerRoom (a arte ainda não existe).

signal closed

const PAGE_SEPARATOR := "---"
## Logo da Humanity Saving Corporation (fundo transparente).
const HSC_LOGO := preload("res://Assets/Sprites/HSC_Logo_sem_fundo.png")
const STAMP_COLOR := Color(0.7, 0.08, 0.06)

var is_open: bool = false
## false = aberto pelo Tab (o jogo continua correndo).
var pauses_game: bool = true
var pages: PackedStringArray = []
var page_index: int = 0

var title_label: Label
var body_label: RichTextLabel
var footer_label: Label
var page_label: Label


func _ready() -> void:
	layer = 10
	_build_ui()
	visible = false
	ShiftTranslator.right_tapped.connect(_on_right)
	ShiftTranslator.left_tapped.connect(_on_left)


## Boletim aberto pelo Tab (consulta rápida): o tempo e as criaturas continuam.
func is_pausing() -> bool:
	return is_open and pauses_game


## pause = false no Tab: consulta rápida sem pausar o jogo.
func open(title: String, text: String, pause: bool = true) -> void:
	pages = _split_pages(text)
	if pages.is_empty():
		return
	pauses_game = pause
	# Todo boletim termina com a tabela para traduzir os textos criptografados.
	pages.append(Cipher.table_page())
	title_label.text = title
	page_index = 0
	is_open = true
	visible = true
	_show_page()
	print("[TESTE] Boletim aberto: ", title, " (", pages.size(), " páginas)")


func close() -> void:
	visible = false
	# Fecha no fim do frame: o mesmo toque de Shift que fechou o boletim
	# não pode chegar na sala e girar a câmera.
	set_deferred("is_open", false)
	closed.emit()
	print("[TESTE] Boletim fechado")


func _on_right() -> void:
	if not is_open or not visible:
		return
	if page_index >= pages.size() - 1:
		SoundManager.get_instance().play(SoundManager.EV_HUD_CONFIRM)
		close()
		return
	SoundManager.get_instance().play(SoundManager.EV_HUD_OVER)
	page_index += 1
	_show_page()


func _on_left() -> void:
	if not is_open or not visible or page_index == 0:
		return
	SoundManager.get_instance().play(SoundManager.EV_HUD_BACK)
	page_index -= 1
	_show_page()


func _show_page() -> void:
	body_label.text = pages[page_index]
	page_label.text = "%d / %d" % [page_index + 1, pages.size()]
	var is_last := page_index >= pages.size() - 1
	var back := "Left Shift: back    " if page_index > 0 else ""
	footer_label.text = back + ("Right Shift: close" if is_last else "Right Shift: next page")
	if not pauses_game:
		footer_label.text += "    Tab: close"


func _split_pages(text: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for part in text.split(PAGE_SEPARATOR):
		var clean := part.strip_edges()
		if not clean.is_empty():
			result.append(clean)
	return result


func _build_ui() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.75)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var paper := PanelContainer.new()
	paper.set_anchors_preset(Control.PRESET_CENTER)
	paper.offset_left = -380
	paper.offset_top = -230
	paper.offset_right = 380
	paper.offset_bottom = 230
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.86, 0.82, 0.70)
	style.border_color = Color(0.25, 0.2, 0.15)
	style.set_border_width_all(4)
	style.set_content_margin_all(32)
	paper.add_theme_stylebox_override("panel", style)
	shade.add_child(paper)

	# Cara de arquivo confidencial da Corporação: logo grande e apagada no
	# fundo da folha (marca d'água), logo pequena no canto e carimbo vermelho.
	var watermark := TextureRect.new()
	watermark.texture = HSC_LOGO
	watermark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	watermark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	watermark.modulate = Color(1, 1, 1, 0.07)
	watermark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(watermark)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	paper.add_child(column)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_color", Color(0.45, 0.05, 0.05))
	column.add_child(title_label)

	body_label = RichTextLabel.new()
	body_label.bbcode_enabled = true
	body_label.fit_content = false
	body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_label.add_theme_font_size_override("normal_font_size", 22)
	body_label.add_theme_color_override("default_color", Color(0.12, 0.1, 0.08))
	column.add_child(body_label)

	var bottom := HBoxContainer.new()
	column.add_child(bottom)
	footer_label = Label.new()
	footer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_label.add_theme_font_size_override("font_size", 18)
	footer_label.add_theme_color_override("font_color", Color(0.3, 0.25, 0.2))
	bottom.add_child(footer_label)
	page_label = Label.new()
	page_label.add_theme_font_size_override("font_size", 18)
	page_label.add_theme_color_override("font_color", Color(0.3, 0.25, 0.2))
	bottom.add_child(page_label)

	# Logo e carimbo por cima da folha (adicionados depois dela).
	_build_confidential_marks(shade)


## Logo da HSC no canto de cima à esquerda e carimbo "CONFIDENTIAL" torto
## no canto de cima à direita. Posições relativas ao centro da tela (a folha
## vai de -380 a 380 na horizontal e de -230 a 230 na vertical).
func _build_confidential_marks(parent: Control) -> void:
	var logo := TextureRect.new()
	logo.texture = HSC_LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.modulate = Color(1, 1, 1, 0.85)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.set_anchors_preset(Control.PRESET_CENTER)
	logo.offset_left = -368
	logo.offset_top = -222
	logo.offset_right = -296
	logo.offset_bottom = -146
	parent.add_child(logo)

	var stamp := PanelContainer.new()
	var stamp_style := StyleBoxFlat.new()
	stamp_style.bg_color = Color(0, 0, 0, 0)
	stamp_style.border_color = STAMP_COLOR
	stamp_style.set_border_width_all(4)
	stamp_style.set_content_margin_all(6)
	stamp_style.content_margin_left = 14
	stamp_style.content_margin_right = 14
	stamp.add_theme_stylebox_override("panel", stamp_style)
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stamp.set_anchors_preset(Control.PRESET_CENTER)
	stamp.offset_left = 170
	stamp.offset_top = -222
	stamp.offset_right = 360
	stamp.offset_bottom = -176
	stamp.rotation = deg_to_rad(8.0)
	stamp.modulate = Color(1, 1, 1, 0.8)
	var stamp_text := Label.new()
	stamp_text.text = "CONFIDENTIAL"
	stamp_text.add_theme_font_size_override("font_size", 26)
	stamp_text.add_theme_color_override("font_color", STAMP_COLOR)
	stamp.add_child(stamp_text)
	parent.add_child(stamp)
