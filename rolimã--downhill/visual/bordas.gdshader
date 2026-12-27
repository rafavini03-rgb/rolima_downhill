shader_type canvas_item;
// Desfoque radial so nas bordas, conforme a velocidade. O centro fica sempre nitido.
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear;
uniform float forca : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 d = SCREEN_UV - vec2(0.5, 0.52);
	float borda = smoothstep(0.28, 0.75, length(d));
	vec2 passo = d * borda * forca * 0.022;
	vec3 soma = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		soma += texture(tela, SCREEN_UV - passo * float(i)).rgb;
	}
	COLOR = vec4(soma / 6.0, 1.0);
}
