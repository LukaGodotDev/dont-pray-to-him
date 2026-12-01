class_name DayData
extends Resource

@export var dialogues_day: Array[DialogueData]
## Criaturas que aparecem neste dia, na ordem. Vazio = dia sem criaturas.
@export var creatures: Array[CreatureData]

@export_group("Boletim")
@export var bulletin_title: String = ""
## Texto do boletim do dia. Separe as páginas com uma linha contendo só ---
@export_multiline var bulletin_text: String = ""
