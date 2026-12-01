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

var is_open: bool = false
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


func open(title: String, text: String) -> void:
	pages = _split_pages(text)
	if pages.is_empty():
		return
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
		close()
		return
	page_index += 1
	_show_page()


func _on_left() -> void:
	if not is_open or not visible or page_index == 0:
		return
	page_index -= 1
	_show_page()


func _show_page() -> void:
	body_label.text = pages[page_index]
	page_label.text = "%d / %d" % [page_index + 1, pages.size()]
	var is_last := page_index >= pages.size() - 1
	var back := "Shift esquerdo: voltar    " if page_index > 0 else ""
	footer_label.text = back + ("Shift direito: fechar" if is_last else "Shift direito: próxima página")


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
