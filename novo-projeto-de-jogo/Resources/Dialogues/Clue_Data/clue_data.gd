class_name ClueData
extends Resource

@export var title: String
@export var encrypted_text: String #___.__.__
@export var decoded_text: String #C4 S
@export var is_encrypted: bool = true #se essa variavel for false, o caderno mostra o decoded text direto


## Texto criptografado que o caderno mostra. Se encrypted_text estiver vazio,
## gera o Morse do decoded_text (o mesmo código da tabela do boletim).
func get_encrypted() -> String:
	if not encrypted_text.is_empty():
		return encrypted_text
	return Cipher.encode(decoded_text)
