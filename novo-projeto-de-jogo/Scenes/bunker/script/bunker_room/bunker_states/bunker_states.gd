class_name BunkerState
extends Node

enum States{ROOM, WALL}

signal transition_request(from: BunkerState, to: States)

@export var state: States
@export var bunker_room: BunkerRoom

func Enter() -> void:
	pass

func Exit() -> void:
	pass
	
func on_input_unhandled(_event: InputEvent) -> void:
	pass

	
