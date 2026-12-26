shader_type spatial;
render_mode ambient_light_disabled;
// Tischplatte unter der Fahrt. art: 0 Schneidematte, 1 Holz, 2 Tischdecke, 3 Eis, 4 Papier
uniform float g_day = 0.09;
uniform vec3 g_biege = vec3(0.0);
uniform vec3 g_amb = vec3(1.0);
uniform vec4 a : source_color = vec4(0.1, 0.37, 0.33, 1.0);
uniform vec4 b : source_color = vec4(0.62, 0.86, 0.76, 1.0);
uniform int art = 0;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float d = max(0.0, g_biege.z - wp.z);
	VERTEX += vec3(g_biege.x, -g_biege.y, 0.0) * d * d;
}
float grid(vec2 p, float w) { vec2 f = abs(fract(p - 0.5) - 0.5) / max(fwidth(p), vec2(0.0001)); return 1.0 - clamp(min(f.x, f.y) - w, 0.0, 1.0); }
float hash(float n) { return fract(sin(n * 91.7) * 4375.5); }
void fragment() {
	vec3 c = a.rgb;
	if (art == 0) c = mix(a.rgb, b.rgb, (grid(wp.xz / 5.0, 0.5) * 0.55 + grid(wp.xz, 0.0) * 0.14) * 0.6);
	else if (art == 1) {
		float n = floor(wp.x / 4.5); float z = wp.z + hash(n) * 30.0; float m = sin(wp.x * 5.0 + sin(z * 0.22 + n) * 2.2 + n * 3.0) * 0.5 + 0.5;
		c = mix(a.rgb, b.rgb, 0.25 * hash(n + 3.0) + 0.3 * m * m); c *= 1.0 - 0.45 * grid(vec2(wp.x / 4.5, 0.25), 0.6) - 0.35 * grid(vec2(0.25, z / 26.0), 0.4);
	}
	else if (art == 2) { vec2 q = step(0.5, fract(wp.xz / 5.0)); c = mix(a.rgb, b.rgb, (q.x + q.y) * 0.5); }
	else if (art == 3) { float w = sin(wp.x * 0.7 + sin(wp.z * 0.31) * 2.0) * sin(wp.z * 0.5 + sin(wp.x * 0.23) * 2.0); c = mix(a.rgb, b.rgb, 0.5 + 0.5 * w); c = mix(c, vec3(1.0), 0.6 * (smoothstep(0.80, 0.83, w) - smoothstep(0.86, 0.89, w))); }
	else c = mix(a.rgb, b.rgb, grid(vec2(0.25, wp.z / 3.0), 0.4) * 0.7);
	ALBEDO = c; EMISSION = c * 0.75 * g_amb; ROUGHNESS = 1.0; SPECULAR = 0.0;
}
void light() { DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI * g_day; }
