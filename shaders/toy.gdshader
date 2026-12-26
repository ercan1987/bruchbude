shader_type spatial;
render_mode ambient_light_disabled, cull_back;
// Glattes Spielzeugplastik: weiches Licht, Glanzpunkt, heller Rand. COLOR.a = Glanz
uniform sampler2D g_shade : filter_linear, repeat_disable, hint_default_white;
uniform vec4 g_rect = vec4(0.0, 0.0, 1.0, 1.0);
// Mit Schatten rechnet dieser Renderer das Sonnenlicht nach der Farbumwandlung dazu, deshalb zwei Stärken
uniform float g_day = 0.085;
uniform float g_spec = 0.35;
uniform float glow = 0.0;
uniform vec3 g_amb = vec3(1.0);      // Lichtstimmung des Ortes, zum Beispiel Nacht
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 g_biege = vec3(0.0);     // nur Fahrt: Kurve, Gefälle, Bezugspunkt z
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (g_biege.y != 0.0) {
		float d = max(0.0, g_biege.z - wp.z); vec3 o = vec3(g_biege.x, -g_biege.y, 0.0) * d * d;
		VERTEX += (o * mat3(MODEL_MATRIX)) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
	}
}
void fragment() {
	vec3 n = normalize(wn);
	vec3 c = COLOR.rgb * tint.rgb;
	float ao = mix(0.72, 1.0, smoothstep(0.0, 1.1, wp.y)) ;
	if (n.y > 0.6 && wp.y < 0.35) ao = mix(0.62, 1.0, texture(g_shade, (wp.xz - g_rect.xy) / g_rect.zw).r);
	// Himmel von oben kühl, Tisch von unten warm
	vec3 amb = mix(vec3(0.60, 0.50, 0.48), vec3(0.76, 0.76, 0.82), n.y * 0.5 + 0.5);
	float rim = pow(1.0 - clamp(dot(normalize(VIEW), normalize(NORMAL)), 0.0, 1.0), 3.0);
	ALBEDO = c * ao;
	EMISSION = c * ao * amb * g_amb + rim * 0.13 * mix(vec3(1.0), c, 0.4) * ao * g_amb + c * glow;
	if (COLOR.a > 0.995) { EMISSION = c; ALBEDO = vec3(0.0); }   // Glanz 1 heißt: leuchtet selbst
	ROUGHNESS = 1.0 - COLOR.a;
	SPECULAR = 0.5;
}
void light() {
	float d = clamp(dot(NORMAL, LIGHT) * 0.85 + 0.15, 0.0, 1.0);
	vec3 h = normalize(LIGHT + VIEW);
	float g = 1.0 - ROUGHNESS;
	float s = pow(max(dot(NORMAL, h), 0.0), mix(12.0, 90.0, g)) * g * 0.55;
	DIFFUSE_LIGHT += d * ATTENUATION * LIGHT_COLOR / PI * g_day;
	SPECULAR_LIGHT += s * ATTENUATION * LIGHT_COLOR / PI * g_spec * step(0.0, dot(NORMAL, LIGHT));
}
