class_name SoundManager
extends Node

## Ponto único para tocar os sons do FMOD (banks do Sound Designer).
## Uso: SoundManager.get_instance().play("event:/parede_radio/radioBtn")
##
## Os banks ficam carregados enquanto o jogo roda. IMPORTANTE: o FmodBank que o
## load_bank devolve precisa ficar guardado numa variável; se ninguém segurar a
## referência, o Godot descarta o objeto e o FMOD descarrega o bank na hora.
##
## Não é um autoload (para não mexer no project.godot com o editor aberto):
## a primeira chamada de get_instance() cria o nó e pendura na raiz da árvore,
## então ele sobrevive à troca de cena (menu -> bunker -> menu).

const BANK_PATHS: PackedStringArray = [
	"res://Assets/Sounds/Master.strings.bank",
	"res://Assets/Sounds/Master.bank",
]

## Sons de interface (pasta hud do SD).
const EV_HUD_OVER := "event:/hud/buttonOver"         # trocar de opção
const EV_HUD_CONFIRM := "event:/hud/buttonConfirma"  # confirmar
const EV_HUD_BACK := "event:/hud/buttonVolta"        # voltar / negar
const EV_GAME_OVER := "event:/hud/gameOver"
## Buses do SD, para um menu de volume no futuro.
const BUS_MUSIC := "bus:/music"
const BUS_SFX := "bus:/sfx"

static var _instance: SoundManager

var banks: Array = []
var music: FmodEvent
var music_path: String = ""


static func get_instance() -> SoundManager:
	if is_instance_valid(_instance):
		return _instance
	_instance = SoundManager.new()
	_instance.name = "SoundManager"
	var tree := Engine.get_main_loop() as SceneTree
	# Diferido: a raiz pode estar ocupada montando a cena principal.
	tree.root.add_child.call_deferred(_instance)
	return _instance


func _init() -> void:
	# Carrega no _init (não no _ready) para os sons já funcionarem no mesmo frame.
	for path in BANK_PATHS:
		var bank: FmodBank = FmodServer.load_bank(path, FmodServer.FMOD_STUDIO_LOAD_BANK_NORMAL)
		if bank == null:
			push_warning("SoundManager: não carregou " + path)
			continue
		banks.append(bank)


func has_event(event_path: String) -> bool:
	return FmodServer.check_event_path(event_path)


## Som curto. Com "at", toca em 3D na posição do nó (eventos 3D do SD).
func play(event_path: String, at: Node3D = null) -> void:
	if not has_event(event_path):
		push_warning("SoundManager: evento não existe " + event_path)
		return
	if at:
		FmodServer.play_one_shot_attached(event_path, at)
	else:
		FmodServer.play_one_shot(event_path)


## Cria uma instância que você controla (loops, sons longos que podem ser cortados).
## Lembre de chamar stop_event() quando não precisar mais dela.
func start_event(event_path: String, at: Node3D = null) -> FmodEvent:
	if not has_event(event_path):
		push_warning("SoundManager: evento não existe " + event_path)
		return null
	var event: FmodEvent = FmodServer.create_event_instance(event_path)
	if event == null:
		return null
	if at:
		event.set_3d_attributes(at.global_transform)
	event.start()
	return event


func stop_event(event: FmodEvent, fade_out: bool = true) -> void:
	if event == null or not event.is_valid():
		return
	event.stop(FmodServer.FMOD_STUDIO_STOP_ALLOWFADEOUT if fade_out else FmodServer.FMOD_STUDIO_STOP_IMMEDIATE)
	event.release()


## Troca a música de fundo (com fade). Tocar a mesma música de novo não reinicia.
func play_music(event_path: String) -> void:
	if event_path == music_path and music and music.is_valid():
		return
	stop_music()
	music = start_event(event_path)
	music_path = event_path if music else ""


## Volume de um bus inteiro (0 = mudo, 1 = normal). Ex.: set_bus_volume(BUS_SFX, 0.5)
func set_bus_volume(bus_path: String, volume: float) -> void:
	var bus = FmodServer.get_bus(bus_path)
	if bus:
		bus.set_volume(volume)


func stop_music() -> void:
	stop_event(music)
	music = null
	music_path = ""
