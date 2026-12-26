shader_type canvas_item;
// Kreisblende zwischen zwei Szenen
uniform float k = 1.0;
uniform float asp = 1.0;
uniform vec4 c : source_color = vec4(0.11, 0.13, 0.17, 1.0);
void fragment() { float d = length((UV - vec2(0.5)) * vec2(asp, 1.0)); float r = k * length(vec2(asp, 1.0)) * 0.52; float w = fwidth(d) * 1.5; COLOR = vec4(mix(vec3(0.94, 0.67, 0.16), c.rgb, smoothstep(r + 0.018, r + 0.018 + w, d)), smoothstep(r, r + w, d)); }
