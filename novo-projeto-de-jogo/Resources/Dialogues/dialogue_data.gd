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

@export_group("Quest")
## Quest PRINCIPAL (a do cientista): mexe mais na moral e não dá comboio.
## Secundária: mexe menos na moral, mas resgate certo devolve comboios (farm).
@export var is_main_quest: bool = false
## A quest final (o cientista). Resgate certo muda o texto do final do jogo.
@export var is_final_quest: bool = false
## Pontos de moral ganhos (acerto) ou perdidos (Filho / local errado).
@export var moral_weight: int = 1
## Comboios recebidos num resgate certo (o envio gasta 1).
@export var convoy_reward: int = 2
@export_group("")
## Voz de quem fala nesta conversa (cada fala pode trocar a sua).
@export var voice: DialogueLines.Voice = DialogueLines.Voice.JOVEM_MASC
## Timbre deste NPC (parâmetro tomVozMasc/tomVozFem do SD).
## Menor = mais agudo, maior = mais grave. Ex.: Mulher1 = 0.75, Mulher2 = 0.23.
@export_range(0.0, 1.0, 0.01) var voice_tone: float = 0.5


## Voz que uma fala desta conversa deve usar.
func get_voice_for(line: DialogueLines) -> DialogueLines.Voice:
	if line.voice != DialogueLines.Voice.CONVERSATION:
		return line.voice
	# O protagonista (ex.: as perguntas do caderno) não fala com a voz do NPC.
	if line.speaker == DialogueLines.Speaker.PROTAGONIST:
		return DialogueLines.Voice.NONE
	if voice == DialogueLines.Voice.CONVERSATION:
		return DialogueLines.Voice.NONE
	return voice

func has_coordination() -> bool:
	return correct_coordinate != NO_COORDINATE

	
