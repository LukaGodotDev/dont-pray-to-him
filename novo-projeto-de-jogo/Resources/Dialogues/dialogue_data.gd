class_name DialogueData
extends Resource

const NO_COORDINATE = Vector2i(-1,-1)

enum Type{SOCORRO, AUXILIO, NARRATIVO}

@export var frequency: int
@export var type: Type
@export var start_hour: float
@export var end_hour: float
@export var lines: Array[DialogueLines]
@export var inquiries: Array[InquiryData]
@export var fallback_response: Array[DialogueLines]
@export var correct_coordinate: Vector2i = NO_COORDINATE
@export var is_filho: bool
@export var spectrogram: SpectrogramFiles
## Voz de quem fala nesta conversa (cada fala pode trocar a sua).
## No bank atual só JOVEM_MASC tem áudio; VOZ2/3/4 ainda estão vazias.
@export var voice: DialogueLines.Voice = DialogueLines.Voice.JOVEM_MASC


## Voz que uma fala desta conversa deve usar.
func get_voice_for(line: DialogueLines) -> DialogueLines.Voice:
	if line.voice != DialogueLines.Voice.CONVERSATION:
		return line.voice
	if voice == DialogueLines.Voice.CONVERSATION:
		return DialogueLines.Voice.NONE
	return voice

func has_coordination() -> bool:
	return correct_coordinate != NO_COORDINATE

	
