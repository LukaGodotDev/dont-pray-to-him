class_name CreatureTells
extends Node

## Sinais VISUAIS de qual criatura está vindo (o som estranho do rádio fica no
## BunkerSounds). Criado pelo BunkerRoom; só escuta o CreatureDirector.
##   Luz (Vigia) ......... a luz do teto pisca durante o aviso
##   Som (Ouvinte) ....... o rádio pisca em vermelho durante o aviso
##   Os dois (major) ..... as duas coisas + tremor de câmera no aviso e na chegada

const RADIO_GLOW_COLOR := Color(1.0, 0.25, 0.15)
const RADIO_GLOW_MAX := 1.6
const SHAKE_WARNING := Vector2(0.025, 0.6)   # força, segundos
const SHAKE_ARRIVAL := Vector2(0.06, 1.2)

var room: BunkerRoom
var radio_mesh: MeshInstance3D
var radio_originals: Array = []
var radio_glow: Array[BaseMaterial3D] = []
var radio_tween: Tween
var shake_tween: Tween


func setup(bunker_room: BunkerRoom) -> void:
	room = bunker_room
	radio_mesh = room.radio_3d.radio
	room.creature_director.creature_warned.connect(_on_warned)
	room.creature_director.creature_lurking.connect(_on_lurking)
	room.creature_director.creature_left.connect(func(_data: CreatureData): _stop_all())
	room.creature_director.player_killed.connect(func(_data: CreatureData): _stop_all())
	DayManager.day_started.connect(func(_day: int): _stop_all())


func _on_warned(data: CreatureData) -> void:
	if data.wants_light_off():
		room.power.flicker(data.get_warning_time())
	if data.wants_sound_off():
		_start_radio_flicker(data.get_warning_time())
	if data.is_major:
		_shake(SHAKE_WARNING.x, SHAKE_WARNING.y)


func _on_lurking(data: CreatureData) -> void:
	_stop_radio_flicker()
	if data.is_major:
		_shake(SHAKE_ARRIVAL.x, SHAKE_ARRIVAL.y)


## O rádio ganha brilho vermelho que liga e desliga em ritmo irregular.
func _start_radio_flicker(duration: float) -> void:
	_stop_radio_flicker()
	if radio_mesh == null:
		return
	radio_originals.clear()
	radio_glow.clear()
	for i in radio_mesh.get_surface_override_material_count():
		radio_originals.append(radio_mesh.get_surface_override_material(i))
		var base := radio_mesh.get_active_material(i) as BaseMaterial3D
		if base == null:
			continue
		var glow := base.duplicate() as BaseMaterial3D
		glow.emission_enabled = true
		glow.emission = RADIO_GLOW_COLOR
		glow.emission_energy_multiplier = 0.0
		radio_mesh.set_surface_override_material(i, glow)
		radio_glow.append(glow)
	var apply := func(value: float) -> void:
		for material in radio_glow:
			material.emission_energy_multiplier = value
	radio_tween = create_tween()
	var elapsed := 0.0
	while elapsed < duration:
		var on_time := randf_range(0.05, 0.25)
		var off_time := randf_range(0.05, 0.4)
		radio_tween.tween_method(apply, 0.0, RADIO_GLOW_MAX * randf_range(0.5, 1.0), on_time * 0.3)
		radio_tween.tween_interval(on_time * 0.7)
		radio_tween.tween_method(apply, RADIO_GLOW_MAX, 0.0, off_time * 0.3)
		radio_tween.tween_interval(off_time * 0.7)
		elapsed += on_time + off_time
	radio_tween.finished.connect(_stop_radio_flicker)


func _stop_radio_flicker() -> void:
	if radio_tween and radio_tween.is_valid():
		radio_tween.kill()
	radio_tween = null
	if radio_mesh and not radio_originals.is_empty():
		for i in radio_originals.size():
			radio_mesh.set_surface_override_material(i, radio_originals[i])
	radio_originals.clear()
	radio_glow.clear()


## Tremor da câmera pelo h_offset/v_offset (não briga com o giro e o zoom,
## que mexem na rotação e na posição).
func _shake(strength: float, seconds: float) -> void:
	var camera: Camera3D = room.player_camera_3d
	if shake_tween and shake_tween.is_valid():
		shake_tween.kill()
	shake_tween = create_tween()
	var steps := int(seconds / 0.05)
	for i in steps:
		var fade := 1.0 - float(i) / steps
		var offset := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fade
		shake_tween.tween_property(camera, "h_offset", offset.x, 0.05)
		shake_tween.parallel().tween_property(camera, "v_offset", offset.y, 0.05)
	shake_tween.tween_property(camera, "h_offset", 0.0, 0.05)
	shake_tween.parallel().tween_property(camera, "v_offset", 0.0, 0.05)


func _stop_all() -> void:
	_stop_radio_flicker()
	if shake_tween and shake_tween.is_valid():
		shake_tween.kill()
	if room and is_instance_valid(room.player_camera_3d):
		room.player_camera_3d.h_offset = 0.0
		room.player_camera_3d.v_offset = 0.0
