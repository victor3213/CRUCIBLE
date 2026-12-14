shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 trail_color : source_color = vec3(1.0, 0.72, 0.25);
uniform float alpha_fade : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	// Dâră luminoasă care se subțiază spre coadă (UV.y) și pe margini (UV.x)
	float edge = smoothstep(0.5, 0.12, abs(UV.x - 0.5));
	float length_fade = smoothstep(0.0, 0.85, UV.y) * smoothstep(1.0, 0.88, UV.y);
	ALBEDO = trail_color * 2.2;
	ALPHA = edge * length_fade * alpha_fade * 0.85;
}
