class_name ConvoyCounter
extends Node3D

## Plaquinha no quadro, ao lado direito do mapa: ícone do comboio + quantos
## o jogador tem ("x 2"). Atualiza sozinha com DayManager.convoys_changed.
## Criada por código no BunkerRoom (place_on_board acha o espaço livre).

const ICON := preload("res://Assets/Sprites/comboio.png")
## Tamanho da plaquinha no quadro (metros).
const PLATE_SIZE := Vector2(1.5, 1.7)
const PLATE_COLOR := Color(0.13, 0.1, 0.08)
## Cor do texto: o mesmo creme do ícone.
const TEXT_COLOR := Color(0.98, 0.9, 0.68)
## Ícone 32 px com 0.035 m por pixel = 1.1 m de largura.
const ICON_PIXEL_SIZE := 0.035

var plate: MeshInstance3D
var icon: Sprite3D
var title_label: Label3D
var count_label: Label3D


func _ready() -> void:
	plate = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = PLATE_SIZE
	plate.mesh = quad
	var material := StandardMaterial3D.new()
	material.albedo_color = PLATE_COLOR
	plate.material_override = material
	add_child(plate)

	title_label = _make_label("CONVOYS", 48, Vector3(0, 0.6, 0.01))
	icon = Sprite3D.new()
	icon.texture = ICON
	icon.pixel_size = ICON_PIXEL_SIZE
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	icon.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	icon.shaded = true
	icon.position = Vector3(0, 0.08, 0.01)
	add_child(icon)
	count_label = _make_label("x 0", 96, Vector3(0, -0.5, 0.01))

	DayManager.convoys_changed.connect(_on_convoys_changed)
	_on_convoys_changed(DayManager.convoys)


func _make_label(text: String, font_size: int, at: Vector3) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.pixel_size = 0.004
	label.modulate = TEXT_COLOR
	label.outline_size = 0
	label.shaded = true
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.position = at
	add_child(label)
	return label


func _on_convoys_changed(amount: int) -> void:
	count_label.text = "x %d" % amount
	# Sem comboio: o número fica vermelho (perigo de game over).
	count_label.modulate = Color(0.9, 0.2, 0.15) if amount <= 0 else TEXT_COLOR


## Coloca a plaquinha no espaço livre do quadro, à direita do mapa, virada
## para a câmera. board = malha do quadro, map_sprite = a imagem do mapa.
func place_on_board(board: VisualInstance3D, map_sprite: VisualInstance3D, camera: Camera3D) -> void:
	var board_box: AABB = board.global_transform * board.get_aabb()
	var map_box: AABB = map_sprite.global_transform * map_sprite.get_aabb()
	# Normal do quadro apontando para a câmera.
	var to_camera := camera.global_position - map_box.get_center()
	var normal := Vector3(signf(to_camera.x), 0, 0)
	# "Direita" de quem olha o quadro (olhando na direção -normal).
	var right := (-normal).cross(Vector3.UP)
	var map_edge := map_box.end.z if right.z > 0 else map_box.position.z
	var board_edge := board_box.end.z if right.z > 0 else board_box.position.z
	var center_z := (map_edge + board_edge) / 2.0
	global_position = Vector3(map_box.get_center().x + normal.x * 0.02, map_box.get_center().y, center_z)
	# Frente (+Z local) virada para a câmera, "direita" local igual à da tela.
	global_basis = Basis(right, Vector3.UP, normal)
