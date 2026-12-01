class_name DialogueLines
extends Resource

enum Speaker{NPC, PROTAGONIST}
## Vozes do bank do SD (event:/falas/...): cada letra da legenda toca um som
## curto da voz. CONVERSATION = usar a voz escolhida no DialogueData.
enum Voice{CONVERSATION, NONE, VOZ2, VOZ3, VOZ4, JOVEM_MASC}

@export var speaker: Speaker
## Voz desta fala. Deixe em CONVERSATION para usar a da conversa.
@export var voice: Voice = Voice.CONVERSATION
@export var text: String
@export var audio: AudioStream
@export var duration: float
@export var clue: ClueData
