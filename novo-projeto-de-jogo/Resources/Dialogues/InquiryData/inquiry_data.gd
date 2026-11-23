class_name InquiryData
extends Resource

@export var clue: ClueData
@export var question: DialogueLines #fala do prota
@export var response: Array[DialogueLines]
@export var fallback_response: Array[DialogueLines]
@export var requires_decoded: bool = false #se true, precisa que a clue esteja decodificada
#para mostrar a pergunta
