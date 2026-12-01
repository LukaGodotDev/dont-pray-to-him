shader_type canvas_item;

// 0 = nenhum, 1 = tosse humana, 2 = tosse de Filho, 3 = gagueira, 4 = choro
// false = nenhuma conversa sintonizada: só chiado, sem voz
uniform bool has_signal = true;
uniform int symptom : hint_range(0, 4) = 0;
// muda o desenho de cada conversa (use um valor diferente por conversa)
uniform float seed = 0.0;
// altura da voz: grave ~0.06, aguda ~0.15
uniform float pitch : hint_range(0.04, 0.2) = 0.1;

uniform float speed = 0.6;           // velocidade da rolagem
uniform float window_seconds = 4.0;  // quantos "segundos" de fala cabem na tela
uniform float syllable_rate = 3.0;   // sílabas por segundo
uniform float columns = 160.0;       // colunas do espectrograma (mais = mais liso)
uniform float noise_amount : hint_range(0.0, 0.3) = 0.08;
uniform vec3 color_low : source_color = vec3(0.0, 0.35, 0.15);
uniform vec3 color_high : source_color = vec3(0.7, 1.0, 0.7);

float hash1(float n) {
	return fract(sin(n * 12.9898 + seed * 78.233) * 43758.5453);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// linhas horizontais da voz: a frequência base e 5 múltiplos dela
float harmonics(float y, float f0) {
	float s = 0.0;
	for (int k = 1; k <= 6; k++) {
		float d = (y - f0 * float(k)) / 0.008;
		s += exp(-d * d) / float(k);
	}
	return s;
}

// estouro vertical: humana = 1 estouro forte no grave
// Filho = 2 estouros seguidos, forte no agudo
float cough(float t, float y, bool is_filho) {
	float c = fract(t * 0.35 + hash1(7.0));
	float grain = hash2(vec2(floor(y * 60.0), floor(t * 40.0)));
	float burst = exp(-c * 25.0);
	if (is_filho) {
		burst += exp(-max(c - 0.06, 0.0) * 25.0) * step(0.06, c);
		return burst * mix(0.2, 1.0, y) * grain * 1.6;
	}
	return burst * mix(1.0, 0.2, y) * (0.5 + 0.5 * grain) * 1.4;
}

void fragment() {
	float x = floor(UV.x * columns) / columns;
	float t = x * window_seconds + TIME * speed;
	float y = 1.0 - UV.y;

	// sílabas: a voz liga e desliga
	float syl = t * syllable_rate;
	float id = floor(syl);
	float pos = fract(syl);
	if (symptom == 3) {
		// gagueira: duas sílabas seguidas com o mesmo id = a mesma sílaba repetida
		id = floor(syl * 0.5);
	}
	float voiced = step(0.3, hash1(id));
	if (symptom == 4) {
		// choro: lamento contínuo, quase sem pausa
		voiced = max(voiced, 0.7);
	}
	float env = voiced * pow(sin(pos * PI), 0.6);

	// cada sílaba tem uma altura um pouco diferente
	float f0 = pitch * (0.85 + 0.3 * hash1(id + 31.0));
	if (symptom == 4) {
		f0 += sin(t * 30.0) * 0.012;  // vibrato: as linhas ondulam
		f0 += (1.0 - pos) * 0.03;     // cada sílaba cai de tom
	}

	float v = harmonics(y, f0) * env;
	if (!has_signal) {
		v = 0.0;
	}
	if (symptom == 1) {
		v += cough(t, y, false);
	}
	if (symptom == 2) {
		v += cough(t, y, true);
	}

	// chiado de fundo
	v += hash2(vec2(x * 913.0, floor(y * 90.0) + floor(TIME * 12.0))) * noise_amount;
	v = clamp(v, 0.0, 1.0);

	vec3 col = mix(vec3(0.0), color_low, smoothstep(0.0, 0.35, v));
	col = mix(col, color_high, smoothstep(0.35, 1.0, v));
	COLOR = vec4(col, 1.0);
}