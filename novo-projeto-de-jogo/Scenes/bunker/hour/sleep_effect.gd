class_name SleepEffect
extends CanvasLayer

## Efeito de dormir: uma "pálpebra" preta desce do topo da tela.
## Primeiro pisca devagar, as piscadas ficam cada vez mais rápidas e fundas,
## até o olho fechar de vez. No dia seguinte o olho abre devagar.
## Usado na meia-noite (forçado) e quando o jogador vai dormir no espelho.
## Criado por código no BunkerRoom.

## Cada piscada: [quanto fecha (0 a 1), segundos fechando, segundos parado,
## segundos abrindo, pausa até a próxima]. Ajuste aqui o ritmo.
const BLINKS := [
	[0.55, 0.70, 0.20, 0.70, 1.80],
	[0.70, 0.55, 0.15, 0.55, 1.30],
	[0.85, 0.45, 0.12, 0.45, 0.90],
	[1.00, 0.35, 0.10, 0.40, 0.60],
	[1.00, 0.28, 0.08, 0.32, 0.35],
	[1.00, 0.22, 0.06, 0.26, 0.20],
]
## Fechamento final (os olhos não abrem mais).
const FINAL_CLOSE := 1.4
## Tempo de tela preta antes de virar o dia.
const DARK_HOLD := 1.5
## Abrir os olhos no dia seguinte.
const OPEN_TIME := 1.6

const LID_SHADER := """
shader_type canvas_item;
// 0 = olho aberto, 1 = fechado. A borda da pálpebra é suave (feather).
uniform float closure : hint_range(0.0, 1.0) = 0.0;
uniform float feather = 0.18;
void fragment() {
	float edge = closure * (1.0 + feather);
	float alpha = 1.0 - smoothstep(edge - feather, edge, UV.y);
	COLOR = vec4(0.0, 0.0, 0.0, alpha);
}
"""

var lid: ColorRect
var lid_material: ShaderMaterial
var tween: Tween


func _ready() -> void:
	# Acima do boletim (10) e dos avisos (5): o boletim do dia novo aparece
	# por trás quando o olho abre.
	layer = 20
	lid = ColorRect.new()
	lid.set_anchors_preset(Control.PRESET_FULL_RECT)
	lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = LID_SHADER
	lid_material = ShaderMaterial.new()
	lid_material.shader = shader
	lid.material = lid_material
	add_child(lid)
	set_closure(0.0)


func set_closure(value: float) -> void:
	lid_material.set_shader_parameter("closure", value)
	lid.visible = value > 0.0


## Pisca cada vez mais rápido e fecha os olhos. Use com await.
func fall_asleep() -> void:
	for blink in BLINKS:
		await _move_lid(blink[0], blink[1])
		await get_tree().create_timer(blink[2]).timeout
		await _move_lid(0.0, blink[3])
		await get_tree().create_timer(blink[4]).timeout
	await _move_lid(1.0, FINAL_CLOSE)
	await get_tree().create_timer(DARK_HOLD).timeout


## Abre os olhos devagar (dia seguinte). Use com await.
func wake_up() -> void:
	await _move_lid(0.0, OPEN_TIME)


## Tira a pálpebra na hora (ex.: a tela de fim de jogo vai aparecer).
func clear() -> void:
	if tween and tween.is_valid():
		tween.kill()
	set_closure(0.0)


func _move_lid(target: float, seconds: float) -> void:
	if tween and tween.is_valid():
		tween.kill()
	var from: float = lid_material.get_shader_parameter("closure")
	tween = create_tween()
	tween.tween_method(set_closure, from, target, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
