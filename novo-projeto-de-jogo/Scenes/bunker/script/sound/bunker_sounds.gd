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
	room.dialogue_player.dialogue_finished.connect(_on_dialogue_finished)
	room.map_state.cursor_moved.connect(_on_map_used)
	room.map_state.convoy_confirmed.connect(_on_map_used)
	# Depois de um resgate a conversa para de atrair (o envio acontece logo após o sinal).
	room.map_state.convoy_confirmed.connect(refresh_radio_hint, CONNECT_DEFERRED)
	room.creature_director.creature_warned.connect(_on_creature_warned)
	room.creature_director.creature_lurking.connect(_on_creature_lurking)
	room.creature_director.creature_left.connect(_on_creature_left)
	room.creature_director.player_killed.connect(func(_data: CreatureData): _stop_monster())
	DayManager.day_started.connect(_on_day_started)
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
## PAUSA em vez de parar (pedido do SD): parar e criar o gerador de novo
## deixava ele mudo quando a força voltava.
func _on_power_changed(_light_on: bool, sound_on: bool) -> void:
	if generator_loop == null:
		generator_loop = sound.start_event(EV_GENERATOR, generator_spot)
	if radio_loop == null:
		radio_loop = sound.start_event(EV_RADIO, room.radio_3d)
		_on_frequency_changed(room.tuner.main_value, room.tuner.decimal_value)
	for loop in [generator_loop, radio_loop]:
		if loop and loop.is_valid():
			loop.set_paused(not sound_on)
	_apply_volumes()


func _on_frequency_changed(main_value: int, decimal_value: int) -> void:
	closeness = get_closeness(main_value, decimal_value)
	# Na frequência exata de QUALQUER conversa (mesmo já ouvida) o chiado some
	# e o diálogo toca limpo.
	var tuned := main_value * 10 + decimal_value
	radio_exact = false
	for data in DayManager.get_today_dialogues():
		if data.frequency == tuned:
			radio_exact = true
	if radio_loop and radio_loop.is_valid():
		# Parâmetros do SD: freqA = perto no geral, freqB = afinando o decimal.
		radio_loop.set_parameter_by_name("freqA", closeness)
		radio_loop.set_parameter_by_name("freqB", maxf((closeness - 0.5) * 2.0, 0.0))
	_apply_volumes()


## Volume de cada som contínuo, juntando: frequência exata (rádio mudo) e
## criatura por perto (tudo abaixa).
func _apply_volumes() -> void:
	if radio_loop and radio_loop.is_valid():
		# Chegando perto de uma conversa o chiado abaixa (abre espaço para a voz).
		var radio := 0.0 if radio_exact else RADIO_VOLUME * lerpf(1.0, STATIC_MIN, closeness)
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


## ---- Pista sonora do sintonizador -----------------------------------------
## Quão perto a sintonia está de uma conversa que AINDA IMPORTA (0 a 1).
## Conversa já ouvida até o fim ou já resgatada não atrai mais.
##   - Mesma frequência principal (ex.: 97.x para 97.1): 0.5 a 1, o decimal afina.
##   - Principal vizinha (1 MHz ao lado): ADJACENT_CLOSENESS, um sussurro.
##   - Mais longe: 0. Só chiado cheio, sem voz.
## Guarda em near_station a conversa encontrada (para a voz fantasma).
const ADJACENT_CLOSENESS := 0.25
## O chiado abaixa até esta fração quando a sintonia está quase exata.
const STATIC_MIN := 0.3
## Voz fantasma (fragmentos da voz do NPC no meio do chiado):
## volume e segundos entre fragmentos, de "longe" (x) a "quase lá" (y).
const GHOST_VOLUME_RANGE := Vector2(0.15, 0.6)
const GHOST_INTERVAL_RANGE := Vector2(1.3, 0.15)

var closeness: float = 0.0
var near_station: DialogueData
## Conversas ouvidas até o fim hoje (param de atrair).
var heard_today: Array[DialogueData] = []
var ghost_timer: float = 0.0


func get_closeness(main_value: int, decimal_value: int) -> float:
	var best := 0.0
	near_station = null
	for data in DayManager.get_today_dialogues():
		if not is_station_pending(data):
			continue
		var main_gap := absi(main_value - data.frequency / 10)
		var value := 0.0
		if main_gap == 0:
			value = 0.5 + 0.5 * (1.0 - absi(decimal_value - data.frequency % 10) / 9.0)
		elif main_gap == 1:
			value = ADJACENT_CLOSENESS
		if value > best:
			best = value
			near_station = data
	return best


## A conversa ainda atrai? (não ouvida até o fim e não resgatada hoje)
func is_station_pending(data: DialogueData) -> bool:
	return data != null and not heard_today.has(data) and not DayManager.sent_today.has(data)


## Recalcula a pista com a sintonia atual (algo mudou: ouviu, resgatou, novo dia).
func refresh_radio_hint() -> void:
	if room:
		_on_frequency_changed(room.tuner.main_value, room.tuner.decimal_value)


func _on_dialogue_finished() -> void:
	var data: DialogueData = room.dialogue_player.current_dialogue_data
	if data and not heard_today.has(data):
		heard_today.append(data)
		print("[TESTE] Rádio: conversa ", data.frequency, " ouvida até o fim, não atrai mais")
	refresh_radio_hint()


## Fragmentos da voz do NPC no meio do chiado: quanto mais perto, mais altos e
## mais frequentes. Some na frequência exata (aí a conversa toca de verdade).
func _update_ghost_voice(delta: float) -> void:
	if near_station == null or closeness <= 0.0 or radio_exact:
		return
	if not is_station_pending(near_station) or radio_glitch_left > 0.0:
		return
	if not room.power.sound_on or room.dialogue_player.is_playing:
		return
	ghost_timer -= delta
	if ghost_timer > 0.0:
		return
	# Irregular de propósito: parece voz cortada pela estática.
	ghost_timer = lerpf(GHOST_INTERVAL_RANGE.x, GHOST_INTERVAL_RANGE.y, closeness) * randf_range(0.6, 1.4)
	var events: Array = RadioVoice.VOICE_EVENTS.get(near_station.voice, [])
	if events.is_empty():
		return
	var ghost := sound.start_event(events.pick_random())
	if ghost == null:
		return
	ghost.set_volume(lerpf(GHOST_VOLUME_RANGE.x, GHOST_VOLUME_RANGE.y, closeness) * _voice_volume())
	ghost.set_parameter_by_name(RadioVoice.TONE_PARAM[near_station.voice], near_station.voice_tone)
	ghost.set_pitch(randf_range(0.9, 1.1))
	ghost.release()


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
	_update_ghost_voice(delta)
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
	var tone := data.voice_tone if data else 0.5
	radio_voice.speak(line.text, duration, voice, tone)


## Som de abertura de cada dia (event:/hud/dia1, dia2, dia3).
func _on_day_started(day: int) -> void:
	sound.play("event:/hud/dia%d" % day)
	heard_today.clear()
	refresh_radio_hint()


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
