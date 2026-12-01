class_name Cipher
extends RefCounted

## Código dos textos criptografados: Morse (combina com o rádio).
## O jogador traduz de cabeça usando a tabela que vem no boletim. Não existe
## mecânica que traduza sozinha.
## Uso: Cipher.encode("A3") -> ".- ...--"

const MORSE := {
	"A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.",
	"G": "--.", "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
	"M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
	"S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
	"Y": "-.--", "Z": "--..",
	"0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-",
	"5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----.",
}
const ACCENTS := {
	"Á": "A", "À": "A", "Â": "A", "Ã": "A", "É": "E", "Ê": "E", "Í": "I",
	"Ó": "O", "Ô": "O", "Õ": "O", "Ú": "U", "Ü": "U", "Ç": "C",
}


## Letras separadas por espaço, palavras por " / ". Pontuação fica igual.
static func encode(text: String) -> String:
	var words: PackedStringArray = []
	for word in text.to_upper().split(" ", false):
		var letters: PackedStringArray = []
		for character in word:
			var c: String = ACCENTS.get(character, character)
			letters.append(MORSE.get(c, c))
		words.append(" ".join(letters))
	return " / ".join(words)


## Página do boletim com a tabela (BBCode do RichTextLabel).
static func table_page() -> String:
	var keys := MORSE.keys()
	var text := "[center][b]TRANSLATION TABLE[/b]   (letters split by spaces, words by / )[/center]\n"
	text += "[font_size=18][table=8]"
	for key in keys:
		text += "[cell][b]%s[/b][/cell][cell]%s     [/cell]" % [key, MORSE[key]]
	text += "[/table][/font_size]"
	return text
