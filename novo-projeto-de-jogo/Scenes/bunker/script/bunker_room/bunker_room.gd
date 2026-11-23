class_name BunkerRoom
extends Node3D

const DIALOGUE_DATA_TEST = preload("res://Resources/Dialogues/Datas/teste_socorro.tres")

@onready var bunker_machine_state: BunkerStateMachine = %BunkerStateMachine
@onready var player_camera_3d: PlayerCamera3D = %PlayerCamera3D
@onready var dialogue_player: DialoguePlayer = %DialoguePlayer

var current_room = BunkerState.States.RADIO

func _ready() -> void:
	bunker_machine_state.init()
	#connect_all_signals()
	dialogue_player.line_started.connect(print)
	dialogue_player.clue_found.connect(Notebook.add_clue)
	dialogue_player.dialogue_finished.connect(print.bind("Dialogue finished"))
	dialogue_player.dialogue_finished.connect(func(): print(dialogue_player.current_dialogue_data))

	await get_tree().create_timer(2.0).timeout
	dialogue_player.play(DIALOGUE_DATA_TEST)
	
	
func connect_all_signals() -> void:
	#ShiftTranslator.both_held.connect(on_both_held)
	pass

#func on_both_held() -> void:
	#if bunker_machine_state.current_state.state == 0:
	#	bunker_machine_state._on_transition_request(bunker_machine_state.current_state, BunkerState.States.WALL)
	#	player_camera_3d.zoom_in()
	#else:
	#	bunker_machine_state._on_transition_request(bunker_machine_state.current_state, BunkerState.States.ROOM)
	#	player_camera_3d.zoom_out()


	
	
	
	
	
	
	
	
	
	
	
