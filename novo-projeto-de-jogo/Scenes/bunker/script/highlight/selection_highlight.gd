class_name SelectionHighlight
extends RefCounted

## Brilho branco pulsante para indicar "isto está selecionado".
## Uso: SelectionHighlight.set_highlight(no, true) liga, false desliga.
##
## Como funciona: liga a EMISSÃO (luz própria) branca nos materiais das malhas
## do nó e dos filhos, e um Tween faz a intensidade subir e descer sem parar.
##
## Por que emissão e não um material por cima (overlay): o shader PSX da câmera
## lê a imagem da tela ANTES dos objetos transparentes serem desenhados e pinta
## por cima de tudo. Um overlay transparente sumia. A emissão faz parte do
## material sólido, então entra na imagem que o PSX pixeliza.

const MIN_ENERGY := 0.0
const MAX_ENERGY := 0.45
const HALF_PULSE_SECONDS := 0.45
const GLOW_COLOR := Color.WHITE
## Sprite3D não tem material de malha: ele pulsa clareando o modulate.
const SPRITE_MAX_MODULATE := Color(1.35, 1.35, 1.35)

const META_ON := &"_hl_on"
const META_TWEEN := &"_hl_tween"
const META_ORIGINALS := &"_hl_originals"


## Nós com brilho ligado agora (só os pedidos, não os filhos). A mão que
## aponta (HandPointer) usa esta lista para saber para onde apontar.
static var active: Array[Node] = []


static func set_highlight(node: Node, on: bool) -> void:
	if node == null:
		return
	if on and not active.has(node):
		active.append(node)
	elif not on:
		active.erase(node)
	_apply(node, on)


## Nós com brilho que ainda existem (troca de cena apaga os outros).
static func get_active() -> Array[Node]:
	var alive: Array[Node] = []
	for node in active:
		if is_instance_valid(node) and node.is_inside_tree():
			alive.append(node)
	active = alive
	return alive


static func _apply(node: Node, on: bool) -> void:
	if node is MeshInstance3D:
		_set_mesh(node, on)
	elif node is SpriteBase3D:
		_set_sprite(node, on)
	for child in node.get_children():
		_apply(child, on)


## Liga o brilho só no nó escolhido e desliga nos outros da lista.
static func select_only(nodes: Array, selected: Node) -> void:
	for node in nodes:
		if node != selected:
			set_highlight(node, false)
	set_highlight(selected, true)


static func clear(nodes: Array) -> void:
	for node in nodes:
		set_highlight(node, false)


static func _set_mesh(mesh: MeshInstance3D, on: bool) -> void:
	if on == mesh.has_meta(META_ON):
		return
	if not on:
		_kill_tween(mesh)
		var originals: Array = mesh.get_meta(META_ORIGINALS, [])
		for i in originals.size():
			mesh.set_surface_override_material(i, originals[i])
		mesh.remove_meta(META_ORIGINALS)
		mesh.remove_meta(META_ON)
		return

	var originals: Array = []
	var glowing: Array[BaseMaterial3D] = []
	for i in mesh.get_surface_override_material_count():
		originals.append(mesh.get_surface_override_material(i))
		var base := mesh.get_active_material(i) as BaseMaterial3D
		if base == null:
			continue
		var glow := base.duplicate() as BaseMaterial3D
		glow.emission_enabled = true
		glow.emission = GLOW_COLOR
		glow.emission_energy_multiplier = MIN_ENERGY
		mesh.set_surface_override_material(i, glow)
		glowing.append(glow)
	mesh.set_meta(META_ORIGINALS, originals)
	mesh.set_meta(META_ON, true)
	if glowing.is_empty():
		return

	var tween := mesh.create_tween().set_loops()
	var apply := func(value: float) -> void:
		for material in glowing:
			material.emission_energy_multiplier = value
	tween.tween_method(apply, MIN_ENERGY, MAX_ENERGY, HALF_PULSE_SECONDS).set_trans(Tween.TRANS_SINE)
	tween.tween_method(apply, MAX_ENERGY, MIN_ENERGY, HALF_PULSE_SECONDS).set_trans(Tween.TRANS_SINE)
	mesh.set_meta(META_TWEEN, tween)


static func _set_sprite(sprite: SpriteBase3D, on: bool) -> void:
	if on == sprite.has_meta(META_ON):
		return
	if not on:
		_kill_tween(sprite)
		sprite.modulate = Color.WHITE
		sprite.remove_meta(META_ON)
		return
	sprite.set_meta(META_ON, true)
	var tween := sprite.create_tween().set_loops()
	tween.tween_property(sprite, "modulate", SPRITE_MAX_MODULATE, HALF_PULSE_SECONDS).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "modulate", Color.WHITE, HALF_PULSE_SECONDS).set_trans(Tween.TRANS_SINE)
	sprite.set_meta(META_TWEEN, tween)


static func _kill_tween(node: Node) -> void:
	var tween: Tween = node.get_meta(META_TWEEN, null)
	if tween and tween.is_valid():
		tween.kill()
	node.remove_meta(META_TWEEN)
