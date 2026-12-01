extends BunkerState

signal cursor_moved
signal convoy_confirmed

const ROWS = 8
const COLS = 8

#x column y row
## x = coluna = LETRA (A a H), y = linha = NÚMERO (1 a 8). Ex.: (0, 1) = A2.
var current_coordinate: Vector2i = Vector2i(0,0)

## Grade do mapa: o mapa.png inteiro é a grade 8x8. O SelectedSprite3D vai
## para o centro da célula selecionada, na mesma distância do mapa em que você
## deixou ele na cena.
const MAPA_SCENE_PATH := "Walls/MapWall/MapaScene"
var map_sprite: Sprite3D
var selected_sprite: Sprite3D
var selected_depth: float = 0.0
## A MapSprite3D é vista DE COSTAS pela câmera (a imagem aparece espelhada).
## Aí as colunas A..H andam para o outro lado da imagem, seguindo as letras.
var mirror_columns: bool = false


func _ready() -> void:
	var mapa := bunker_room.get_node_or_null(MAPA_SCENE_PATH)
	if mapa == null:
		return
	map_sprite = mapa.get_node_or_null("MapSprite3D")
	selected_sprite = mapa.get_node_or_null("SelectedSprite3D")
	if map_sprite and selected_sprite:
		selected_depth = (selected_sprite.position - map_sprite.position).dot(_map_normal())
		# A câmera ainda não está no @onready do BunkerRoom aqui: busca pelo nome.
		var camera := bunker_room.get_node_or_null("%PlayerCamera3D") as Node3D
		if camera:
			var to_camera: Vector3 = camera.global_position - map_sprite.global_position
			mirror_columns = to_camera.dot(map_sprite.global_transform.basis.z) < 0.0
			# Vista de costas a imagem aparecia espelhada: desespelha, para o
			# jogador ver o mapa como foi desenhado (bunker em A1, farol em F2...).
			map_sprite.flip_h = mirror_columns
		update_selected_sprite()


## No mapa a mão aponta para o quadrado selecionado.
func Enter() -> void:
	if bunker_room.hand_pointer:
		bunker_room.hand_pointer.extra_target = selected_sprite


func Exit() -> void:
	if bunker_room.hand_pointer:
		bunker_room.hand_pointer.extra_target = null


## Move o indicador para o centro da célula atual.
func update_selected_sprite() -> void:
	if map_sprite == null or selected_sprite == null or map_sprite.texture == null:
		return
	var size := Vector2(map_sprite.texture.get_size())
	var cell := size / Vector2(COLS, ROWS)
	# Em pixels a partir do centro da imagem (y para cima).
	var column := current_coordinate.x
	if mirror_columns:
		column = COLS - 1 - column
	var pixel := Vector2(-size.x / 2.0 + (column + 0.5) * cell.x,
		size.y / 2.0 - (current_coordinate.y + 0.5) * cell.y)
	var local := Vector3(pixel.x, pixel.y, 0.0) * map_sprite.pixel_size
	selected_sprite.position = map_sprite.transform * local + _map_normal() * selected_depth


func _map_normal() -> Vector3:
	return map_sprite.transform.basis.z.normalized()

func on_both_held() -> void:
	transition_request.emit(self, States.ROOM)
	bunker_room.player_camera_3d.zoom_out()

#changes the row
func on_left_tapped() -> void:
	if not can_use_map():
		return
	current_coordinate.y = posmod(current_coordinate.y + 1, ROWS)
	update_selected_sprite()
	cursor_moved.emit()
	print("[TESTE] Mapa cursor: ", get_coordinate_str())

#changes the column
func on_right_tapped() -> void:
	if not can_use_map():
		return
	current_coordinate.x = posmod(current_coordinate.x + 1, COLS)
	update_selected_sprite()
	cursor_moved.emit()
	print("[TESTE] Mapa cursor: ", get_coordinate_str())

func get_coordinate_str() -> String:
	return String.chr(65 + current_coordinate.x) + str(current_coordinate.y + 1)
	
func on_both_tapped() -> void:
	if not can_use_map():
		return
	convoy_confirmed.emit()
	var message := DayManager.send_convoy(bunker_room.dialogue_player.current_dialogue_data, current_coordinate)
	if message == "*Convoy sent.*":
		message = "*Convoy sent to %s.*" % get_coordinate_str()
	bunker_room.creature_warning_ui.show_text(message, 2.5)

## Regra 5 do GDD: sem luz não dá para ver nem usar o mapa.
func can_use_map() -> bool:
	if bunker_room.power.light_on:
		return true
	print("[TESTE] Mapa: escuro demais, ligue a luz")
	return false
