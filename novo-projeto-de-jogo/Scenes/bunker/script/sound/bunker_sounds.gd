class_name BunkerSounds
extends Node3D

## Liga os eventos do FMOD aos acontecimentos do bunker. Não tem lógica de jogo:
## só escuta sinais e toca sons. Criado pelo BunkerRoom no _ready.
##
## Mapa evento -> momento (combinar com o Sound Designer):
##   inGame_soundtrack ......... música durante o jogo
##   alavancaLuzOn / Off ........ alavanca da luz
##   alavancaGenOn / Off ........ alavanca do som (o "gerador")
##   alavancaTudoOff / On ....... os dois Shifts (Off) e o começo do dia (On)
##   gerador (loop, 3D) ......... zumbido enquanto o som está ligado
##   radio (loop, 3D) ........... chiado do rádio enquanto o som está ligado;
##                                freqA/freqB = quão perto da conversa mais próxima (0 a 1)
##   radioBtn (3D) .............. cada giro de botão no sintonizador
##   quadroUsar ................. mexer o cursor do mapa e enviar comboio
##   monstro1/2/3 (3D) .......... aviso da criatura, vindo de fora do bunker

const EV_MUSIC := "event:/tracks/inGame_soundtrack"
const EV_LIGHT_ON := "event:/parede_controle/alavancaLuzOn"
const EV_LIGHT_OFF := "event:/parede_controle/alavancaLuzOff"
const EV_SOUND_ON := "event:/parede_controle/alavancaGenOn"
const EV_SOUND_OFF := "event:/parede_controle/alavancaGenOff"
const EV_ALL_ON := "event:/parede_controle/alavancaTudoOn"
const EV_ALL_OFF := "event:/parede_controle/alavancaTudoOff"
const EV_GENERATOR := "event:/parede_controle/gerador"
const EV_RADIO := "event:/parede_radio/radio"
const EV_RADIO_BUTTON := "event:/parede_radio/radioBtn"
const EV_MAP := "event:/parede_quadro/quadroUsar"
const EV_MONSTERS: PackedStringArray = [
	"event:/exterior/monstro1",
	"event:/exterior/monstro2",
	"event:/exterior/monstro3",
]

## De onde vêm os sons das criaturas: um dos quatro lados, do lado de fora.
## Ela começa longe e chega perto da parede durante o aviso (se aproximando).
const MONSTER_START_DISTANCE := 4.0
const MONSTER_END_DISTANCE := 1.0
const MONSTER_HEIGHT := 1.5
## Volume do monstro: 1 = como o SD mixou, 4 = quatro vezes (+12 dB).
## Os sons do monstro no bank são baixos (passos de -28 a -44 dB, grunhidos
## perto de -23 dB) e o chiado do rádio é alto (perto de -9 dB): sem esse
## reforço e sem abaixar o resto, o rádio cobre o monstro.
const MONSTER_VOLUME := 4.0
## Volume do chiado/voz do rádio: 1 = como o SD mixou.
const RADIO_VOLUME := 0.6
## Enquanto a criatura está por perto, o resto do bunker abaixa para ela
## ser ouvida (multiplica o volume normal de cada um).
const MUSIC_DUCK := 0.25
const RADIO_DUCK := 0.15
const GENERATOR_DUCK := 0.3
## Volume das vozes dos NPCs (1 = como o SD mixou) e quanto abaixam com a criatura.
const VOICE_VOLUME := 1.0
const VOICE_DUCK := 0.4

var radio_voice: RadioVoice

## O segundo do rugido de cada criatura fica no CreatureData (roar_start_seconds).
## Para onde ela vai quando desiste: anda para longe da porta enquanto ruge.
const MONSTER_LEAVE_DISTANCE := 8.0
const MONSTER_MIN_LEAVE_SECONDS := 3.0

var monster_tween: Tween
var monster_path: String = ""
var monster_direction: Vector3 = Vector3.FORWARD
var monster_leaving: bool = false
var monster_data: CreatureData
var monster_arrived: bool = false
## Segundos que faltam para os passos começarem (fase silenciosa do aviso).
var monster_start_delay: float = 0.0
var is_ducked: bool = false
var radio_exact: bool = false
## "Som estranho" do rádio quando vem uma criatura de SOM: chiado no máximo e
## o tom do rádio oscilando (set_pitch). Não há evento próprio no bank para
## isso, então é feito com o evento do rádio que já existe.
var radio_glitch_left: float = 0.0
var radio_glitch_time: float = 0.0

var room: BunkerRoom
var sound: SoundManager

var generator_loop: FmodEvent
var radio_loop: FmodEvent
var monster_event: FmodEvent
var monster_spot: Node3D
var generator_spot: Node3D


func setup(bunker_room: BunkerRoom) -> void:
	room = bunker_room
	sound = SoundManager.get_instance()

	# O "ouvido" do jogador é a câmera: sons 3D soam do lado certo.
	FmodServer.add_listener(0, room.player_camera_3d)

	monster_spot = Node3D.new()
	monster_spot.name = "MonsterSoundSpot"
	add_child(monster_spot)
	generator_spot = Node3D.new()
	generator_spot.name = "GeneratorSoundSpot"
	room.lever_sound.add_child(generator_spot)

	room.power.lever_toggled.connect(_on_lever_toggled)
	room.power.all_switched.connect(_on_all_switched)
	room.power.power_changed.connect(_on_power_changed)
	room.tuner.frequency_changed.connect(_on_frequency_changed)
	room.tuner.frequency_changed.connect(func(_main: int, _decimal: int): play_radio_button())
	# Vozes dos NPCs: falam letra a letra junto com a legenda.
	radio_voice = RadioVoice.new()
	radio_voice.name = "RadioVoice"
	radio_voice.sound = sound
	radio_voice.volume_provider = _voice_volume
	add_child(radio_voice)
	room.dialogue_player.line_started.connect(_on_line_started)
	room.dialogue_player.dialogue_finished.connect(radio_voice.stop)
	room.map_state.cursor_moved.connect(_on_map_used)
	room.map_state.convoy_confirmed.connect(_on_map_used)
	room.creature_director.creature_warned.connect(_on_creature_warned)
	room.creature_director.creature_lurking.connect(_on_creature_lurking)
	room.creature_director.creature_left.connect(_on_creature_left)
	room.creature_director.player_killed.connect(func(_data: CreatureData): _stop_monster())
	DayManager.player_died.connect(func(_text: String): _stop_loops())
	DayManager.game_over.connect(func(_moral: int): _stop_loops())
	DayManager.game_ended.connect(func(_moral: int): _stop_loops())

	sound.play_music(EV_MUSIC)
	_on_power_changed(room.power.light_on, room.power.sound_on)
	_on_frequency_changed(room.tuner.main_value, room.tuner.decimal_value)


func _exit_tree() -> void:
	_stop_loops()
	if room and is_instance_valid(room.player_camera_3d):
		FmodServer.remove_listener(0, room.player_camera_3d)


func _on_lever_toggled(lever: BunkerPower.Lever, is_on: bool) -> void:
	if lever == BunkerPower.Lever.LIGHT:
		sound.play(EV_LIGHT_ON if is_on else EV_LIGHT_OFF)
	else:
		sound.play(EV_SOUND_ON if is_on else EV_SOUND_OFF)


func _on_all_switched(is_on: bool) -> void:
	sound.play(EV_ALL_ON if is_on else EV_ALL_OFF)


## Regra 6 do GDD: som desligado = rádio e gerador calados.
## Os sons de fora (criaturas) continuam: eles não vêm do equipamento.
func _on_power_changed(_light_on: bool, sound_on: bool) -> void:
	if sound_on:
		if generator_loop == null:
			generator_loop = sound.start_event(EV_GENERATOR, generator_spot)
		if radio_loop == null:
			radio_loop = sound.start_event(EV_RADIO, room.radio_3d)
			_on_frequency_changed(room.tuner.main_value, room.tuner.decimal_value)
		_apply_volumes()
	else:
		sound.stop_event(generator_loop)
		generator_loop = null
		sound.stop_event(radio_loop)
		radio_loop = null


func _on_frequency_changed(main_value: int, decimal_value: int) -> void:
	if radio_loop and radio_loop.is_valid():
		var closeness := get_closeness(main_value, decimal_value)
		radio_loop.set_parameter_by_name("freqA", closeness.x)
		radio_loop.set_parameter_by_name("freqB", closeness.y)
		# Na frequência exata a interferência some de vez e o diálogo toca limpo.
		# (Os parâmetros já baixam o chiado no FMOD; isto garante o silêncio no fim.)
		radio_exact = closeness.is_equal_approx(Vector2.ONE)
		_apply_volumes()


## Volume de cada som contínuo, juntando: frequência exata (rádio mudo) e
## criatura por perto (tudo abaixa).
func _apply_volumes() -> void:
	if radio_loop and radio_loop.is_valid():
		var radio := 0.0 if radio_exact else RADIO_VOLUME
		if radio_glitch_left > 0.0:
			radio = RADIO_VOLUME  # o rádio é o aviso: não abaixa
		elif is_ducked:
			radio *= RADIO_DUCK
		radio_loop.set_volume(radio)
	if generator_loop and generator_loop.is_valid():
		generator_loop.set_volume(GENERATOR_DUCK if is_ducked else 1.0)
	if sound and sound.music and sound.music.is_valid():
		sound.music.set_volume(MUSIC_DUCK if is_ducked else 1.0)


func _set_ducked(value: bool) -> void:
	is_ducked = value
	_apply_volumes()


## Quão perto a sintonia está da conversa mais próxima do dia (1 = em cima).
## x (freqA): perto na parte principal; zera a MAIN_RANGE MHz de distância.
## y (freqB): perto no decimal; só conta quando a parte principal já bate.
const MAIN_RANGE := 4.0

func get_closeness(main_value: int, decimal_value: int) -> Vector2:
	var tuned := main_value * 10 + decimal_value
	var best := Vector2.ZERO
	var best_distance := INF
	for data in DayManager.get_today_dialogues():
		var distance := absf(tuned - data.frequency)
		if distance >= best_distance:
			continue
		best_distance = distance
		var station_main := data.frequency / 10
		var station_decimal := data.frequency % 10
		var main_gap := absf(main_value - station_main)
		var a := clampf(1.0 - main_gap / MAIN_RANGE, 0.0, 1.0)
		var b := 0.0
		if main_gap == 0.0:
			b = clampf(1.0 - absf(decimal_value - station_decimal) / 9.0, 0.0, 1.0)
		best = Vector2(a, b)
	return best


## Clique do botão do rádio. Separado do _on_frequency_changed porque aquele
## também roda no começo (para acertar o chiado) e aí não deve fazer clique.
func play_radio_button() -> void:
	sound.play(EV_RADIO_BUTTON, room.radio_3d)


func _on_map_used() -> void:
	sound.play(EV_MAP)


## 1) AVISO: primeiro approach_extra_seconds em silêncio (ela longe, só a luz
## ou o rádio piscando), depois os passos do áudio até a porta.
func _on_creature_warned(data: CreatureData) -> void:
	_stop_monster()
	monster_data = data
	monster_arrived = false
	monster_direction = [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT].pick_random()
	monster_spot.position = _monster_point(MONSTER_START_DISTANCE)
	# Cada criatura tem o seu evento (CreatureData.sound_event); sorteia se faltar.
	monster_path = data.sound_event if sound.has_event(data.sound_event) else EV_MONSTERS[randi() % EV_MONSTERS.size()]
	monster_start_delay = data.approach_extra_seconds if data.warning_matches_sound else 0.0
	if monster_start_delay <= 0.0:
		_start_monster_sound()
	if data.wants_sound_off():
		radio_glitch_left = data.get_warning_time()
		radio_glitch_time = 0.0
	_move_monster_to(MONSTER_END_DISTANCE, data.get_warning_time())
	_set_ducked(true)


func _start_monster_sound() -> void:
	monster_start_delay = 0.0
	monster_event = sound.start_event(monster_path, monster_spot)
	if monster_event:
		monster_event.set_volume(MONSTER_VOLUME)


## 2) NA PORTA: chamado pelo diretor quando o rugido começa. Ela fica parada
## enquanto ruge. (Se o som não acompanhou, pula para o rugido.)
func _on_creature_lurking(data: CreatureData) -> void:
	monster_arrived = true
	_kill_monster_tween()
	monster_spot.position = _monster_point(MONSTER_END_DISTANCE)
	if monster_start_delay > 0.0:
		_start_monster_sound()
	if monster_event == null or not monster_event.is_valid():
		return
	var roar_start: float = data.roar_start_seconds
	if monster_event.get_timeline_position() < roar_start * 1000.0 - 300.0:
		monster_event.set_timeline_position(int(roar_start * 1000.0))


## 3) INDO EMBORA: anda para longe rugindo até o áudio acabar sozinho.
func _on_creature_left(_data: CreatureData) -> void:
	if monster_event == null or not monster_event.is_valid():
		_set_ducked(false)
		return
	monster_leaving = true
	var length_ms := FmodServer.get_event(monster_path).get_length()
	var remaining := (length_ms - monster_event.get_timeline_position()) / 1000.0
	_move_monster_to(MONSTER_LEAVE_DISTANCE, maxf(remaining, MONSTER_MIN_LEAVE_SECONDS))


func _process(delta: float) -> void:
	_update_radio_glitch(delta)
	# Fase silenciosa do aviso: os passos só começam depois.
	if monster_start_delay > 0.0:
		monster_start_delay -= delta
		if monster_start_delay <= 0.0:
			_start_monster_sound()
	if monster_event == null or not monster_event.is_valid():
		return
	# O FMOD não segue o nó sozinho: a posição do monstro é atualizada todo frame.
	monster_event.set_3d_attributes(monster_spot.global_transform)
	# O rugido começou: avisa o diretor que ela chegou na porta (texto e perigo
	# começam junto com o som).
	if not monster_arrived and monster_data and monster_data.warning_matches_sound:
		if monster_event.get_timeline_position() >= monster_data.roar_start_seconds * 1000.0:
			monster_arrived = true
			room.creature_director.on_roar_started()
	# Rugido terminou depois que ela foi embora: libera o som e o bunker volta ao normal.
	if monster_leaving and monster_event.get_playback_state() == FmodServer.FMOD_STUDIO_PLAYBACK_STOPPED:
		_stop_monster()


## Rádio "possuído": chiado no máximo e o tom subindo e descendo sem ritmo.
func _update_radio_glitch(delta: float) -> void:
	if radio_glitch_left <= 0.0:
		return
	radio_glitch_left -= delta
	radio_glitch_time += delta
	var has_radio := radio_loop != null and radio_loop.is_valid()
	if radio_glitch_left <= 0.0:
		radio_glitch_left = 0.0
		if has_radio:
			radio_loop.set_pitch(1.0)
		_on_frequency_changed(room.tuner.main_value, room.tuner.decimal_value)
		return
	if not has_radio:
		return
	var t := radio_glitch_time
	radio_loop.set_parameter_by_name("freqA", 0.0)
	radio_loop.set_parameter_by_name("freqB", 0.0)
	radio_loop.set_pitch(1.0 + sin(t * 9.0) * 0.35 + sin(t * 23.0) * 0.15)
	_apply_volumes()


func _monster_point(distance: float) -> Vector3:
	return monster_direction * distance + Vector3.UP * MONSTER_HEIGHT


func _move_monster_to(distance: float, seconds: float) -> void:
	_kill_monster_tween()
	monster_tween = create_tween()
	monster_tween.tween_property(monster_spot, "position", _monster_point(distance), seconds).set_trans(Tween.TRANS_SINE)


func _kill_monster_tween() -> void:
	if monster_tween and monster_tween.is_valid():
		monster_tween.kill()


func _stop_monster() -> void:
	_kill_monster_tween()
	sound.stop_event(monster_event)
	monster_event = null
	monster_leaving = false
	monster_start_delay = 0.0
	monster_data = null
	if radio_glitch_left > 0.0:
		radio_glitch_left = 0.0
		if radio_loop and radio_loop.is_valid():
			radio_loop.set_pitch(1.0)
		if room:
			_on_frequency_changed(room.tuner.main_value, room.tuner.decimal_value)
	_set_ducked(false)


func _on_line_started(line: DialogueLines, duration: float) -> void:
	var data: DialogueData = room.dialogue_player.current_dialogue_data
	var voice := data.get_voice_for(line) if data else DialogueLines.Voice.NONE
	radio_voice.speak(line.text, duration, voice)


## Regra 6 do GDD: sem som não dá para ouvir o rádio, nem a voz.
func _voice_volume() -> float:
	if not room.power.sound_on:
		return 0.0
	return VOICE_VOLUME * (VOICE_DUCK if is_ducked else 1.0)


func _stop_loops() -> void:
	if radio_voice:
		radio_voice.stop()
	if sound == null:
		return
	sound.stop_event(generator_loop)
	generator_loop = null
	sound.stop_event(radio_loop)
	radio_loop = null
	_stop_monster()
