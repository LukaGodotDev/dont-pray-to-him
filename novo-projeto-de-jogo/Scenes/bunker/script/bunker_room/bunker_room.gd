class_name BunkerRoom
extends Node3D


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
@onready var hour_ui: HourSceneUI = $ClockCanvas/HourSceneUI
@onready var player_book: PlayerBook = $PlayerBook
## Caderno 3D na mesa do rádio: brilha quando o caderno está selecionado.
@onready var book_3d: Node3D = $Walls/RadioWall/Book3D

# Criados por código no _ready (não estão na cena):
var power: BunkerPower
var creature_warning_ui: CreatureWarningUI
var creature_director: CreatureDirector
var bulletin_ui: BulletinUI
var bunker_sounds: BunkerSounds
var creature_tells: CreatureTells
var day_clock: DayClock
var sleep_effect: SleepEffect
var notebook_mode: NotebookMode
var hand_pointer: HandPointer
var convoy_counter: ConvoyCounter

#placeholder por enquanto
@onready var spectrogram_texture: TextureRect = %SpectrogramTexture
@onready var spectrogram_shader_overlay: TextureRect = %SpectrogramShaderOverlay

var current_room = BunkerState.States.RADIO

func _ready() -> void:
	# O caderno vira filho da câmera e começa escondido abaixo da tela.
	player_book.attach_to_camera(player_camera_3d)
	create_power_and_creatures()
	create_notebook_mode()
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

	# Relógio do dia (06:00 até meia-noite) e o efeito de dormir.
	day_clock = DayClock.new()
	day_clock.name = "DayClock"
	add_child(day_clock)
	day_clock.setup(bulletin_ui)
	day_clock.midnight_reached.connect(go_to_sleep.bind(true))
	hour_ui.setup(day_clock)
	sleep_effect = SleepEffect.new()
	sleep_effect.name = "SleepEffect"
	add_child(sleep_effect)
	# Plaquinha com os comboios disponíveis no quadro, ao lado do mapa.
	var mapa := get_node("Walls/MapWall/MapaScene")
	convoy_counter = ConvoyCounter.new()
	convoy_counter.name = "ConvoyCounter"
	add_child(convoy_counter)
	convoy_counter.place_on_board(mapa.get_node("quadro"), mapa.get_node("MapSprite3D"), player_camera_3d)
	# Mão que aponta para o que está selecionado na parede.
	hand_pointer = HandPointer.new()
	hand_pointer.name = "HandPointer"
	add_child(hand_pointer)
	hand_pointer.setup(self)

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
	creature_director.setup(power, creature_warning_ui, bulletin_ui, day_clock)

	# Sinais visuais de qual criatura vem (luz, rádio, tremor).
	creature_tells = CreatureTells.new()
	creature_tells.name = "CreatureTells"
	add_child(creature_tells)
	creature_tells.setup(self)

	# Penalidade de desligar tudo: avisa que as alavancas travaram.
	power.lock_started.connect(func(seconds: float): creature_warning_ui.show_text("*The levers are jammed. Wait %d seconds.*" % int(seconds), 2.5))
	power.lever_blocked.connect(func(left: float): creature_warning_ui.show_text("*Jammed. %d more seconds.*" % ceili(left), 1.2))

	# Cópia do material do espectrograma: mudar os valores não altera o .tres.
	spectrogram_screen.material = spectrogram_screen.material.duplicate()
	show_spectrogram(null)
	
	
## Quarta opção do rádio (TUNER, SPECTROGRAM, NOTEBOOK): o caderno.
## Criada por código e registrada na máquina de modos do rádio.
func create_notebook_mode() -> void:
	var machine := tuner.get_parent() as RadioModeMachine
	notebook_mode = NotebookMode.new()
	notebook_mode.name = "NOTEBOOK"
	notebook_mode.mode = RadioMode.Modes.NOTEBOOK
	notebook_mode.bunker_room = self
	machine.add_child(notebook_mode)
	machine.states[RadioMode.Modes.NOTEBOOK] = notebook_mode
	notebook_mode.transition_request.connect(machine._on_transition_request)
	# Pista nova: avisa que foi anotada.
	Notebook.clue_added.connect(_on_clue_added)


func _on_clue_added(clue: ClueData) -> void:
	creature_warning_ui.show_text("*Written in the notebook: %s*" % clue.title, 2.5)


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
	# Sem som o rádio está desligado: a telinha não mostra a frequência.
	power.power_changed.connect(func(_light: bool, sound: bool): radio_3d.set_display_on(sound))
	dialogue_player.dialogue_finished.connect(print.bind("Dialogue finished"))
	dialogue_player.dialogue_finished.connect(func(): print(dialogue_player.current_dialogue_data))


## Tab: abre/fecha o boletim do dia como consulta rápida (tutorial e tabela de
## tradução), SEM pausar: o relógio e as criaturas continuam.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		toggle_quick_bulletin()
		get_viewport().set_input_as_handled()


func toggle_quick_bulletin() -> void:
	if not DayManager.is_game_running or day_clock.sleeping:
		return
	if bulletin_ui.is_open:
		# O boletim da manhã (que pausa) só fecha pelas páginas.
		if not bulletin_ui.pauses_game:
			bulletin_ui.close()
		return
	var today := DayManager.get_today()
	bulletin_ui.open(today.bulletin_title, today.bulletin_text, false)


## Dormir: pisca cada vez mais rápido, fecha os olhos e vai para o dia seguinte.
## forced = meia-noite (o jogador não escolheu). Por conta própria, não dá para
## dormir com uma criatura chegando ou na porta.
func go_to_sleep(forced: bool = false) -> void:
	if day_clock.sleeping or not DayManager.is_game_running:
		return
	if not forced and creature_director.is_busy():
		creature_warning_ui.show_text("*You can't sleep with something out there.*", 2.0)
		return
	print("[TESTE] DORMINDO (", "meia-noite" if forced else "escolheu dormir", ")")
	day_clock.sleeping = true
	creature_director.cancel_for_sleep()
	await sleep_effect.fall_asleep()
	DayManager.next_day()
	if DayManager.is_game_running:
		await sleep_effect.wake_up()
	else:
		sleep_effect.clear()  # a tela de fim aparece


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
