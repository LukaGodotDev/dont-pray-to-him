class_name BunkerRoom
extends Node3D

const DIALOGUE_DATA_TEST = preload("res://Resources/Dialogues/Datas/teste_socorro.tres")

@onready var bunker_machine_state: BunkerStateMachine = %BunkerStateMachine
@onready var player_camera_3d: PlayerCamera3D = %PlayerCamera3D
@onready var dialogue_player: DialoguePlayer = %DialoguePlayer
@onready var radio_3d: Radio3D = $Walls/RadioWall/Radio
@onready var tuner: TunerMode = $BunkerStateMachine/RADIO/RadioModeMachine/TUNER
# Sem tipo: os sinais cursor_moved e convoy_confirmed só existem no map.gd.
@onready var map_state = $BunkerStateMachine/MAP
@onready var lever_light: Node3D = $Walls/SecurityWall/SecurityWallScene/LeverLightBodyScene/LeverLight
@onready var lever_sound: Node3D = $Walls/SecurityWall/SecurityWallScene/LeverSoundBodyScene/LeverSound
@onready var legendas_layer: Control = $SubtitlesLayer/LegendasLayer
@onready var lights_node: Node3D = $LightsNode
@onready var spectrogram_scene: Node3D = $Walls/RadioWall/SpectrogramScene
@onready var spectrogram_screen: TextureRect = $Walls/RadioWall/SpectrogramScene/SubViewport/SpectrogramTexture

# Criados por código no _ready (não estão na cena):
var power: BunkerPower
var creature_warning_ui: CreatureWarningUI
var creature_director: CreatureDirector
var bulletin_ui: BulletinUI
var bunker_sounds: BunkerSounds
var creature_tells: CreatureTells

#placeholder por enquanto
@onready var spectrogram_texture: TextureRect = %SpectrogramTexture
@onready var spectrogram_shader_overlay: TextureRect = %SpectrogramShaderOverlay

var current_room = BunkerState.States.RADIO

func _ready() -> void:
	create_power_and_creatures()
	bunker_machine_state.init()
	connect_all_signals()
	# Sons depois de tudo pronto: ele escuta a energia, o rádio, o mapa e as criaturas.
	bunker_sounds = BunkerSounds.new()
	bunker_sounds.name = "BunkerSounds"
	add_child(bunker_sounds)
	bunker_sounds.setup(self)
	# Por último: o day_started já encontra a energia e o diretor prontos.
	DayManager.start_day_one()

func create_power_and_creatures() -> void:
	# O boletim é criado primeiro: ele precisa receber os Shifts antes da sala.
	bulletin_ui = BulletinUI.new()
	bulletin_ui.name = "BulletinUI"
	add_child(bulletin_ui)

	power = BunkerPower.new()
	power.name = "BunkerPower"
	add_child(power)
	var scene_lights: Array[Light3D] = []
	for child in lights_node.get_children():
		if child is Light3D:
			scene_lights.append(child)
	power.setup(scene_lights)

	creature_warning_ui = CreatureWarningUI.new()
	creature_warning_ui.name = "CreatureWarningUI"
	add_child(creature_warning_ui)

	creature_director = CreatureDirector.new()
	creature_director.name = "CreatureDirector"
	add_child(creature_director)
	creature_director.setup(power, creature_warning_ui, bulletin_ui)

	# Sinais visuais de qual criatura vem (luz, rádio, tremor).
	creature_tells = CreatureTells.new()
	creature_tells.name = "CreatureTells"
	add_child(creature_tells)
	creature_tells.setup(self)

	# Penalidade de desligar tudo: avisa que as alavancas travaram.
	power.lock_started.connect(func(seconds: float): creature_warning_ui.show_text("*As alavancas travaram. Espere %d segundos.*" % int(seconds), 2.5))
	power.lever_blocked.connect(func(left: float): creature_warning_ui.show_text("*Travada. Mais %d segundos.*" % ceili(left), 1.2))

	# Cópia do material do espectrograma: mudar os valores não altera o .tres.
	spectrogram_screen.material = spectrogram_screen.material.duplicate()
	show_spectrogram(null)
	
	
func connect_all_signals() -> void:
	dialogue_player.line_started.connect(print)
	dialogue_player.clue_found.connect(Notebook.add_clue)
	tuner.frequency_changed.connect(radio_3d.set_frequency)
	dialogue_player.dialogue_changed.connect(show_spectrogram)
	# Todo dia começa com luz e som ligados.
	DayManager.day_started.connect(func(_day: int): power.reset())
	# Boletim no começo de cada dia.
	DayManager.day_started.connect(func(_day: int): bulletin_ui.open(DayManager.get_today().bulletin_title, DayManager.get_today().bulletin_text))
	# Regra 6 do GDD: sem som, não dá para ouvir a conversa (a legenda some).
	power.power_changed.connect(func(_light: bool, sound: bool): legendas_layer.modulate.a = 1.0 if sound else 0.0)
	dialogue_player.dialogue_finished.connect(print.bind("Dialogue finished"))
	dialogue_player.dialogue_finished.connect(func(): print(dialogue_player.current_dialogue_data))


#func on_both_held() -> void:
	#if bunker_machine_state.current_state.state == 0:
	#	bunker_machine_state._on_transition_request(bunker_machine_state.current_state, BunkerState.States.WALL)
	#	player_camera_3d.zoom_in()
	#else:
	#	bunker_machine_state._on_transition_request(bunker_machine_state.current_state, BunkerState.States.ROOM)
	#	player_camera_3d.zoom_out()

## Tela 3D do espectrograma: mostra a voz da conversa sintonizada, com o
## sintoma, a semente e o tom do SpectrogramFiles dela. Sem conversa, só chiado.
func show_spectrogram(data: DialogueData) -> void:
	var material := spectrogram_screen.material as ShaderMaterial
	if material == null:
		return
	var profile: SpectrogramFiles = data.spectrogram if data else null
	material.set_shader_parameter("has_signal", profile != null)
	if profile == null:
		material.set_shader_parameter("symptom", 0)
		return
	material.set_shader_parameter("symptom", int(profile.symptom))
	material.set_shader_parameter("seed", profile.seed)
	if profile.pitch > 0.0:
		material.set_shader_parameter("pitch", profile.pitch)
	print("[TESTE] Espectrograma: ", SpectrogramFiles.Symptom.keys()[profile.symptom], " seed ", profile.seed)
