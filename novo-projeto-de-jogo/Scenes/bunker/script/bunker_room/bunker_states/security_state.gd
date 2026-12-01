extends BunkerState

## Parede de Controle (GDD 6.2):
## esquerda troca a alavanca, direita puxa a selecionada,
## os dois juntos desligam luz e som de uma vez.

const LEVER_ON_DEGREES := 60.0
const LEVER_OFF_DEGREES := -60.0

var selected: BunkerPower.Lever = BunkerPower.Lever.LIGHT
var lever_tweens: Dictionary = {}


func _ready() -> void:
	# O BunkerRoom cria o BunkerPower no _ready dele, que roda depois deste.
	bunker_room.ready.connect(_on_bunker_ready, CONNECT_ONE_SHOT)


func _on_bunker_ready() -> void:
	bunker_room.power.power_changed.connect(_on_power_changed)


func Enter() -> void:
	_update_highlight()
	print("[TESTE] Controle: alavanca selecionada ", BunkerPower.Lever.keys()[selected])


func Exit() -> void:
	SelectionHighlight.clear(_all_levers())


func on_both_held() -> void:
	transition_request.emit(self, States.ROOM)
	bunker_room.player_camera_3d.zoom_out()


func on_left_tapped() -> void:
	selected = BunkerPower.Lever.SOUND if selected == BunkerPower.Lever.LIGHT else BunkerPower.Lever.LIGHT
	print("[TESTE] Controle: alavanca selecionada ", BunkerPower.Lever.keys()[selected])
	_update_highlight()


func on_right_tapped() -> void:
	bunker_room.power.toggle(selected)


func on_both_tapped() -> void:
	bunker_room.power.all_off()


func get_lever(lever: BunkerPower.Lever) -> Node3D:
	if lever == BunkerPower.Lever.LIGHT:
		return bunker_room.lever_light
	return bunker_room.lever_sound


func get_lever_body(lever: BunkerPower.Lever) -> Node3D:
	var lever_node := get_lever(lever)
	if lever_node == null:
		return null
	return lever_node.get_parent() as Node3D


## As alavancas giram no eixo Z: 60° = ligada, -60° = desligada.
func _on_power_changed(light_on: bool, sound_on: bool) -> void:
	_rotate_lever(BunkerPower.Lever.LIGHT, light_on)
	_rotate_lever(BunkerPower.Lever.SOUND, sound_on)


func _rotate_lever(lever: BunkerPower.Lever, is_on: bool) -> void:
	var node := get_lever(lever)
	if node == null:
		return
	var target := deg_to_rad(LEVER_ON_DEGREES if is_on else LEVER_OFF_DEGREES)
	if is_equal_approx(node.rotation.z, target):
		return
	var old: Tween = lever_tweens.get(lever)
	if old and old.is_running():
		old.kill()
	var tween := create_tween()
	tween.tween_property(node, "rotation:z", target, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lever_tweens[lever] = tween


## A alavanca selecionada brilha em branco, pulsando (só enquanto o jogador
## está nesta parede).
func _update_highlight() -> void:
	SelectionHighlight.select_only(_all_levers(), get_lever(selected))


func _all_levers() -> Array:
	return [get_lever(BunkerPower.Lever.LIGHT), get_lever(BunkerPower.Lever.SOUND)]
