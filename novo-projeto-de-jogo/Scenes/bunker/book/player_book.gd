class_name PlayerBook
extends Node3D

## A mão com o caderno, na frente da câmera.
## Fica escondida abaixo da tela; ao abrir sobe (tween de baixo para cima) e ao
## fechar desce (de cima para baixo). Quem decide o texto das páginas é o
## NotebookMode. O BunkerRoom prende este nó na câmera no começo do jogo.

## Quanto o caderno desce para sair da tela (metros, no espaço da câmera).
const HIDE_DROP := 3.5
const MOVE_TIME := 0.45
## Distância do caderno até a câmera (metros). Bem perto, para nada do
## cenário ficar entre os dois. O tamanho na tela continua o da cena.
const CAMERA_DISTANCE := 0.25
## Quanto o texto fica na frente da mão (no espaço do caderno).
const TEXT_IN_FRONT := 0.02
## Maior que a do filtro PSX da câmera (0): o texto é desenhado depois dele.
const TEXT_RENDER_PRIORITY := 10

@onready var hand_sprite: Sprite3D = $PlayersHandBook
@onready var left_page: Label3D = $LeftPage
@onready var right_page: Label3D = $RightPage

var shown_position: Vector3
var hidden_position: Vector3
var is_open: bool = false
var tween: Tween


## Vira filho da câmera mantendo a posição montada na cena: assim o caderno
## acompanha a câmera em qualquer parede.
func attach_to_camera(camera: Camera3D) -> void:
	reparent(camera, true)
	# Traz o caderno para perto da câmera e diminui na mesma proporção:
	# na tela fica igual, mas nenhuma parede/rádio fica entre ele e a câmera.
	var shrink := CAMERA_DISTANCE / absf(position.z) if position.z != 0.0 else 1.0
	position *= shrink
	scale *= shrink
	shown_position = position
	hidden_position = shown_position + Vector3.DOWN * HIDE_DROP * shrink
	position = hidden_position
	visible = false
	# OPACO (pixel inteiro ou nada). Transparente, ele era misturado com a tela
	# do espectrograma e a estática do rádio que ficam atrás: as "manchas".
	# Opaco ele também recebe o mesmo filtro PSX do resto do jogo.
	hand_sprite.transparent = false
	hand_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	# Já o TEXTO fica transparente (bordas lisas) e é desenhado depois do filtro
	# PSX da câmera: opaco + filtro, as letras viravam pixels quebrados.
	for page in [left_page, right_page]:
		page.alpha_cut = Label3D.ALPHA_CUT_DISABLED
		page.render_priority = TEXT_RENDER_PRIORITY
		page.no_depth_test = true
		page.outline_size = 0
		# Na cena os textos estão um pouco ATRÁS da mão (z negativo). Opacos,
		# eles ficavam escondidos atrás dela: puxa para a frente (z positivo).
		page.position.z = absf(page.position.z) + TEXT_IN_FRONT


func open() -> void:
	is_open = true
	visible = true
	_move_to(shown_position, false)


func close() -> void:
	is_open = false
	_move_to(hidden_position, true)


func set_pages(left_text: String, right_text: String) -> void:
	left_page.text = left_text
	right_page.text = right_text


func _move_to(target: Vector3, hide_at_end: bool) -> void:
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "position", target, MOVE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if hide_at_end:
		tween.tween_callback(hide)
