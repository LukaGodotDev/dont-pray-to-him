class_name BunkerState
extends Node

enum States{ROOM, RADIO, MAP, MIRROR, SECURITY}

signal transition_request(from: BunkerState, to: States)

@export var state: States
@export var bunker_room: BunkerRoom

func Enter() -> void:
	pass

func Exit() -> void:
	pass
	
func on_input_unhandled(_event: InputEvent) -> void:
	pass

func on_both_held() -> void:
	pass
	
func on_both_tapped() -> void:
	pass
	
func on_right_tapped() -> void:
	pass
	
func on_left_tapped() -> void:
	pass
	

	
