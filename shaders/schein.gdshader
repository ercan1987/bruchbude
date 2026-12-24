shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Weicher Lichtfleck am Boden
uniform vec4 col : source_color = vec4(1.0, 0.75, 0.35, 0.5);
void fragment() { float d = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0); ALBEDO = col.rgb; ALPHA = col.a * d * d; }
