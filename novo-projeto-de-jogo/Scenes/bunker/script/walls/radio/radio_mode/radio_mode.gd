class_name RadioMode
extends Node

enum Modes{SELECT, TUNER, SPECTROGRAM, NOTEBOOK}

signal transition_request(from: RadioMode, to: Modes)

@export var mode: Modes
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
