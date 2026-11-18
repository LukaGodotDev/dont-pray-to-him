extends BunkerState


func Enter() -> void:
	#print("Entered room state")
	pass
	

func on_right_tapped() -> void:
	bunker_room.player_camera_3d.rotate_camera_right()
	bunker_room.current_room += 1 as BunkerState.States
	
	if bunker_room.current_room >= 5:
		bunker_room.current_room = 1 as BunkerState.States
		
	#print(bunker_room.current_room)
	
	

func on_left_tapped() -> void:
	bunker_room.player_camera_3d.rotate_camera_left()
	bunker_room.current_room -= 1 as BunkerState.States
	
	if bunker_room.current_room <= 0:
		bunker_room.current_room = 4 as BunkerState.States
	
	#print(bunker_room.current_room)

func on_both_held() -> void:
	transition_request.emit(self, get_wich_wall_to_go())
	bunker_room.player_camera_3d.zoom_in(bunker_room.current_room)


func get_wich_wall_to_go() -> BunkerState.States:
	match bunker_room.current_room:
		1:
			return BunkerState.States.RADIO
		2:
			return BunkerState.States.MAP
		3:
			return BunkerState.States.MIRROR
		4:
			return BunkerState.States.SECURITY
	
	return BunkerState.States.ROOM
	
	
	
	
	
	
	
	
