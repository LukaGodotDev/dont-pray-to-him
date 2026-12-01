class_name HandPointer
extends CanvasLayer

## A mão que indica o que está selecionado quando o jogador está numa parede.
## Funciona junto com o brilho branco: vai para o centro dos objetos com brilho
## (SelectionHighlight.active), ou para extra_target (o mapa usa isso para o
## quadrado selecionado).
##   - Normal: mão APONTANDO (apontando.png), cutucando de leve.
##   - Sintonizando os botões do rádio: mão em PINÇA (pinca.png) segurando o
##     botão; a cada giro dá um tique para a direita (tick()).
## Some na visão da sala, com boletim, caderno aberto ou dormindo.
## Criado por código no BunkerRoom.

const POINT_TEXTURE := preload("res://Assets/Sprites/apontando.png")
## Pixel da ponta do dedo dentro de apontando.png.
const POINT_TIP := Vector2(72, 106)
const PINCH_TEXTURE := preload("res://Assets/Sprites/pinca.png")
## Pixel entre os dedos da pinça (onde ela segura o botão) em pinca.png.
const PINCH_GRIP := Vector2(88, 128)
## Ajuste fino da pinça na tela (pixels): + x = mais para a direita,
## + y = mais para baixo.
const PINCH_SCREEN_OFFSET := Vector2(60, 10)

## Tamanho na tela (pixel art: escala inteira fica nítida).
const SCALE := 2.0
## A mão que aponta "cutuca" o objeto: vai e volta na direção do dedo.
const BOB_PIXELS := 6.0
const BOB_SPEED := 5.0
## Quão rápido a mão alcança o novo alvo (maior = mais rápido).
const FOLLOW_SPEED := 14.0
## Tique da pinça ao girar o botão: gira para a direita e volta.
const TICK_DEGREES := 15.0
const TICK_OUT_TIME := 0.07
const TICK_BACK_TIME := 0.16

var room: BunkerRoom
## Alvo fora do brilho branco (ex.: o quadrado do mapa). null = nenhum.
var extra_target: Node3D

var hand: TextureRect
var time: float = 0.0
var has_position: bool = false
var tick_tween: Tween


func setup(bunker_room: BunkerRoom) -> void:
	room = bunker_room
	room.tuner.frequency_changed.connect(func(_main: int, _decimal: int): tick())


func _ready() -> void:
	# Acima das legendas, abaixo dos avisos (11), boletim (10) e sono (20).
	layer = 4
	hand = TextureRect.new()
	hand.texture = POINT_TEXTURE
	hand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand.scale = Vector2(SCALE, SCALE)
	hand.visible = false
	add_child(hand)


func _process(delta: float) -> void:
	var target: Variant = _target_screen_point()
	if target == null:
		hand.visible = false
		has_position = false
		return
	var pinching := is_tuning()
	var anchor := PINCH_GRIP if pinching else POINT_TIP
	hand.texture = PINCH_TEXTURE if pinching else POINT_TEXTURE
	# O giro e a escala acontecem em volta do ponto que toca o objeto.
	hand.pivot_offset = anchor
	time += delta
	var bob := Vector2.ZERO
	if not pinching:
		# O dedo aponta para cima e para a esquerda: cutuca nessa direção.
		bob = Vector2(1, 1).normalized() * (sin(time * BOB_SPEED) * 0.5 + 0.5) * BOB_PIXELS
	var wanted: Vector2 = (target as Vector2) - anchor + bob
	if pinching:
		wanted += PINCH_SCREEN_OFFSET
	if not has_position:
		hand.position = wanted
		has_position = true
	else:
		hand.position = hand.position.lerp(wanted, 1.0 - exp(-FOLLOW_SPEED * delta))
	hand.visible = true


## O jogador está no modo de sintonizar (os dois botões do rádio)?
func is_tuning() -> bool:
	var machine := room.tuner.get_parent() as RadioModeMachine
	return room.bunker_machine_state.current_state.state == BunkerState.States.RADIO \
		and machine and machine.current_state == room.tuner


## Tique para a direita, como uma mão girando o botão.
func tick() -> void:
	if not is_tuning():
		return
	if tick_tween and tick_tween.is_valid():
		tick_tween.kill()
	hand.rotation = 0.0
	tick_tween = create_tween()
	tick_tween.tween_property(hand, "rotation", deg_to_rad(TICK_DEGREES), TICK_OUT_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tick_tween.tween_property(hand, "rotation", 0.0, TICK_BACK_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Ponto da tela para onde apontar, ou null se a mão deve sumir.
func _target_screen_point() -> Variant:
	if room == null or not _can_show():
		return null
	var nodes: Array[Node] = SelectionHighlight.get_active()
	if extra_target and is_instance_valid(extra_target):
		nodes = [extra_target]
	if nodes.is_empty():
		return null
	var camera := room.player_camera_3d
	var sum := Vector3.ZERO
	for node in nodes:
		sum += _center_of(node)
	var point := sum / nodes.size()
	if camera.is_position_behind(point):
		return null
	return camera.unproject_position(point)


func _can_show() -> bool:
	if not DayManager.is_game_running:
		return false
	var state := room.bunker_machine_state.current_state
	if state == null or state.state == BunkerState.States.ROOM:
		return false
	if room.bulletin_ui and room.bulletin_ui.is_open:
		return false
	if room.day_clock and room.day_clock.sleeping:
		return false
	if room.player_book and room.player_book.is_open:
		return false
	# Conversa tocando: a mão sai para não tampar a legenda.
	if room.dialogue_player and room.dialogue_player.is_playing:
		return false
	return true


## Centro visual do nó: meio das malhas/sprites dele e dos filhos.
static func _center_of(node: Node) -> Vector3:
	var box := AABB()
	var found := false
	for visual in _visuals(node):
		var global_box: AABB = visual.global_transform * visual.get_aabb()
		box = global_box if not found else box.merge(global_box)
		found = true
	if found:
		return box.get_center()
	return (node as Node3D).global_position if node is Node3D else Vector3.ZERO


static func _visuals(node: Node) -> Array[VisualInstance3D]:
	var result: Array[VisualInstance3D] = []
	if node is VisualInstance3D and (node as VisualInstance3D).is_visible_in_tree():
		result.append(node)
	for child in node.get_children():
		result.append_array(_visuals(child))
	return result
