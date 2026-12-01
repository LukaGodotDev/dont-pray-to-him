class_name RadioVoice
extends Node

## Voz dos NPCs no rádio, no estilo "balbucio": enquanto a legenda é escrita,
## cada letra que aparece toca um som curto da voz (vogal ou consoante).
## Os sons vêm do bank do SD: event:/falas/<voz>/<a|e|i|o|u|consoante>.
## Criado pelo BunkerSounds, que cuida do volume (alavanca de som, criatura).

## Intervalo mínimo entre dois sons, para não virar metralhadora.
const MIN_INTERVAL := 0.07

## Eventos de cada voz, na ordem: a, e, i, o, u, consoante.
const VOICE_EVENTS := {
	DialogueLines.Voice.VOZ2: ["event:/falas/voz2/a", "event:/falas/voz2/e", "event:/falas/voz2/i", "event:/falas/voz2/o", "event:/falas/voz2/u", "event:/falas/voz2/consoante"],
	DialogueLines.Voice.VOZ3: ["event:/falas/voz3/a", "event:/falas/voz3/e", "event:/falas/voz3/i", "event:/falas/voz3/o", "event:/falas/voz3/u", "event:/falas/voz3/consoante"],
	DialogueLines.Voice.VOZ4: ["event:/falas/voz4/a", "event:/falas/voz4/e", "event:/falas/voz4/i", "event:/falas/voz4/o", "event:/falas/voz4/u", "event:/falas/voz4/consoante"],
	DialogueLines.Voice.JOVEM_MASC: ["event:/falas/vozJovemMasc/vozJovemMascA", "event:/falas/vozJovemMasc/vozJovemMascE", "event:/falas/vozJovemMasc/vozJovemMascI", "event:/falas/vozJovemMasc/vozJovemMascO", "event:/falas/vozJovemMasc/vozJovemMascU", "event:/falas/vozJovemMasc/vozJovemMascCons"],
}
const VOWEL_INDEX := {"a": 0, "e": 1, "i": 2, "o": 3, "u": 4}
const ACCENTS := {
	"á": "a", "à": "a", "â": "a", "ã": "a", "ä": "a",
	"é": "e", "ê": "e", "è": "e", "ë": "e",
	"í": "i", "î": "i", "ì": "i", "ï": "i",
	"ó": "o", "ô": "o", "õ": "o", "ò": "o", "ö": "o",
	"ú": "u", "û": "u", "ù": "u", "ü": "u",
	"ç": "c",
}

var sound: SoundManager
## Quem decide o volume (0 = mudo). Devolve um float.
var volume_provider: Callable

var text: String = ""
var events: Array = []
var seconds_per_char: float = 0.0
var elapsed: float = 0.0
var next_char: int = 0
var since_last: float = 999.0


func speak(line_text: String, duration: float, voice: DialogueLines.Voice) -> void:
	stop()
	if not VOICE_EVENTS.has(voice) or line_text.is_empty() or duration <= 0.0:
		return
	text = line_text.to_lower()
	events = VOICE_EVENTS[voice]
	seconds_per_char = duration / text.length()
	elapsed = 0.0
	next_char = 0
	since_last = 999.0


func stop() -> void:
	text = ""
	events = []


func is_speaking() -> bool:
	return not text.is_empty()


func _process(delta: float) -> void:
	if text.is_empty():
		return
	elapsed += delta
	since_last += delta
	# Todas as letras que a legenda já revelou até agora.
	var revealed := mini(int(elapsed / seconds_per_char) + 1, text.length())
	var to_play := -1
	while next_char < revealed:
		var index := _event_index(text[next_char])
		if index >= 0:
			to_play = index
		next_char += 1
	if to_play >= 0 and since_last >= MIN_INTERVAL:
		_play(events[to_play])
		since_last = 0.0
	if next_char >= text.length():
		stop()


## a/e/i/o/u = a vogal; outras letras = consoante; espaço e pontuação = nada.
func _event_index(character: String) -> int:
	var c: String = ACCENTS.get(character, character)
	if VOWEL_INDEX.has(c):
		return VOWEL_INDEX[c]
	if c >= "a" and c <= "z":
		return 5
	return -1


func _play(event_path: String) -> void:
	var volume: float = volume_provider.call() if volume_provider.is_valid() else 1.0
	if volume <= 0.0 or sound == null:
		return
	var event := sound.start_event(event_path)
	if event:
		event.set_volume(volume)
		event.release()  # toca até o fim e se apaga sozinho
