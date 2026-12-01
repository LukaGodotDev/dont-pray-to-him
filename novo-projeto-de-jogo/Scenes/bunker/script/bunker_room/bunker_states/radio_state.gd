extends BunkerState

@onready var radio_mode_machine: RadioModeMachine = %RadioModeMachine

func _ready() -> void:
	radio_mode_machine.init()

func Enter() -> void:
	if radio_mode_machine.current_state:
		radio_mode_machine.current_state.Enter()
		
func Exit() -> void:
	if radio_mode_machine.current_state:
		radio_mode_machine.current_state.Exit()

func on_both_held() -> void:
	if radio_mode_machine.current_state.mode == RadioMode.Modes.SELECT:
		transition_request.emit(self, States.ROOM)
		bunker_room.player_camera_3d.zoom_out()
	else:
		radio_mode_machine._on_transition_request(radio_mode_machine.current_state, RadioMode.Modes.SELECT)


func on_left_tapped() -> void:
	if radio_mode_machine.current_state:
		radio_mode_machine.on_left_tapped()

func on_right_tapped() -> void:
	if radio_mode_machine.current_state:
		radio_mode_machine.on_right_tapped()

func on_both_tapped() -> void:
	if radio_mode_machine.current_state:
		radio_mode_machine.on_both_tapped()
		
		
		
		
		
		
		
		
		
		
		
		
