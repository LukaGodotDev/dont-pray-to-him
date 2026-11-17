class_name BunkerRoom
extends Node3D

enum Modes{ROOM, WALL}

@onready var bunker_machine_state: BunkerStateMachine = %BunkerStateMachine
@onready var player_camera_3d: PlayerCamera3D = %PlayerCamera3D

var initial_mode: Modes = Modes.ROOM
var current_mode: Modes

func _ready() -> void:
	bunker_machine_state.init()
	connect_all_signals()

func connect_all_signals() -> void:
	ShiftTranslator.both_held.connect(on_both_held)

func on_both_held() -> void:
	if bunker_machine_state.current_state.state == 0:
		bunker_machine_state._on_transition_request(bunker_machine_state.current_state, BunkerState.States.WALL)
		player_camera_3d.zoom_in()
	else:
		bunker_machine_state._on_transition_request(bunker_machine_state.current_state, BunkerState.States.ROOM)
		player_camera_3d.zoom_out()


	
	
	
	
	
	
	
	
	
	
	
