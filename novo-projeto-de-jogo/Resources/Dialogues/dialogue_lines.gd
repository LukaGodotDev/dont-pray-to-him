class_name DialogueLines
extends Resource

enum Speaker{NPC, PROTAGONIST}

@export var speaker: Speaker
@export var text: String
@export var audio: AudioStream
@export var duration: float
@export var clue: ClueData
