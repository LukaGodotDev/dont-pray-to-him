extends Node

signal left_tapped
signal right_tapped
signal both_tapped
signal both_held

enum ShiftState{NONE,LEFT, RIGHT, BOTH, BOTH_HELD}

var verification_time: float = 0.1
var elapsed_verification_time: float = 0.1
var hold_time: float = 1.0
var both_active: bool = false
var both_hold_timer: float = 0.0

var state: ShiftState = ShiftState.NONE

var esquerdo_apertado: bool = false
var direito_apertado: bool = false
var esquerdo_apertado_na_janela: bool = false
var direito_apertado_na_janela: bool = false

func _process(delta: float) -> void:
	if elapsed_verification_time < verification_time:
		elapsed_verification_time += delta
		#print(elapsed_verification_time)
		if elapsed_verification_time >= verification_time:
			state = verify_shift_state()
			direito_apertado_na_janela = false
			esquerdo_apertado_na_janela = false
			match_shift_state()
			#print(state)
	
	if both_active:
		both_hold_timer += delta
		if both_hold_timer >= hold_time:
			both_held.emit()
			both_active = false
			both_hold_timer = 0.0
			#print("Both held for 1 sec")

func _unhandled_input(event: InputEvent) -> void:
	if not DayManager.is_game_running:
		return
	
	if not (event is InputEventKey and event.keycode == KEY_SHIFT):
		return
	
	if not event.pressed:
		if both_active:
			both_tapped.emit()
			
		both_active = false
		both_hold_timer = 0.0
		
		if event.location == KEY_LOCATION_LEFT:
			esquerdo_apertado = false
		else:
			direito_apertado = false
			
		return
	
	
	if event.location == KEY_LOCATION_LEFT and not esquerdo_apertado:
		elapsed_verification_time = 0.0
		esquerdo_apertado = true
		esquerdo_apertado_na_janela = true
		#print("ESQUERDO")
	elif event.location == KEY_LOCATION_RIGHT and not direito_apertado:
		elapsed_verification_time = 0.0
		direito_apertado = true
		direito_apertado_na_janela = true
		#print("DIREITO")
	
	
func verify_shift_state() -> ShiftState:
	if (esquerdo_apertado_na_janela and direito_apertado_na_janela):
		return ShiftState.BOTH
	elif esquerdo_apertado_na_janela and not direito_apertado_na_janela:
		return ShiftState.LEFT
	elif direito_apertado_na_janela and not esquerdo_apertado_na_janela:
		return ShiftState.RIGHT
	
	return ShiftState.NONE
	
func match_shift_state() -> void:
	match state:
		ShiftState.LEFT:
			left_tapped.emit()
		ShiftState.RIGHT:
			right_tapped.emit()
		ShiftState.BOTH:
			if direito_apertado and esquerdo_apertado:
				both_active = true
				both_hold_timer = 0.0
			else:
				both_tapped.emit()
	
	
	
	
	
