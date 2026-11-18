class_name BunkerStateMachine
extends Node

@export var initial_state: BunkerState

var current_state: BunkerState
var states := {}

func init() -> void:
	for child in get_children():
		if child is BunkerState:
			states[child.state] = child
			child.transition_request.connect(_on_transition_request)
	
	if initial_state:
		initial_state.Enter()
		current_state = initial_state
	
	connect_signals()

func connect_signals() -> void:
	ShiftTranslator.both_tapped.connect(on_both_tapped)
	ShiftTranslator.right_tapped.connect(on_right_tapped)
	ShiftTranslator.left_tapped.connect(on_left_tapped)
	ShiftTranslator.both_held.connect(on_both_held)

func on_both_held() -> void:
	if current_state:
		current_state.on_both_held()

func on_both_tapped() -> void:
	if current_state:
		current_state.on_both_tapped()

func on_right_tapped() -> void:
	if current_state:
		current_state.on_right_tapped()

func on_left_tapped() -> void:
	if current_state:
		current_state.on_left_tapped()

func on_input_unhandled(event: InputEvent) -> void:
	if current_state:
		current_state.on_input_unhandled(event)

func _on_transition_request(from: BunkerState, to: BunkerState.States) -> void:
	if from != current_state:
		return
	
	var new_state: BunkerState = states[to]
	if not new_state:
		return
	
	if current_state:
		current_state.Exit()
	
	new_state.Enter()
	current_state = new_state
	
	
	
	
