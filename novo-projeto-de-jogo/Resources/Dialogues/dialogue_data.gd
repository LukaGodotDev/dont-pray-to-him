class_name DialogueData
extends Resource

enum Type{SOCORRO, AUXILIO, NARRATIVO}

#é uma faixa de frequencia
@export var frequency: Array[float]
@export var type: Type
@export var start_hour: float
@export var end_hour: float
@export var lines: Array[DialogueLines]
@export var inquiries: Array[InquiryData]
@export var fallback_response: Array[DialogueLines]


	
