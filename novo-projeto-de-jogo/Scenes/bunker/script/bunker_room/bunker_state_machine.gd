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
	if is_blocked_by_sleep() or is_blocked_by_bulletin():
		return
	if current_state:
		current_state.on_both_held()

func on_both_tapped() -> void:
	if is_blocked_by_sleep() or is_blocked_by_bulletin() or is_blocked_by_blackout():
		return
	if current_state:
		current_state.on_both_tapped()

func on_right_tapped() -> void:
	if is_blocked_by_sleep() or is_blocked_by_bulletin() or is_blocked_by_blackout():
		return
	if current_state:
		current_state.on_right_tapped()

func on_left_tapped() -> void:
	if is_blocked_by_sleep() or is_blocked_by_bulletin() or is_blocked_by_blackout():
		return
	if current_state:
		current_state.on_left_tapped()

func on_input_unhandled(event: InputEvent) -> void:
	if not DayManager.is_game_running:
		return
	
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
	
	print("[TESTE] Parede: ", BunkerState.States.keys()[current_state.state] if current_state else "nenhuma", " -> ", BunkerState.States.keys()[to])
	new_state.Enter()
	current_state = new_state

## Regra 7 do GDD: com luz E som desligados, só dá para olhar as paredes.
## A sala (girar) e a parede de Controle (para religar) continuam funcionando.
func is_blocked_by_blackout() -> bool:
	var room := get_parent() as BunkerRoom
	if room == null or room.power == null or current_state == null:
		return false
	if room.power.light_on or room.power.sound_on:
		return false
	if current_state.state == BunkerState.States.ROOM or current_state.state == BunkerState.States.SECURITY:
		return false
	print("[TESTE] Tudo desligado: só dá para olhar")
	return true

## Dormindo (piscadas e olhos fechados): nenhum Shift funciona.
func is_blocked_by_sleep() -> bool:
	var room := get_parent() as BunkerRoom
	return room != null and room.day_clock != null and room.day_clock.sleeping

## Com o boletim aberto, os Shifts são dele (trocar página), não da sala.
func is_blocked_by_bulletin() -> bool:
	var room := get_parent() as BunkerRoom
	return room != null and room.bulletin_ui != null and room.bulletin_ui.is_open
