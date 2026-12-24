shader_type spatial;
render_mode unshaded, shadows_disabled;
// Fließband: Querrippen, die mitlaufen
uniform float lauf = 0.0;
uniform float len = 10.0;
uniform vec3 amb = vec3(1.0);
void fragment() {
	float x = fract((UV.x * len - lauf) * 1.25);
	vec3 c = mix(vec3(0.19, 0.23, 0.30), vec3(0.29, 0.34, 0.43), smoothstep(0.0, 0.08, x) * (1.0 - smoothstep(0.5, 0.58, x)));
	float e = min(UV.y, 1.0 - UV.y); c = mix(vec3(0.94, 0.67, 0.16), c, step(0.06, e)); ALBEDO = c * amb;
}
