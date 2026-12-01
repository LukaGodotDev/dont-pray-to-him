extends BunkerState


func on_both_held() -> void:
	transition_request.emit(self, States.ROOM)
	bunker_room.player_camera_3d.zoom_out()

func on_both_tapped() -> void:
	print("[TESTE] Espelho: deitou na cama")
	DayManager.next_day()
