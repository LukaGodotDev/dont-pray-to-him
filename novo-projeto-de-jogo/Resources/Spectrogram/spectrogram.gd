class_name SpectrogramFiles
extends Resource

enum Symptom{NORMAL, TOSSE, TOSSE_DE_FILHO, GAGUEIRA, CHORO}

@export var seed: float = 0.0
@export var pitch: float = 0.0
@export var symptom: Symptom = Symptom.NORMAL
