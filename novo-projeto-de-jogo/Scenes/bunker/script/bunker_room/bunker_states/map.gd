extends BunkerState

signal cursor_moved
signal convoy_confirmed

const ROWS = 5
const COLS = 5

#x column y row
var current_coordinate: Vector2i = Vector2i(0,0)

func on_both_held() -> void:
	transition_request.emit(self, States.ROOM)
	bunker_room.player_camera_3d.zoom_out()

#changes the row
func on_left_tapped() -> void:
	if not can_use_map():
		return
	current_coordinate.y = posmod(current_coordinate.y + 1, ROWS)
	cursor_moved.emit()
	print("[TESTE] Mapa cursor: ", get_coordinate_str())

#changes the column
func on_right_tapped() -> void:
	if not can_use_map():
		return
	current_coordinate.x = posmod(current_coordinate.x + 1, COLS)
	cursor_moved.emit()
	print("[TESTE] Mapa cursor: ", get_coordinate_str())

func get_coordinate_str() -> String:
	return String.chr(65 + current_coordinate.x) + str(current_coordinate.y + 1)
	
func on_both_tapped() -> void:
	if not can_use_map():
		return
	convoy_confirmed.emit()
	DayManager.send_convoy(bunker_room.dialogue_player.current_dialogue_data, current_coordinate)

## Regra 5 do GDD: sem luz não dá para ver nem usar o mapa.
func can_use_map() -> bool:
	if bunker_room.power.light_on:
		return true
	print("[TESTE] Mapa: escuro demais, ligue a luz")
	return false
