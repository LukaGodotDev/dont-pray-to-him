class_name Radio3D
extends Node3D

const MIN_MAIN = 88
const MAX_MAIN = 108

@onready var radio: MeshInstance3D = $radio
@onready var spectrogram_shader_overlay: TextureRect = %SpectrogramShaderOverlay
@onready var static_sprite: Sprite3D = %StaticSprite
@onready var main_start: Marker3D = %MainStart
@onready var main_end: Marker3D = %MainEnd
@onready var main_needle: MeshInstance3D = %MainDecimalNeedle
@onready var decimal_needle: MeshInstance3D = %DecimalNeedle
@onready var decimal_start: Marker3D = %DecimalStart
@onready var decimal_end: Marker3D = %DecimalEnd

@onready var main_button_radio: MeshInstance3D = %MainButtonRadio
@onready var decimal_button_radio: MeshInstance3D = %DecimalButtonRadio

var main_tween: Tween
var decimal_tween: Tween

var main_bt_tween: Tween
var decimal_bt_tween: Tween

var main_offset: Vector3
var decimal_offset: Vector3

## Número da frequência na telinha do rádio (por cima do shader de TV antiga).
const DISPLAY_FONT := preload("res://Assets/Fonts/clock_font/DIGITALDREAM.ttf")
const DISPLAY_COLOR := Color(0.55, 1.0, 0.6)
const DISPLAY_FONT_SIZE := 20

var frequency_label: Label


func _ready() -> void:
	main_offset = main_needle.position - main_start.position
	decimal_offset = decimal_needle.position - decimal_start.position
	_build_frequency_display()

	#await get_tree().create_timer(2).timeout
	#rotate_button(main_button_radio, main_bt_tween, 1)


## Label dentro do mesmo SubViewport do shader: aparece na tela 3D do rádio.
func _build_frequency_display() -> void:
	var screen := spectrogram_shader_overlay.get_parent() as SubViewport
	frequency_label = Label.new()
	frequency_label.add_theme_font_override("font", DISPLAY_FONT)
	frequency_label.add_theme_font_size_override("font_size", DISPLAY_FONT_SIZE)
	frequency_label.add_theme_color_override("font_color", DISPLAY_COLOR)
	frequency_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	frequency_label.add_theme_constant_override("shadow_offset_x", 1)
	frequency_label.add_theme_constant_override("shadow_offset_y", 1)
	frequency_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frequency_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	frequency_label.position = Vector2.ZERO
	frequency_label.size = Vector2(screen.size)
	screen.add_child(frequency_label)
	show_frequency(MIN_MAIN, 0)


func show_frequency(main_value: int, decimal_value: int) -> void:
	if frequency_label:
		frequency_label.text = "%d.%d" % [main_value, decimal_value]


## Regra 6: sem som o rádio está desligado, então a tela não mostra o número.
func set_display_on(on: bool) -> void:
	if frequency_label:
		frequency_label.visible = on


func set_frequency(main_value: int, decimal_value: int) -> void:
	show_frequency(main_value, decimal_value)
	var main_ratio: float = inverse_lerp(MIN_MAIN, MAX_MAIN, main_value)
	var decimal_ratio: float = decimal_value / 9.0
	main_tween = move_needle(main_needle, main_start, main_end, main_ratio, main_offset, main_tween)
	decimal_tween = move_needle(decimal_needle, decimal_start, decimal_end, decimal_ratio, decimal_offset, decimal_tween)

func move_needle(needle: Node3D, start: Marker3D, end: Marker3D, ratio: float, offset: Vector3, old_tween: Tween) -> Tween:
	if old_tween and old_tween.is_running():
		old_tween.kill()
	var target: Vector3 = start.position.lerp(end.position, ratio) + offset
	var tween := create_tween()
	tween.tween_property(needle, "position", target, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tween

func rotate_button_request(dir: int, type: TunerMode.Knob) -> void:
	if type == TunerMode.Knob.DECIMAL:
		rotate_button(decimal_button_radio, decimal_bt_tween, dir)
	else:
		rotate_button(main_button_radio, main_bt_tween, dir)
	

func rotate_button(button: MeshInstance3D, old_tween: Tween, dir: int) -> Tween:
	if old_tween and old_tween.is_running():
		old_tween.kill()
	
	var tween: Tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	var target_rotation: float = button.rotation_degrees.z + dir * 18
	tween.tween_property(button, "rotation_degrees:z", target_rotation, 0.1)
	
	return tween

	
	
